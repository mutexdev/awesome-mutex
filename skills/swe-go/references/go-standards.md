# Go Coding Standards — Complete Reference

This file contains detailed patterns, recipes, and rules for writing production-grade Go.
Read specific sections as needed — you don't need to load this entire file for every task.

## Table of Contents

1. [Error Handling Patterns](#error-handling-patterns)
2. [Concurrency Recipes](#concurrency-recipes)
3. [HTTP Server Patterns](#http-server-patterns)
4. [Database Access](#database-access)
5. [Testing Patterns](#testing-patterns)
6. [Security Checklist](#security-checklist)
7. [Performance Guidelines](#performance-guidelines)
8. [Logging & Observability](#logging--observability)
9. [Dependency Injection](#dependency-injection)
10. [Common Patterns](#common-patterns)

---

## Error Handling Patterns

### Wrapping Errors with Context

Always wrap errors to build a trace:

```go
user, err := repo.FindByID(ctx, id)
if err != nil {
    return nil, fmt.Errorf("finding user %s: %w", id, err)
}
```

### Custom Error Types

Use when callers need to branch on error kind:

```go
type NotFoundError struct {
    Resource string
    ID       string
}

func (e *NotFoundError) Error() string {
    return fmt.Sprintf("%s %s not found", e.Resource, e.ID)
}

// Check with errors.As:
var nf *NotFoundError
if errors.As(err, &nf) {
    http.Error(w, nf.Error(), http.StatusNotFound)
    return
}
```

### Sentinel Errors

Use for well-known conditions:

```go
var (
    ErrNotFound     = errors.New("not found")
    ErrUnauthorized = errors.New("unauthorized")
    ErrConflict     = errors.New("conflict")
)

// Check with errors.Is:
if errors.Is(err, ErrNotFound) {
    // handle not found
}
```

### Error Handling Rules

- Never ignore errors: `_ = doSomething()` is forbidden
- Never return `nil, nil` — always return a value or an error
- Avoid `panic` outside of `main` or truly unrecoverable scenarios
- Use `%w` for wrapping (enables `errors.Is` / `errors.As`)
- Use `%v` only when you intentionally want to break the error chain
- Errors should read as a call trace: `"creating order: validating items: item 3: price must be positive"`

---

## Concurrency Recipes

### Worker Pool

```go
func processItems(ctx context.Context, items []Item, workers int) error {
    g, ctx := errgroup.WithContext(ctx)
    ch := make(chan Item)

    // Fan out workers
    for i := 0; i < workers; i++ {
        g.Go(func() error {
            for item := range ch {
                if err := process(ctx, item); err != nil {
                    return fmt.Errorf("processing item %s: %w", item.ID, err)
                }
            }
            return nil
        })
    }

    // Fan in work
    g.Go(func() error {
        defer close(ch)
        for _, item := range items {
            select {
            case ch <- item:
            case <-ctx.Done():
                return ctx.Err()
            }
        }
        return nil
    })

    return g.Wait()
}
```

### Context Cancellation

```go
func longOperation(ctx context.Context) error {
    for i := 0; i < 1000; i++ {
        select {
        case <-ctx.Done():
            return ctx.Err()
        default:
            // do work
        }
    }
    return nil
}
```

### Safe Goroutine Launch

Never launch unbounded goroutines. Always use one of:

```go
// Option 1: errgroup (preferred for batch work)
g, ctx := errgroup.WithContext(ctx)
g.Go(func() error { return doWork(ctx) })
if err := g.Wait(); err != nil { ... }

// Option 2: WaitGroup (when you don't need error collection)
var wg sync.WaitGroup
wg.Add(1)
go func() {
    defer wg.Done()
    doWork(ctx)
}()
wg.Wait()

// Option 3: Done channel (for long-lived background goroutines)
done := make(chan struct{})
go func() {
    defer close(done)
    runBackground(ctx)
}()
<-done
```

### Mutex vs Channel Decision

- **Mutex**: Protecting shared state (counters, maps, caches)
- **Channel**: Communicating between goroutines, signaling, fan-out/fan-in
- **Rule of thumb**: If you're passing ownership of data, use a channel.
  If you're protecting access to data, use a mutex.

---

## HTTP Server Patterns

### Handler Structure

Keep handlers thin — they parse input, call a service, format output:

```go
func (h *Handler) CreateUser(w http.ResponseWriter, r *http.Request) {
    var req CreateUserRequest
    if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
        h.respondError(w, http.StatusBadRequest, "invalid request body")
        return
    }

    if err := req.Validate(); err != nil {
        h.respondError(w, http.StatusBadRequest, err.Error())
        return
    }

    user, err := h.userService.Create(r.Context(), req)
    if err != nil {
        h.handleServiceError(w, err)
        return
    }

    h.respondJSON(w, http.StatusCreated, user)
}
```

### Response Helpers

```go
func (h *Handler) respondJSON(w http.ResponseWriter, code int, data any) {
    w.Header().Set("Content-Type", "application/json")
    w.WriteHeader(code)
    if err := json.NewEncoder(w).Encode(data); err != nil {
        h.logger.Error("encoding response", "error", err)
    }
}

func (h *Handler) respondError(w http.ResponseWriter, code int, msg string) {
    h.respondJSON(w, code, map[string]string{"error": msg})
}
```

### Middleware Pattern

```go
func LoggingMiddleware(logger *slog.Logger) func(http.Handler) http.Handler {
    return func(next http.Handler) http.Handler {
        return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
            start := time.Now()
            next.ServeHTTP(w, r)
            logger.Info("request",
                "method", r.Method,
                "path", r.URL.Path,
                "duration", time.Since(start),
            )
        })
    }
}
```

### Graceful Shutdown

```go
func main() {
    srv := &http.Server{
        Addr:         ":8080",
        Handler:      router,
        ReadTimeout:  10 * time.Second,
        WriteTimeout: 30 * time.Second,
        IdleTimeout:  60 * time.Second,
    }

    go func() {
        if err := srv.ListenAndServe(); err != nil && err != http.ErrServerClosed {
            log.Fatalf("listen: %v", err)
        }
    }()

    quit := make(chan os.Signal, 1)
    signal.Notify(quit, syscall.SIGINT, syscall.SIGTERM)
    <-quit

    ctx, cancel := context.WithTimeout(context.Background(), 30*time.Second)
    defer cancel()
    if err := srv.Shutdown(ctx); err != nil {
        log.Fatalf("shutdown: %v", err)
    }
}
```

---

## Database Access

### Repository Pattern

```go
type UserRepository struct {
    db *sql.DB
}

func (r *UserRepository) FindByID(ctx context.Context, id string) (*User, error) {
    var u User
    err := r.db.QueryRowContext(ctx,
        `SELECT id, name, email, created_at FROM users WHERE id = $1`, id,
    ).Scan(&u.ID, &u.Name, &u.Email, &u.CreatedAt)

    if errors.Is(err, sql.ErrNoRows) {
        return nil, &NotFoundError{Resource: "user", ID: id}
    }
    if err != nil {
        return nil, fmt.Errorf("querying user %s: %w", id, err)
    }
    return &u, nil
}
```

### Transaction Helper

```go
func WithTx(ctx context.Context, db *sql.DB, fn func(tx *sql.Tx) error) error {
    tx, err := db.BeginTx(ctx, nil)
    if err != nil {
        return fmt.Errorf("beginning transaction: %w", err)
    }

    if err := fn(tx); err != nil {
        if rbErr := tx.Rollback(); rbErr != nil {
            return fmt.Errorf("rollback failed: %v (original: %w)", rbErr, err)
        }
        return err
    }

    if err := tx.Commit(); err != nil {
        return fmt.Errorf("committing transaction: %w", err)
    }
    return nil
}
```

### Rules

- Always use parameterized queries — never string concatenation
- Always pass `context.Context` to database calls
- Close `*sql.Rows` with `defer rows.Close()`
- Check `rows.Err()` after iteration
- Set connection pool limits: `db.SetMaxOpenConns()`, `db.SetMaxIdleConns()`

---

## Testing Patterns

### Table-Driven Tests

The default pattern for all tests:

```go
func TestCalculateDiscount(t *testing.T) {
    tests := []struct {
        name     string
        price    float64
        quantity int
        want     float64
        wantErr  bool
    }{
        {"no discount under 10", 100, 5, 500, false},
        {"10% discount over 10", 100, 15, 1350, false},
        {"zero quantity", 100, 0, 0, false},
        {"negative price", -1, 5, 0, true},
    }
    for _, tt := range tests {
        t.Run(tt.name, func(t *testing.T) {
            got, err := CalculateDiscount(tt.price, tt.quantity)
            if (err != nil) != tt.wantErr {
                t.Fatalf("error = %v, wantErr = %v", err, tt.wantErr)
            }
            if got != tt.want {
                t.Errorf("got %v, want %v", got, tt.want)
            }
        })
    }
}
```

### Test Helpers

```go
func newTestServer(t *testing.T) (*httptest.Server, *Handler) {
    t.Helper()
    h := &Handler{
        userService: &mockUserService{},
        logger:      slog.New(slog.NewTextHandler(io.Discard, nil)),
    }
    srv := httptest.NewServer(h.Routes())
    t.Cleanup(srv.Close)
    return srv, h
}
```

### Interface Mocks

Define interfaces at the point of use, then mock:

```go
// In the service package (where it's used)
type UserStore interface {
    FindByID(ctx context.Context, id string) (*User, error)
    Create(ctx context.Context, u *User) error
}

// In test file
type mockUserStore struct {
    findByIDFn func(ctx context.Context, id string) (*User, error)
    createFn   func(ctx context.Context, u *User) error
}

func (m *mockUserStore) FindByID(ctx context.Context, id string) (*User, error) {
    return m.findByIDFn(ctx, id)
}

func (m *mockUserStore) Create(ctx context.Context, u *User) error {
    return m.createFn(ctx, u)
}
```

### Benchmarks

For performance-critical code:

```go
func BenchmarkSerialize(b *testing.B) {
    data := generateTestData()
    b.ResetTimer()
    for i := 0; i < b.N; i++ {
        _ = Serialize(data)
    }
}
```

---

## Security Checklist

Apply to every change:

- [ ] All user inputs are validated (type, length, range)
- [ ] SQL queries use parameterized statements
- [ ] No secrets in logs or error messages
- [ ] Authorization checks are in place
- [ ] HTTP timeouts are configured
- [ ] CORS is restricted to known origins
- [ ] Rate limiting on public endpoints
- [ ] TLS for all external communication
- [ ] Sensitive data is not in URL query parameters

---

## Performance Guidelines

### Defaults

- Write clear code first; optimize only when measurements show a problem
- Use `pprof` for CPU and memory profiling
- Use benchmarks (`go test -bench`) for hot paths

### Common Optimizations

- **Avoid unnecessary allocations**: Pre-allocate slices with `make([]T, 0, cap)`
- **Reuse buffers**: Use `sync.Pool` for frequently allocated objects
- **Minimize interface conversions**: They can cause allocations
- **String building**: Use `strings.Builder` instead of `+` concatenation
- **JSON encoding**: Consider `encoding/json/v2` or code generation for hot paths

### Rules

- Never optimize without profiling data
- Add benchmarks before and after optimization
- Document why an optimization exists (future readers need context)

---

## Logging & Observability

### Structured Logging with slog

```go
logger := slog.New(slog.NewJSONHandler(os.Stdout, &slog.HandlerOptions{
    Level: slog.LevelInfo,
}))

logger.Info("user created",
    "user_id", user.ID,
    "email", user.Email,
    "duration_ms", time.Since(start).Milliseconds(),
)
```

### Rules

- Use structured logging (slog, zerolog, or zap) — never `fmt.Println`
- Log at appropriate levels: Debug for dev details, Info for operations, Warn for
  recoverable issues, Error for failures
- Include request ID / trace ID in all log lines
- Never log passwords, tokens, or PII
- Log at service boundaries (incoming requests, outgoing calls)

---

## Dependency Injection

### Constructor Pattern

```go
type OrderService struct {
    repo   OrderRepository
    mailer Mailer
    logger *slog.Logger
}

func NewOrderService(repo OrderRepository, mailer Mailer, logger *slog.Logger) *OrderService {
    return &OrderService{
        repo:   repo,
        mailer: mailer,
        logger: logger,
    }
}
```

### Rules

- Pass dependencies via constructors, not globals
- Accept interfaces, return structs
- Keep the dependency graph shallow (2–3 levels max)
- Avoid DI frameworks — manual wiring in `main` is fine for most Go projects

---

## Common Patterns

### Options Pattern (for complex configuration)

```go
type ServerOption func(*Server)

func WithPort(port int) ServerOption {
    return func(s *Server) { s.port = port }
}

func WithLogger(l *slog.Logger) ServerOption {
    return func(s *Server) { s.logger = l }
}

func NewServer(opts ...ServerOption) *Server {
    s := &Server{port: 8080, logger: slog.Default()}
    for _, opt := range opts {
        opt(s)
    }
    return s
}
```

### Builder Pattern (for constructing complex objects)

Use sparingly — only when there are many optional fields and validation logic:

```go
type QueryBuilder struct {
    table   string
    wheres  []string
    args    []any
    orderBy string
    limit   int
}

func (qb *QueryBuilder) Where(clause string, args ...any) *QueryBuilder {
    qb.wheres = append(qb.wheres, clause)
    qb.args = append(qb.args, args...)
    return qb
}
```

### Retry with Backoff

```go
func retry(ctx context.Context, maxAttempts int, fn func() error) error {
    var lastErr error
    for i := 0; i < maxAttempts; i++ {
        if err := fn(); err != nil {
            lastErr = err
            backoff := time.Duration(1<<uint(i)) * 100 * time.Millisecond
            select {
            case <-time.After(backoff):
            case <-ctx.Done():
                return ctx.Err()
            }
            continue
        }
        return nil
    }
    return fmt.Errorf("after %d attempts: %w", maxAttempts, lastErr)
}
```