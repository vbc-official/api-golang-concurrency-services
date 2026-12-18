#!/usr/bin/env node
"use strict";

const fs = require("fs");
const path = require("path");

const SKILL_SPEC = {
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
};

function buildTemplate() {
  const tpl = {};
  for (const item of SKILL_SPEC.inputsRequired) {
    tpl[item.field] = "";
  }
  return tpl;
}

function validateInput(payload) {
  const present = [];
  const missing = [];
  for (const item of SKILL_SPEC.inputsRequired) {
    const val = payload[item.field];
    if (val === undefined || val === null || String(val).trim() === "") missing.push(item.field);
    else present.push(item.field);
  }
  const total = SKILL_SPEC.inputsRequired.length;
  const score = total > 0 ? Math.round((present.length / total) * 1000) / 10 : 100;
  return { slug: SKILL_SPEC.slug, ready: missing.length === 0, readinessPercent: score, presentFields: present, missingFields: missing };
}

function main() {
  const args = process.argv.slice(2);
  const tplIdx = args.indexOf("--template");
  if (tplIdx !== -1 && args[tplIdx + 1]) {
    const target = path.resolve(args[tplIdx + 1]);
    fs.writeFileSync(target, JSON.stringify(buildTemplate(), null, 2) + "\n", "utf8");
    console.log("Created template:", target);
    return;
  }
  const valIdx = args.indexOf("--validate");
  if (valIdx !== -1 && args[valIdx + 1]) {
    const result = validateInput(JSON.parse(fs.readFileSync(path.resolve(args[valIdx + 1]), "utf8")));
    console.log(JSON.stringify(result, null, 2));
    if (!result.ready) process.exitCode = 2;
    return;
  }
  if (args.includes("--checklist")) {
    SKILL_SPEC.checklist.forEach((item, i) => console.log(`${i + 1}. [ ] ${item}`));
    return;
  }
  console.log(JSON.stringify({
    id: SKILL_SPEC.id,
    slug: SKILL_SPEC.slug,
    title: SKILL_SPEC.title,
    category: SKILL_SPEC.category,
    requiredFields: SKILL_SPEC.inputsRequired.map((x) => x.field),
  }, null, 2));
}

if (require.main === module) {
  main();
}

module.exports = { SKILL_SPEC, buildTemplate, validateInput };
