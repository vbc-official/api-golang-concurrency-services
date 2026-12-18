# Idiomatic Go Backend Services, Context Timeouts, and Channels (Dịch vụ Backend Go Chuẩn mực, Context Timeouts và Channels)

> **Category / Danh mục:** Backend & API Architecture | **Repository:** `vbc-official/api-golang-concurrency-services` | **License:** MIT

- **EN:** Builds resilient, idiomatic Go backend services using context cancellation, bounded worker pools, errgroup concurrency, explicit error wrapping, and race-free channel orchestration.
- **VI:** **Dịch vụ Backend Go Chuẩn mực, Context Timeouts và Channels** - Phát triển dịch vụ backend Go bền bỉ bằng context cancellation, worker pool giới hạn, đồng thời với errgroup, bọc lỗi tường minh và điều phối channel không race condition.

---

## 1. Overview & Core Capabilities / Tổng quan & Chức năng

This bilingual SEO skill equips AI agents and practitioners with a complete, repeatable execution workflow for **Idiomatic Go Backend Services, Context Timeouts, and Channels** (**Dịch vụ Backend Go Chuẩn mực, Context Timeouts và Channels**):
1. **Input Schema Enforcement / Kiểm tra đầu vào:** Validates 4 required input fields before execution begins.
2. **Structured 5-Step Workflow / Quy trình 5 bước chuẩn:** Guides execution from discovery and standards checks through final deliverable generation.
3. **Guardrails & Quality Gate / Kiểm soát chất lượng:** Enforces domain rules, highlights common failure modes, and provides a 4-item verification checklist.

## 2. When to Use & Sample Prompts / Khi nào sử dụng & Câu lệnh mẫu

- Building high-throughput Go HTTP/gRPC microservices, proxies, or stream processors.
- Eliminating goroutine leaks, unbounded fan-out, and missing HTTP/DB timeouts in Go codebases.
- Designing clean Go package layouts with explicit interfaces owned by consumers.

**Sample Prompts (EN / VI):**
- *"Use `api-golang-concurrency-services` to execute Idiomatic Go Backend Services, Context Timeouts, and Channels for my current project."*
- *"Áp dụng skill `api-golang-concurrency-services` (Dịch vụ Backend Go Chuẩn mực, Context Timeouts và Channels) cho dự án hiện tại và xuất checklist nghiệm thu."*
- *"Generate the required input template and verification checklist for Idiomatic Go Backend Services, Context Timeouts, and Channels."*

## 3. Core Principles & Standards / Nguyên tắc & Tiêu chuẩn

- Every goroutine must have a clear owner and exit condition: never fire-and-forget goroutines without context cancellation and WaitGroup/errgroup tracking.
- Accept interfaces, return structs: define small, behavior-focused interfaces in the consuming package.
- Context is the first parameter: propagate ctx through all I/O calls, HTTP clients, and SQL queries, and never store ctx inside structs.

## 4. Required Inputs / Dữ liệu đầu vào

| Input Field | Requirement & Format |
| :--- | :--- |
| **Service Workload** | HTTP/gRPC handlers, fan-out downstream calls, or background worker pipelines. |
| **Timeout Budgets** | ReadHeaderTimeout, ReadTimeout, WriteTimeout, IdleTimeout, and per-RPC context deadlines. |
| **Concurrency Limits** | Max concurrent workers (errgroup.SetLimit / semaphore) and channel buffer sizes. |
| **Go Toolchain** | Go 1.22+ (enhanced http.ServeMux routing, log/slog, errors.Is/As). |

**Sample JSON Payload (`input.json`):**
```json
{
  "Service Workload": "<HTTP/gRPC handlers, fan-out downstream calls, or>",
  "Timeout Budgets": "<ReadHeaderTimeout, ReadTimeout, WriteTimeout, Id>",
  "Concurrency Limits": "<Max concurrent workers (errgroup.SetLimit / sema>",
  "Go Toolchain": "<Go 1.22+ (enhanced http.ServeMux routing, log/sl>"
}
```

