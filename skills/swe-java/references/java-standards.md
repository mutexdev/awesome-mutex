# Java Coding Standards — Complete Reference

Read specific sections as needed. This file covers modern Java idioms (21+/25+),
design patterns, error handling, concurrency, testing, and security.

## Table of Contents

1. [Modern Java Idioms](#modern-java-idioms)
2. [Error Handling](#error-handling)
3. [Collections and Streams](#collections-and-streams)
4. [Concurrency](#concurrency)
5. [Design Pattern Recipes](#design-pattern-recipes)
6. [Testing Patterns](#testing-patterns)
7. [Security Checklist](#security-checklist)
8. [Performance Guidelines](#performance-guidelines)

---

## Modern Java Idioms

### Records (Java 16+, use everywhere in 21+)

Records replace POJOs for data carriers. They're immutable, have generated `equals`,
`hashCode`, `toString`, and a canonical constructor.

```java
// ✅ Modern — immutable, no boilerplate
public record UserDto(String id, String name, String email) {}

// Use compact constructors for validation
public record OrderRequest(String productId, int quantity) {
    public OrderRequest {
        if (quantity <= 0) throw new IllegalArgumentException("Quantity must be positive");
        productId = productId.strip(); // normalize input
    }
}

// Records can implement interfaces
public sealed interface ApiResponse<T> permits SuccessResponse, ErrorResponse {}
public record SuccessResponse<T>(T data) implements ApiResponse<T> {}
public record ErrorResponse<T>(String message, String code) implements ApiResponse<T> {}
```

**When NOT to use records:**
- JPA entities (Hibernate needs mutable proxies — use classes with `@Entity`)
- Classes that need to change after construction
- Classes with complex inheritance hierarchies

### Sealed Classes and Interfaces (Java 17+)

Seal a type when you know all possible subtypes. This enables exhaustive pattern matching.

```java
// Define the closed set of subtypes
public sealed interface PaymentMethod
    permits CreditCard, BankTransfer, DigitalWallet {}

public record CreditCard(String number, String cvv, YearMonth expiry) implements PaymentMethod {}
public record BankTransfer(String iban, String bic) implements PaymentMethod {}
public record DigitalWallet(String provider, String token) implements PaymentMethod {}

// Exhaustive switch — compiler warns if a subtype is missing
public BigDecimal calculateFee(PaymentMethod method) {
    return switch (method) {
        case CreditCard cc    -> cc.amount().multiply(new BigDecimal("0.029"));
        case BankTransfer bt  -> new BigDecimal("0.50");
        case DigitalWallet dw -> dw.amount().multiply(new BigDecimal("0.015"));
    };
}
```

### Pattern Matching (Java 21+)

**Pattern matching for `instanceof`:**
```java
// ✅ Modern — no explicit cast
if (obj instanceof String s && !s.isBlank()) {
    process(s);
}
```

**Pattern matching for `switch`:**
```java
// ✅ Modern — exhaustive, clean
public String describe(Object obj) {
    return switch (obj) {
        case Integer i when i > 0  -> "positive integer: " + i;
        case Integer i             -> "non-positive integer: " + i;
        case String s when s.isBlank() -> "blank string";
        case String s              -> "string: " + s;
        case null                  -> "null";
        default                    -> "unknown: " + obj.getClass().getSimpleName();
    };
}
```

**Record patterns (deconstructing records in switch/instanceof):**
```java
// ✅ Java 21+ — deconstruct records directly
if (response instanceof SuccessResponse<User>(var user)) {
    log.info("Found user: {}", user.name());
}
```

### Text Blocks

```java
// ✅ Multi-line strings — SQL, JSON, templates
String query = """
    SELECT u.id, u.name, u.email
    FROM users u
    WHERE u.status = :status
      AND u.created_at > :since
    ORDER BY u.created_at DESC
    """;
```

### `var` — Local Variable Type Inference

```java
// ✅ Use when type is obvious from the right side
var users = userRepository.findAll();           // List<User> is obvious
var response = restTemplate.getForEntity(url, String.class);
var mapper = new ObjectMapper();

// ❌ Don't use when type isn't obvious
var result = process(data);  // What type is result? Unclear.
```

### Virtual Threads (Java 21+)

Virtual threads are lightweight threads managed by the JVM. Use them for I/O-bound
concurrent workloads (HTTP calls, database queries, file I/O).

```java
// ✅ Create virtual threads for I/O-bound tasks
try (var executor = Executors.newVirtualThreadPerTaskExecutor()) {
    List<Future<String>> futures = urls.stream()
        .map(url -> executor.submit(() -> fetchUrl(url)))
        .toList();

    List<String> results = futures.stream()
        .map(f -> {
            try { return f.get(); }
            catch (Exception e) { throw new RuntimeException(e); }
        })
        .toList();
}

// Spring Boot 3.2+: enable virtual threads
// application.yml:
// spring.threads.virtual.enabled: true
```

**When NOT to use virtual threads:**
- CPU-bound computation (they don't parallelize CPU work better)
- When you need thread-local state (use scoped values instead in Java 25+)
- When using `synchronized` blocks that pin the carrier thread (use `ReentrantLock` instead)

### Scoped Values (Java 25 — final)

Replace `ThreadLocal` for passing contextual data through call chains:

```java
private static final ScopedValue<User> CURRENT_USER = ScopedValue.newInstance();

ScopedValue.runWhere(CURRENT_USER, authenticatedUser, () -> {
    // Any code in this scope can access CURRENT_USER.get()
    processRequest();
});
```

---

## Error Handling

### Exception Hierarchy

```java
// Base for all business exceptions
public abstract class BusinessException extends RuntimeException {
    private final String errorCode;

    protected BusinessException(String message, String errorCode) {
        super(message);
        this.errorCode = errorCode;
    }

    public String getErrorCode() { return errorCode; }
}

// Specific business exceptions
public class EntityNotFoundException extends BusinessException {
    public EntityNotFoundException(String entityType, Object id) {
        super("%s not found with id: %s".formatted(entityType, id), "NOT_FOUND");
    }
}

public class InsufficientInventoryException extends BusinessException {
    public InsufficientInventoryException(String productId, int requested, int available) {
        super("Insufficient inventory for product %s: requested %d, available %d"
            .formatted(productId, requested, available), "INSUFFICIENT_INVENTORY");
    }
}
```

### Global Exception Handler (Spring Boot)

```java
@RestControllerAdvice
public class GlobalExceptionHandler {

    @ExceptionHandler(EntityNotFoundException.class)
    public ResponseEntity<ErrorResponse> handleNotFound(EntityNotFoundException ex) {
        return ResponseEntity.status(404)
            .body(new ErrorResponse(ex.getMessage(), ex.getErrorCode()));
    }

    @ExceptionHandler(MethodArgumentNotValidException.class)
    public ResponseEntity<ErrorResponse> handleValidation(MethodArgumentNotValidException ex) {
        var errors = ex.getBindingResult().getFieldErrors().stream()
            .map(e -> "%s: %s".formatted(e.getField(), e.getDefaultMessage()))
            .toList();
        return ResponseEntity.badRequest()
            .body(new ErrorResponse("Validation failed", "VALIDATION_ERROR", errors));
    }
}
```

### Optional Usage

```java
// ✅ Return Optional from methods that may not find a result
public Optional<User> findByEmail(String email) {
    return userRepository.findByEmail(email);
}

// ✅ Chain operations
String displayName = findByEmail(email)
    .map(User::displayName)
    .orElse("Unknown User");

// ✅ Throw if required
User user = findByEmail(email)
    .orElseThrow(() -> new EntityNotFoundException("User", email));

// ❌ Never use Optional as a method parameter
// ❌ Never use Optional as a field
// ❌ Never call .get() without .isPresent() — use orElse/orElseThrow
```

---

## Collections and Streams

### Immutable Collections

```java
// ✅ Prefer immutable when you won't modify
var names = List.of("Alice", "Bob", "Charlie");
var config = Map.of("key1", "value1", "key2", "value2");
var tags = Set.of("urgent", "reviewed");

// ✅ Collect stream to unmodifiable list
var filtered = items.stream()
    .filter(Item::isActive)
    .toList(); // Returns unmodifiable list (Java 16+)
```

### Stream Best Practices

```java
// ✅ Good — clear, readable transformation pipeline
var activeUserEmails = users.stream()
    .filter(User::isActive)
    .map(User::email)
    .sorted()
    .toList();

// ✅ Good — grouping
var usersByDepartment = users.stream()
    .collect(Collectors.groupingBy(User::department));

// ❌ Bad — too complex, hard to debug. Use a for-loop.
var result = items.stream()
    .flatMap(i -> i.getSubItems().stream()
        .filter(s -> s.matches(complexPredicate))
        .map(s -> {
            /* 10 lines of transformation */
        }))
    .collect(Collectors.toMap(..., ..., (a, b) -> {
        /* merge function */
    }));

// ✅ Better — break it up
var matchingSubItems = new ArrayList<ProcessedItem>();
for (var item : items) {
    for (var sub : item.getSubItems()) {
        if (sub.matches(complexPredicate)) {
            matchingSubItems.add(processSubItem(sub));
        }
    }
}
```

### Map Patterns

```java
// ✅ computeIfAbsent instead of check-then-put
Map<String, List<Order>> ordersByCustomer = new HashMap<>();
ordersByCustomer.computeIfAbsent(customerId, k -> new ArrayList<>()).add(order);

// ✅ getOrDefault instead of null check
int count = wordCounts.getOrDefault(word, 0);

// ✅ Map.entry for map literals (Java 9+)
var headers = Map.ofEntries(
    Map.entry("Content-Type", "application/json"),
    Map.entry("Authorization", "Bearer " + token)
);
```

---

## Concurrency

### Virtual Thread Patterns (Java 21+)

```java
// Pattern: Scatter-gather with virtual threads
public List<PriceQuote> getQuotesFromProviders(List<PriceProvider> providers) {
    try (var executor = Executors.newVirtualThreadPerTaskExecutor()) {
        var futures = providers.stream()
            .map(provider -> executor.submit(() -> provider.getQuote()))
            .toList();

        return futures.stream()
            .map(future -> {
                try { return future.get(5, TimeUnit.SECONDS); }
                catch (TimeoutException e) { return PriceQuote.unavailable(); }
                catch (Exception e) { throw new RuntimeException(e); }
            })
            .toList();
    }
}
```

### Structured Concurrency (Java 25 — preview)

```java
// Structured concurrency ensures child tasks are bounded by parent scope
try (var scope = new StructuredTaskScope.ShutdownOnFailure()) {
    Subtask<User> userTask = scope.fork(() -> fetchUser(userId));
    Subtask<List<Order>> ordersTask = scope.fork(() -> fetchOrders(userId));

    scope.join().throwIfFailed();

    return new UserDashboard(userTask.get(), ordersTask.get());
}
```

### Thread Safety

```java
// ✅ Use ReentrantLock instead of synchronized (better with virtual threads)
private final ReentrantLock lock = new ReentrantLock();

public void updateCounter() {
    lock.lock();
    try {
        counter++;
    } finally {
        lock.unlock();
    }
}

// ✅ Use ConcurrentHashMap for thread-safe maps
private final ConcurrentHashMap<String, UserSession> sessions = new ConcurrentHashMap<>();

// ✅ Use AtomicInteger/AtomicLong for counters
private final AtomicLong requestCount = new AtomicLong();
```

---

## Design Pattern Recipes

### Repository Pattern (with Spring Data)

```java
// Repository interface — Spring Data generates the implementation
public interface OrderRepository extends JpaRepository<Order, Long> {

    List<Order> findByCustomerIdAndStatus(Long customerId, OrderStatus status);

    @Query("SELECT o FROM Order o JOIN FETCH o.items WHERE o.id = :id")
    Optional<Order> findByIdWithItems(@Param("id") Long id);

    @Modifying
    @Query("UPDATE Order o SET o.status = :status WHERE o.id = :id")
    int updateStatus(@Param("id") Long id, @Param("status") OrderStatus status);
}
```

### Strategy Pattern

```java
// When behaviour varies by type — replace if-else chains
public sealed interface DiscountStrategy permits
    PercentageDiscount, FixedAmountDiscount, BuyOneGetOneFree {

    BigDecimal apply(BigDecimal originalPrice, int quantity);
}

public record PercentageDiscount(BigDecimal percentage) implements DiscountStrategy {
    public BigDecimal apply(BigDecimal price, int quantity) {
        return price.multiply(BigDecimal.ONE.subtract(percentage));
    }
}

// Registry of strategies
@Component
public class DiscountStrategyFactory {
    private final Map<String, DiscountStrategy> strategies;

    public DiscountStrategyFactory(List<DiscountStrategy> strategyList) {
        this.strategies = strategyList.stream()
            .collect(Collectors.toMap(s -> s.getClass().getSimpleName(), Function.identity()));
    }

    public DiscountStrategy getStrategy(String type) {
        return Optional.ofNullable(strategies.get(type))
            .orElseThrow(() -> new IllegalArgumentException("Unknown discount type: " + type));
    }
}
```

### Builder Pattern

```java
// Use Lombok @Builder or write manually for objects with many optional fields
public record SearchCriteria(
    String query,
    List<String> filters,
    int page,
    int size,
    String sortBy,
    SortDirection sortDirection
) {
    public static Builder builder() { return new Builder(); }

    public static class Builder {
        private String query = "";
        private List<String> filters = List.of();
        private int page = 0;
        private int size = 20;
        private String sortBy = "createdAt";
        private SortDirection sortDirection = SortDirection.DESC;

        public Builder query(String query) { this.query = query; return this; }
        public Builder filters(List<String> filters) { this.filters = filters; return this; }
        public Builder page(int page) { this.page = page; return this; }
        public Builder size(int size) { this.size = size; return this; }
        public Builder sortBy(String sortBy) { this.sortBy = sortBy; return this; }
        public Builder sortDirection(SortDirection dir) { this.sortDirection = dir; return this; }
        public SearchCriteria build() {
            return new SearchCriteria(query, filters, page, size, sortBy, sortDirection);
        }
    }
}
```

---

## Testing Patterns

### Service Unit Test (JUnit 5 + Mockito)

```java
@ExtendWith(MockitoExtension.class)
class OrderServiceTest {

    @Mock OrderRepository orderRepository;
    @Mock InventoryService inventoryService;
    @Mock EventPublisher eventPublisher;

    OrderService orderService; // class under test

    @BeforeEach
    void setUp() {
        orderService = new OrderService(orderRepository, inventoryService, eventPublisher);
    }

    @Test
    void shouldCreateOrderWhenInventorySufficient() {
        // Arrange
        var request = new CreateOrderRequest("PROD-1", 5);
        when(inventoryService.checkAvailability("PROD-1", 5)).thenReturn(true);
        when(orderRepository.save(any(Order.class))).thenAnswer(inv -> {
            Order o = inv.getArgument(0);
            return o.withId(1L); // return with generated ID
        });

        // Act
        var result = orderService.createOrder(request);

        // Assert
        assertThat(result.id()).isEqualTo(1L);
        assertThat(result.status()).isEqualTo(OrderStatus.CREATED);
        verify(eventPublisher).publish(any(OrderCreatedEvent.class));
    }

    @Test
    void shouldRejectOrderWhenInventoryInsufficient() {
        var request = new CreateOrderRequest("PROD-1", 100);
        when(inventoryService.checkAvailability("PROD-1", 100)).thenReturn(false);

        assertThatThrownBy(() -> orderService.createOrder(request))
            .isInstanceOf(InsufficientInventoryException.class)
            .hasMessageContaining("PROD-1");

        verify(orderRepository, never()).save(any());
    }

    @ParameterizedTest
    @ValueSource(ints = {0, -1, -100})
    void shouldRejectOrderWithInvalidQuantity(int quantity) {
        var request = new CreateOrderRequest("PROD-1", quantity);

        assertThatThrownBy(() -> orderService.createOrder(request))
            .isInstanceOf(IllegalArgumentException.class);
    }
}
```

### Controller Slice Test (Spring Boot)

```java
@WebMvcTest(OrderController.class)
class OrderControllerTest {

    @Autowired MockMvc mockMvc;
    @MockBean OrderService orderService;

    @Test
    void shouldReturn201WhenOrderCreated() throws Exception {
        var response = new OrderResponse(1L, "PROD-1", 5, OrderStatus.CREATED);
        when(orderService.createOrder(any())).thenReturn(response);

        mockMvc.perform(post("/api/orders")
                .contentType(MediaType.APPLICATION_JSON)
                .content("""
                    {"productId": "PROD-1", "quantity": 5}
                    """))
            .andExpect(status().isCreated())
            .andExpect(jsonPath("$.id").value(1))
            .andExpect(jsonPath("$.status").value("CREATED"));
    }

    @Test
    void shouldReturn400WhenQuantityNegative() throws Exception {
        mockMvc.perform(post("/api/orders")
                .contentType(MediaType.APPLICATION_JSON)
                .content("""
                    {"productId": "PROD-1", "quantity": -1}
                    """))
            .andExpect(status().isBadRequest());
    }
}
```

### Repository Slice Test

```java
@DataJpaTest
class OrderRepositoryTest {

    @Autowired OrderRepository orderRepository;
    @Autowired TestEntityManager entityManager;

    @Test
    void shouldFindOrdersByCustomerAndStatus() {
        var customer = entityManager.persist(new Customer("Alice"));
        var order1 = entityManager.persist(new Order(customer, OrderStatus.ACTIVE));
        var order2 = entityManager.persist(new Order(customer, OrderStatus.COMPLETED));
        entityManager.flush();

        var result = orderRepository.findByCustomerIdAndStatus(
            customer.getId(), OrderStatus.ACTIVE);

        assertThat(result).hasSize(1);
        assertThat(result.get(0).getId()).isEqualTo(order1.getId());
    }
}
```

---

## Security Checklist

Apply to every Java application:

- [ ] Validate all input at API boundaries (use `@Valid` + Jakarta Validation)
- [ ] Use parameterised queries — never concatenate user input into SQL/JPQL
- [ ] Hash passwords with BCrypt, Argon2, or PBKDF2 — never plain text or MD5/SHA
- [ ] Don't log passwords, tokens, PII, or full credit card numbers
- [ ] Use HTTPS everywhere — configure TLS in production
- [ ] Set secure flags on cookies (`HttpOnly`, `Secure`, `SameSite`)
- [ ] Implement rate limiting on authentication endpoints
- [ ] Use `@PreAuthorize` or method-level security for authorization checks
- [ ] Keep dependencies updated — run `mvn versions:display-dependency-updates`
- [ ] Don't expose stack traces in production error responses
- [ ] Use `SecureRandom` for security-sensitive random values
- [ ] Validate file uploads (MIME type, size limits, no path traversal)

---

## Performance Guidelines

### JVM Tuning Basics

```bash
# Modern JVM flags for Java 21+/25+
java -XX:+UseZGC            # Low-latency GC (recommended for most apps)
     -XX:+UseCompactObjectHeaders  # Java 25: reduce memory per object
     -Xmx2g -Xms2g          # Set heap size (equal min/max avoids resizing)
     -jar app.jar
```

### Common Performance Wins

| Issue | Fix |
|-------|-----|
| N+1 queries | Use `JOIN FETCH` in JPQL or `@EntityGraph` |
| Slow serialization | Use records (no reflection-based access needed) |
| Thread pool exhaustion | Virtual threads (Java 21+) |
| Large response payloads | Pagination + field projection |
| Repeated computation | Cache with `@Cacheable` (Spring) or `Map.computeIfAbsent` |
| String building in loops | `StringBuilder` or `String.join()` |
| Unnecessary autoboxing | Prefer primitives (`int` over `Integer`) |
| Full table scans | Add database indexes for frequent WHERE/ORDER BY columns |