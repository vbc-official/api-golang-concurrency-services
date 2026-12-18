#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="039"
SKILL_SLUG="api-golang-concurrency-services"
REPO_URL="https://github.com/vbc-official/api-golang-concurrency-services.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "Service Workload" "HTTP/gRPC handlers, fan-out downstream calls, or background worker pipelines."
  printf '  - %s: %s\n' "Timeout Budgets" "ReadHeaderTimeout, ReadTimeout, WriteTimeout, IdleTimeout, and per-RPC context deadlines."
  printf '  - %s: %s\n' "Concurrency Limits" "Max concurrent workers (errgroup.SetLimit / semaphore) and channel buffer sizes."
  printf '  - %s: %s\n' "Go Toolchain" "Go 1.22+ (enhanced http.ServeMux routing, log/slog, errors.Is/As)."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Hardened http.Server and http.Client configurations with explicit timeouts."
  printf '%s\n' "2. [ ] Bounded errgroup / worker-pool implementations respecting ctx.Done()."
  printf '%s\n' "3. [ ] Structured log/slog logging and %w error-wrapping conventions."
  printf '%s\n' "4. [ ] go test -race and goleak verification passing."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --playbook)
    printf 'Workflow Playbook for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. Harden http.Server and Outbound http.Client"
  printf '   - %s\n' "Configure http.Server with explicit ReadHeaderTimeout, ReadTimeout, WriteTimeout, and IdleTimeout instead of using http.ListenAndServe defaults."
  printf '   - %s\n' "Construct a dedicated http.Client with Timeout and tuned http.Transport (MaxIdleConnsPerHost, DialContext timeout); never use http.DefaultClient."
  printf '%s\n' "2. Structure Bounded Concurrency with errgroup"
  printf '   - %s\n' "Use golang.org/x/sync/errgroup with errgroup.WithContext(ctx) and g.SetLimit(N) for parallel downstream fan-out."
  printf '   - %s\n' "Ensure every goroutine selects on <-ctx.Done() so cancelled requests abort immediately without leaking goroutines."
  printf '%s\n' "3. Implement Worker Pools and Clean Channel Ownership"
  printf '   - %s\n' "Follow the Go channel rule: the sender closes the channel, never the receiver."
  printf '   - %s\n' "Size buffered channels intentionally and handle context cancellation on both send and receive select branches."
  printf '%s\n' "4. Wrap Errors and Log with slog"
  printf '   - %s\n' "Wrap errors with context using fmt.Errorf('fetching order %s: %w', id, err) and inspect with errors.Is / errors.As."
  printf '   - %s\n' "Emit structured JSON logs using standard library log/slog with request_id and trace_id attributes."
  printf '%s\n' "5. Verify with Race Detector and Leak Checks"
  printf '   - %s\n' "Run go test -race ./... in CI on all concurrent packages."
  printf '   - %s\n' "Use goleak (go.uber.org/goleak) in tests to assert zero leaked goroutines after handler or worker shutdown."
    printf '\nRules & Guardrails:\n'
  printf '  * %s\n' "Always call defer cancel() immediately after context.WithTimeout or context.WithCancel."
  printf '  * %s\n' "Never use http.DefaultClient or http.DefaultServeMux in production services."
  printf '  * %s\n' "All concurrent tests must pass go test -race -count=1 ./...."
    ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