## 5. Step-by-Step Workflow / Quy trình thực hiện từng bước

### Step 1: Harden http.Server and Outbound http.Client
  - Configure http.Server with explicit ReadHeaderTimeout, ReadTimeout, WriteTimeout, and IdleTimeout instead of using http.ListenAndServe defaults.
  - Construct a dedicated http.Client with Timeout and tuned http.Transport (MaxIdleConnsPerHost, DialContext timeout); never use http.DefaultClient.

### Step 2: Structure Bounded Concurrency with errgroup
  - Use golang.org/x/sync/errgroup with errgroup.WithContext(ctx) and g.SetLimit(N) for parallel downstream fan-out.
  - Ensure every goroutine selects on <-ctx.Done() so cancelled requests abort immediately without leaking goroutines.

### Step 3: Implement Worker Pools and Clean Channel Ownership
  - Follow the Go channel rule: the sender closes the channel, never the receiver.
  - Size buffered channels intentionally and handle context cancellation on both send and receive select branches.

### Step 4: Wrap Errors and Log with slog
  - Wrap errors with context using fmt.Errorf('fetching order %s: %w', id, err) and inspect with errors.Is / errors.As.
  - Emit structured JSON logs using standard library log/slog with request_id and trace_id attributes.

### Step 5: Verify with Race Detector and Leak Checks
  - Run go test -race ./... in CI on all concurrent packages.
  - Use goleak (go.uber.org/goleak) in tests to assert zero leaked goroutines after handler or worker shutdown.

## 6. Rules, Formulas & Guardrails / Quy tắc & Định mức kiểm soát

- Always call defer cancel() immediately after context.WithTimeout or context.WithCancel.
- Never use http.DefaultClient or http.DefaultServeMux in production services.
- All concurrent tests must pass go test -race -count=1 ./....

## 7. Common Pitfalls & Verification Checklist / Lỗi thường gặp & Checklist nghiệm thu

### Common Pitfalls to Avoid
- [!] Closing a channel from a consumer goroutine or multiple producers, causing a runtime panic: send on closed channel.
- [!] Launching unbounded goroutines inside a loop over user input or DB rows, exhausting memory and DB connection pools.
- [!] Ignoring errgroup context cancellation inside long-running loops, leaving orphan goroutines running after client disconnect.

### Verification Checklist
- [ ] Hardened http.Server and http.Client configurations with explicit timeouts.
- [ ] Bounded errgroup / worker-pool implementations respecting ctx.Done().
- [ ] Structured log/slog logging and %w error-wrapping conventions.
- [ ] go test -race and goleak verification passing.

## 8. Installation & Repository Layout / Hướng dẫn Cài đặt & Cấu trúc Kho

### Quick Install / Cài đặt nhanh
```bash
git clone https://github.com/vbc-official/api-golang-concurrency-services.git
```

- **Antigravity Plugin:** Copy this repository into `%USERPROFILE%\.gemini\config\plugins\api-golang-concurrency-services` (Windows) or `~/.gemini/config/plugins/api-golang-concurrency-services` (macOS/Linux).
- **Standalone Skill (Antigravity / Claude Code / Codex / Cursor / Gemini CLI):** Copy `skills/api-golang-concurrency-services/` into `.agents/skills/api-golang-concurrency-services` or `.claude/skills/api-golang-concurrency-services`.

### Repository Layout / Cấu trúc tệp
```text
api-golang-concurrency-services/
├── SKILL.md                              # Bilingual EN/VI agent instruction specification
├── skills/api-golang-concurrency-services/SKILL.md         # Plugin-compatible skill path
├── plugin.json                           # Antigravity plugin manifest
├── README.md                             # Bilingual EN/VI user & SEO guide
└── assets/icon.svg
```

## License / Giấy phép

MIT License - Copyright (c) 2026 Vietnam Enterprise Community Development Co., Ltd. (VBC).
