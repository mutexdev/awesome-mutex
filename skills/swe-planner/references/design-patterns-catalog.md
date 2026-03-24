# Software Design Patterns Catalog

A practical reference for choosing the right pattern during architectural planning.
Patterns are organized by the problem they solve, not by GoF categories.

## Table of Contents

1. [SOLID Principles Quick Reference](#solid-principles-quick-reference)
2. [Clean Architecture Layers](#clean-architecture-layers)
3. [Patterns by Problem Domain](#patterns-by-problem-domain)
4. [When NOT to Use a Pattern](#when-not-to-use-a-pattern)
5. [Pattern Decision Trees](#pattern-decision-trees)

---

## SOLID Principles Quick Reference

These aren't patterns — they're the principles that make patterns work. Every plan
should evaluate whether the proposed approach respects these.

### Single Responsibility (SRP)

A module should have one reason to change. If a class handles HTTP parsing AND
business logic AND database queries, it has three reasons to change.

**Planning signal:** If a proposed change touches a file for unrelated reasons,
that file likely violates SRP and should be split as part of the plan.

### Open/Closed (OCP)

Modules should be open for extension, closed for modification. Add new behavior
by adding new code, not changing existing code.

**Planning signal:** If adding a new feature type requires modifying a switch
statement or if-else chain, the design needs a strategy or plugin pattern.

### Liskov Substitution (LSP)

Subtypes must be usable wherever their parent type is expected without breaking
behavior. The classic violation: a `Square` that extends `Rectangle` but breaks
when you set width ≠ height.

**Planning signal:** If your plan introduces an interface implementation that
throws "not supported" for some methods, you're violating LSP. Split the interface.

### Interface Segregation (ISP)

Clients should not depend on interfaces they don't use. Prefer many small,
focused interfaces over one large one.

**Planning signal:** If a proposed interface has >5 methods, consider splitting it.
If consumers only use 2 of 8 methods, the interface is too broad.

### Dependency Inversion (DIP)

High-level modules should not depend on low-level modules. Both should depend on
abstractions. Abstractions should not depend on details.

**Planning signal:** If your business logic imports database drivers or HTTP
libraries directly, it violates DIP. Introduce an interface at the boundary.

---

## Clean Architecture Layers

When planning a system's internal structure, think in layers with dependencies
pointing inward:

```
┌─────────────────────────────────────────┐
│         Infrastructure / UI             │  ← Frameworks, databases, HTTP
│  ┌─────────────────────────────────┐    │
│  │       Interface Adapters        │    │  ← Controllers, gateways, presenters
│  │  ┌─────────────────────────┐    │    │
│  │  │    Application / Use Cases│   │    │  ← Business rules orchestration
│  │  │  ┌─────────────────┐    │    │    │
│  │  │  │    Domain /     │    │    │    │  ← Entities, value objects,
│  │  │  │    Entities     │    │    │    │     domain logic (no dependencies)
│  │  │  └─────────────────┘    │    │    │
│  │  └─────────────────────────┘    │    │
│  └─────────────────────────────────┘    │
└─────────────────────────────────────────┘
```

**The dependency rule:** Source code dependencies must point inward. The inner
layers know nothing about the outer layers.

**When to apply:** This full layering is valuable for complex business domains.
For simple CRUD apps, a simpler two-layer approach (handlers + data access) is
often sufficient. Don't over-architect.

---

## Patterns by Problem Domain

### Data Access

**Repository Pattern**
- **Problem:** Business logic is coupled to database queries
- **Solution:** Define an interface for data access; implement it with your specific database
- **Use when:** You want testable business logic, or might swap storage backends
- **Skip when:** Simple CRUD with no business logic beyond validation

**Unit of Work**
- **Problem:** Multiple repository operations need to happen atomically
- **Solution:** Wrap related operations in a transaction-managing object
- **Use when:** Multi-step writes that must succeed or fail together

**Data Mapper / Active Record**
- **Data Mapper:** Objects are pure data; a separate mapper handles persistence. Better for complex domains.
- **Active Record:** Objects know how to save/load themselves. Simpler but couples domain to storage.
- **Choose:** Data Mapper for complex domains; Active Record for simple CRUD

### API Design

**Gateway / Adapter Pattern**
- **Problem:** External service APIs are unstable or don't match your domain model
- **Solution:** Wrap external calls in an adapter that translates to/from your domain types
- **Use when:** Calling any third-party API, external service, or legacy system

**Circuit Breaker**
- **Problem:** External service failures cascade into your system
- **Solution:** Track failures; after threshold, stop calling the service temporarily
- **States:** Closed (normal) → Open (failing, don't call) → Half-Open (try one request)
- **Use when:** Any external service call that could be slow or unavailable

**API Gateway / Backend-for-Frontend (BFF)**
- **Problem:** Multiple clients (web, mobile) need different API shapes
- **Solution:** A thin API layer per client type that orchestrates backend calls
- **Use when:** Your frontend needs differ significantly from your backend API shape

### Business Logic

**Strategy Pattern**
- **Problem:** Algorithm or behavior varies by context (e.g., payment methods, notification channels)
- **Solution:** Define an interface for the behavior; swap implementations at runtime
- **Use when:** You have a switch/case or if-else chain selecting different behaviors

**State Machine Pattern**
- **Problem:** Object behavior depends on its state, and transitions have rules
- **Solution:** Explicit state objects with defined transitions; no boolean soup
- **Use when:** Order processing, workflow engines, approval flows, connection lifecycle
- **Warning sign you need this:** Multiple boolean flags that interact (isActive && !isPaused && isVerified)

**Command Pattern**
- **Problem:** You need to encapsulate operations as objects (for undo, queuing, or logging)
- **Solution:** Each operation is an object with an `execute()` method
- **Use when:** Undo/redo functionality, job queues, audit logging of actions

**Chain of Responsibility**
- **Problem:** A request needs to pass through multiple handlers (validation, auth, logging, etc.)
- **Solution:** Chain handlers together; each decides to handle or pass along
- **Use when:** HTTP middleware pipelines, validation chains, approval workflows

### Structural Patterns

**Facade Pattern**
- **Problem:** A subsystem has many classes; clients need a simple interface
- **Solution:** A single class that delegates to the subsystem
- **Use when:** Wrapping a complex library or legacy system
- **Example:** A `NotificationService` that handles email, SMS, and push internally

**Decorator Pattern**
- **Problem:** You need to add behavior to objects dynamically without subclassing
- **Solution:** Wrap objects with decorators that add behavior before/after delegation
- **Use when:** Logging, caching, retry logic, rate limiting around existing services

**Composite Pattern**
- **Problem:** You need to treat individual objects and collections uniformly
- **Solution:** A tree structure where nodes and leaves share the same interface
- **Use when:** File systems, UI component trees, organizational hierarchies

### Creational Patterns

**Factory Pattern**
- **Problem:** Object creation is complex or varies by context
- **Solution:** A dedicated function/class handles construction
- **Use when:** Creating objects requires configuration, validation, or choosing between implementations
- **Skip when:** A simple constructor/struct literal suffices

**Builder Pattern**
- **Problem:** Object has many optional parameters; constructor becomes unwieldy
- **Solution:** A fluent interface that sets parameters step by step
- **Use when:** >4 optional parameters, or construction has validation steps

### Concurrency Patterns

**Worker Pool**
- **Problem:** Processing many items concurrently with bounded resources
- **Solution:** Fixed number of workers pulling from a shared queue
- **Use when:** Batch processing, request handling, background job processing

**Fan-Out/Fan-In**
- **Problem:** A task can be split into independent subtasks
- **Solution:** Distribute work across workers (fan-out), collect results (fan-in)
- **Use when:** Parallel API calls, parallel file processing, map-reduce style operations

**Pub/Sub (Observer)**
- **Problem:** Components need to react to events without tight coupling
- **Solution:** Publishers emit events; subscribers listen for events they care about
- **Use when:** Audit logging, real-time notifications, cross-service communication

### Resilience Patterns

**Retry with Backoff**
- **Problem:** Transient failures in external calls
- **Solution:** Retry with increasing delays (exponential backoff + jitter)
- **Use when:** Network calls, database connections, message queue operations
- **Limits:** Always set a max retry count; always add jitter to prevent thundering herd

**Bulkhead**
- **Problem:** One failing component exhausts resources for the entire system
- **Solution:** Isolate components into separate resource pools
- **Use when:** Multi-tenant systems, systems with varying reliability dependencies

**Timeout**
- **Problem:** External calls can hang indefinitely
- **Solution:** Always set timeouts on external calls; propagate via context
- **Use when:** Every external call. No exceptions.

---

## When NOT to Use a Pattern

Patterns solve specific problems. Applying them without the problem creates accidental
complexity. Here are common over-engineering signals:

| Signal | What's Happening | Better Approach |
|--------|-----------------|-----------------|
| "We might need it later" | Speculative generality | Build the simplest thing; refactor when the need is real |
| Interface with one implementation | Premature abstraction | Use the concrete type; extract interface when you need a second impl |
| Factory for simple objects | Unnecessary indirection | Use a constructor or literal |
| 3 layers of abstraction for CRUD | Over-architecture | Handler → database is fine for simple CRUD |
| Strategy pattern with 2 strategies | Over-pattern | An if/else is fine for 2 cases |
| Event bus for in-process communication | Distributed systems thinking in a monolith | Direct function calls |

**The Rule of Three:** Don't extract a pattern until you've seen the need three times.
The first time, just do it. The second time, note the duplication. The third time, extract.

---

## Pattern Decision Trees

### "How should I structure data access?"

```
Is the domain complex (>5 entity types with business rules)?
├── Yes → Repository Pattern + Domain Model
│   Is there complex querying? → Specification Pattern
│   Multiple write operations per request? → Unit of Work
└── No → Direct data access (ORM/query builder in handler)
    Is it just CRUD? → Active Record / simple DAO
```

### "How should I handle external service calls?"

```
Calling an external API?
├── Always wrap in an Adapter/Gateway
├── Can the service be slow/unavailable?
│   ├── Yes → Add Circuit Breaker
│   └── Add Timeout (always)
├── Can calls fail transiently?
│   └── Yes → Add Retry with Backoff
└── Is the response cacheable?
    └── Yes → Add Cache-Aside with TTL
```

### "How should I handle varying behavior?"

```
How many variants exist?
├── 2 → if/else is fine
├── 3-5 → Strategy Pattern
├── >5 → Strategy + Registry/Factory
└── Behavior varies by state?
    └── State Machine Pattern
```

### "How should I communicate between components?"

```
Same process?
├── Yes
│   ├── Synchronous? → Direct function call or method call
│   └── Async / decoupled? → In-process event bus (Observer)
└── Different processes?
    ├── Request/Response? → HTTP/gRPC
    ├── Fire-and-forget? → Message queue (Pub/Sub)
    └── Streaming? → WebSocket / SSE / gRPC streaming
```