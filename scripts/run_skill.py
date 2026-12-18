#!/usr/bin/env python3
"""Python runner and input validator for api-golang-concurrency-services."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
  "id": "039",
  "slug": "api-golang-concurrency-services",
  "title": "Idiomatic Go Backend Services, Context Timeouts, and Channels",
  "description": "Builds resilient, idiomatic Go backend services using context cancellation, bounded worker pools, errgroup concurrency, explicit error wrapping, and race-free channel orchestration.",
  "category": "Backend & API Architecture",
  "language": "en",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "Service Workload",
      "detail": "HTTP/gRPC handlers, fan-out downstream calls, or background worker pipelines."
    },
    {
      "field": "Timeout Budgets",
      "detail": "ReadHeaderTimeout, ReadTimeout, WriteTimeout, IdleTimeout, and per-RPC context deadlines."
    },
    {
      "field": "Concurrency Limits",
      "detail": "Max concurrent workers (errgroup.SetLimit / semaphore) and channel buffer sizes."
    },
    {
      "field": "Go Toolchain",
      "detail": "Go 1.22+ (enhanced http.ServeMux routing, log/slog, errors.Is/As)."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Harden http.Server and Outbound http.Client",
      "actions": [
        "Configure http.Server with explicit ReadHeaderTimeout, ReadTimeout, WriteTimeout, and IdleTimeout instead of using http.ListenAndServe defaults.",
        "Construct a dedicated http.Client with Timeout and tuned http.Transport (MaxIdleConnsPerHost, DialContext timeout); never use http.DefaultClient."
      ]
    },
    {
      "stepTitle": "Structure Bounded Concurrency with errgroup",
      "actions": [
        "Use golang.org/x/sync/errgroup with errgroup.WithContext(ctx) and g.SetLimit(N) for parallel downstream fan-out.",
        "Ensure every goroutine selects on <-ctx.Done() so cancelled requests abort immediately without leaking goroutines."
      ]
    },
    {
      "stepTitle": "Implement Worker Pools and Clean Channel Ownership",
      "actions": [
        "Follow the Go channel rule: the sender closes the channel, never the receiver.",
        "Size buffered channels intentionally and handle context cancellation on both send and receive select branches."
      ]
    },
    {
      "stepTitle": "Wrap Errors and Log with slog",
      "actions": [
        "Wrap errors with context using fmt.Errorf('fetching order %s: %w', id, err) and inspect with errors.Is / errors.As.",
        "Emit structured JSON logs using standard library log/slog with request_id and trace_id attributes."
      ]
    },
    {
      "stepTitle": "Verify with Race Detector and Leak Checks",
      "actions": [
        "Run go test -race ./... in CI on all concurrent packages.",
        "Use goleak (go.uber.org/goleak) in tests to assert zero leaked goroutines after handler or worker shutdown."
      ]
    }
  ],
  "rules": [
    "Always call defer cancel() immediately after context.WithTimeout or context.WithCancel.",
    "Never use http.DefaultClient or http.DefaultServeMux in production services.",
    "All concurrent tests must pass go test -race -count=1 ./...."
  ],
  "pitfalls": [
    "Closing a channel from a consumer goroutine or multiple producers, causing a runtime panic: send on closed channel.",
    "Launching unbounded goroutines inside a loop over user input or DB rows, exhausting memory and DB connection pools.",
    "Ignoring errgroup context cancellation inside long-running loops, leaving orphan goroutines running after client disconnect."
  ],
  "checklist": [
    "Hardened http.Server and http.Client configurations with explicit timeouts.",
    "Bounded errgroup / worker-pool implementations respecting ctx.Done().",
    "Structured log/slog logging and %w error-wrapping conventions.",
    "go test -race and goleak verification passing."
  ]
}""")


def build_template() -> Dict[str, str]:
    """Create starter JSON keyed by every required field."""
    return {item["field"]: "" for item in SKILL_SPEC["inputsRequired"]}


def validate_payload(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Validate input JSON against required fields."""
    missing: List[str] = []
    present: List[str] = []
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        val = payload.get(field)
        if val is None or (isinstance(val, str) and not val.strip()):
            missing.append(field)
        else:
            present.append(field)
    total = len(SKILL_SPEC["inputsRequired"])
    score = round((len(present) / total) * 100, 1) if total else 100.0
    return {
        "skill": SKILL_SPEC["slug"],
        "ready": len(missing) == 0,
        "readinessPercent": score,
        "presentFields": present,
        "missingFields": missing,
    }


def render_runbook(payload: Dict[str, Any]) -> str:
    """Render structured Markdown runbook from supplied inputs."""
    lines = [
        f"# Runbook: [{SKILL_SPEC['id']}] {SKILL_SPEC['title']}",
        f"- Category: {SKILL_SPEC['category']}",
        "",
        "## Provided Inputs",
    ]
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        lines.append(f"- **{field}**: {payload.get(field, '<missing>')}")
    lines.append("")
    lines.append("## Workflow Steps")
    for idx, step in enumerate(SKILL_SPEC["workflowSteps"], start=1):
        lines.append(f"{idx}. **{step['stepTitle']}**")
        for act in step["actions"]:
            lines.append(f"   - {act}")
    lines.append("")
    lines.append("## Checklist")
    for chk in SKILL_SPEC["checklist"]:
        lines.append(f"- [ ] {chk}")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=f"Runner for {SKILL_SPEC['slug']}")
    parser.add_argument("--info", action="store_true")
    parser.add_argument("--checklist", action="store_true")
    parser.add_argument("--template", metavar="FILE")
    parser.add_argument("--validate", metavar="FILE")
    parser.add_argument("--runbook", metavar="FILE")
    args = parser.parse_args()

    if args.template:
        out_path = Path(args.template)
        out_path.write_text(json.dumps(build_template(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"Wrote starter input template to {out_path}")
        return 0
    if args.validate:
        data = json.loads(Path(args.validate).read_text(encoding="utf-8"))
        report = validate_payload(data)
        print(json.dumps(report, indent=2, ensure_ascii=False))
        return 0 if report["ready"] else 2
    if args.runbook:
        data = json.loads(Path(args.runbook).read_text(encoding="utf-8"))
        print(render_runbook(data))
        return 0
    if args.checklist:
        for idx, chk in enumerate(SKILL_SPEC["checklist"], start=1):
            print(f"{idx}. [ ] {chk}")
        return 0

    print(json.dumps({
        "id": SKILL_SPEC["id"],
        "slug": SKILL_SPEC["slug"],
        "title": SKILL_SPEC["title"],
        "category": SKILL_SPEC["category"],
        "requiredInputCount": len(SKILL_SPEC["inputsRequired"]),
        "workflowStepCount": len(SKILL_SPEC["workflowSteps"]),
    }, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
