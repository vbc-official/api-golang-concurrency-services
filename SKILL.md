---
name: api-golang-concurrency-services
description: >-
  Use when: Building high-throughput Go HTTP/gRPC microservices, proxies, or stream processors. Builds resilient, idiomatic Go backend services using context cancellation, bounded worker pools, errgroup concurrency, explicit error wrapping, and race-free channel orchestration. Produces: Hardened http.Server and http.Client configurations with explicit timeouts. | Kích hoạt khi cần: Dịch vụ Backend Go Chuẩn mực, Context Timeouts và Channels - Phát triển dịch vụ backend Go bền bỉ bằng context cancellation, worker pool giới hạn, đồng thời với errgroup, bọc lỗi tường minh và điều phối channel không race condition..
---

# Idiomatic Go Backend Services, Context Timeouts, and Channels (Dịch vụ Backend Go Chuẩn mực, Context Timeouts và Channels)

> **Language Rule / Quy tắc ngôn ngữ:** Respond in the user's language (English or Vietnamese) or bilingually when requested.
> **Category / Danh mục:** Backend & API Architecture | **Repository:** `vbc-official/api-golang-concurrency-services`
> **VI Summary:** Phát triển dịch vụ backend Go bền bỉ bằng context cancellation, worker pool giới hạn, đồng thời với errgroup, bọc lỗi tường minh và điều phối channel không race condition.

## 1. When to Use / Khi nào kích hoạt
- Building high-throughput Go HTTP/gRPC microservices, proxies, or stream processors.
- Eliminating goroutine leaks, unbounded fan-out, and missing HTTP/DB timeouts in Go codebases.
- Designing clean Go package layouts with explicit interfaces owned by consumers.

## 2. Core Principles & Standards / Nguyên tắc & Tiêu chuẩn
- Every goroutine must have a clear owner and exit condition: never fire-and-forget goroutines without context cancellation and WaitGroup/errgroup tracking.
- Accept interfaces, return structs: define small, behavior-focused interfaces in the consuming package.
- Context is the first parameter: propagate ctx through all I/O calls, HTTP clients, and SQL queries, and never store ctx inside structs.

## 3. Required Inputs / Dữ liệu đầu vào
| Input Field | Requirement & Format |
| :--- | :--- |
| **Service Workload** | HTTP/gRPC handlers, fan-out downstream calls, or background worker pipelines. |
| **Timeout Budgets** | ReadHeaderTimeout, ReadTimeout, WriteTimeout, IdleTimeout, and per-RPC context deadlines. |
| **Concurrency Limits** | Max concurrent workers (errgroup.SetLimit / semaphore) and channel buffer sizes. |
| **Go Toolchain** | Go 1.22+ (enhanced http.ServeMux routing, log/slog, errors.Is/As). |

## 4. Step-by-Step Workflow / Quy trình thực hiện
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

## 5. Rules, Formulas & Guardrails / Quy tắc kiểm soát
- Always call defer cancel() immediately after context.WithTimeout or context.WithCancel.
- Never use http.DefaultClient or http.DefaultServeMux in production services.
- All concurrent tests must pass go test -race -count=1 ./....

## 6. Common Pitfalls & Verification Checklist / Lỗi thường gặp & Checklist nghiệm thu
### Common Pitfalls to Avoid
- [!] Closing a channel from a consumer goroutine or multiple producers, causing a runtime panic: send on closed channel.
- [!] Launching unbounded goroutines inside a loop over user input or DB rows, exhausting memory and DB connection pools.
- [!] Ignoring errgroup context cancellation inside long-running loops, leaving orphan goroutines running after client disconnect.

### Verification Checklist
- [ ] Hardened http.Server and http.Client configurations with explicit timeouts.
- [ ] Bounded errgroup / worker-pool implementations respecting ctx.Done().
- [ ] Structured log/slog logging and %w error-wrapping conventions.
- [ ] go test -race and goleak verification passing.
