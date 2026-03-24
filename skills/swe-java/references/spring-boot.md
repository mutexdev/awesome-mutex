# Spring Boot Reference — Complete Guide

Read specific sections as needed. This file covers Spring Boot 3.x patterns,
configuration, REST APIs, JPA, security, testing, and observability.

## Table of Contents

1. [Configuration Best Practices](#configuration-best-practices)
2. [REST API Patterns](#rest-api-patterns)
3. [JPA and Hibernate Patterns](#jpa-and-hibernate-patterns)
4. [Spring Security](#spring-security)
5. [Testing with Spring Boot](#testing-with-spring-boot)
6. [Observability and Monitoring](#observability-and-monitoring)
7. [Spring Boot 3.x Migration Notes](#spring-boot-3x-migration-notes)

---

## Configuration Best Practices

### `application.yml` Structure

```yaml
spring:
  application:
    name: my-service
  datasource:
    url: jdbc:postgresql://${DB_HOST:localhost}:${DB_PORT:5432}/${DB_NAME:mydb}
    username: ${DB_USER:postgres}
    password: ${DB_PASSWORD:secret}
    hikari:
      maximum-pool-size: ${DB_POOL_SIZE:10}
      minimum-idle: 5
      connection-timeout: 30000
  jpa:
    open-in-view: false   # Disable OSIV — it causes lazy loading issues in production
    hibernate:
      ddl-auto: validate  # Never use 'update' or 'create' in production
    properties:
      hibernate:
        default_batch_fetch_size: 16
        jdbc.batch_size: 50
        order_inserts: true
        order_updates: true
  flyway:
    enabled: true
    locations: classpath:db/migration

server:
  port: ${SERVER_PORT:8080}
  shutdown: graceful

management:
  endpoints:
    web:
      exposure:
        include: health,info,metrics,prometheus
```

**Key settings:**
- `open-in-view: false` — disabling Open Session In View is critical. It prevents
  lazy loading from happening in the controller layer (which causes N+1 queries and
  unpredictable performance). Fetch everything you need in the service layer.
- `ddl-auto: validate` — in production, use Flyway or Liquibase for migrations.
  `validate` ensures the schema matches your entities without modifying the database.
- `shutdown: graceful` — allows in-flight requests to complete before the app stops.

### `@ConfigurationProperties` (Preferred over `@Value`)

```java
@ConfigurationProperties(prefix = "app.email")
public record EmailProperties(
    String from,
    String host,
    int port,
    boolean useTls,
    Duration timeout
) {}

// Enable in main class
@SpringBootApplication
@EnableConfigurationProperties(EmailProperties.class)
public class Application { ... }

// Usage — inject like any other bean
@Service
public class EmailService {
    private final EmailProperties emailProperties;

    public EmailService(EmailProperties emailProperties) {
        this.emailProperties = emailProperties;
    }
}
```

**Why `@ConfigurationProperties` over `@Value`:**
- Type-safe and validated at startup
- Groups related properties together
- Works with records for immutability
- IDE autocompletion support

### Profiles

```yaml
# application-dev.yml — developer-friendly defaults
spring:
  jpa:
    show-sql: true
    properties:
      hibernate:
        format_sql: true
logging:
  level:
    com.company.app: DEBUG

# application-prod.yml — production settings
spring:
  jpa:
    show-sql: false
logging:
  level:
    root: WARN
    com.company.app: INFO
```

---

## REST API Patterns

### Controller Structure

```java
@RestController
@RequestMapping("/api/v1/orders")
@RequiredArgsConstructor  // Lombok — or write constructor manually
public class OrderController {

    private final OrderService orderService;

    @GetMapping
    public ResponseEntity<Page<OrderResponse>> listOrders(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        var result = orderService.findAll(PageRequest.of(page, size));
        return ResponseEntity.ok(result);
    }

    @GetMapping("/{id}")
    public ResponseEntity<OrderResponse> getOrder(@PathVariable Long id) {
        return ResponseEntity.ok(orderService.findById(id));
    }

    @PostMapping
    public ResponseEntity<OrderResponse> createOrder(
            @Valid @RequestBody CreateOrderRequest request) {
        var created = orderService.create(request);
        var location = URI.create("/api/v1/orders/" + created.id());
        return ResponseEntity.created(location).body(created);
    }

    @PutMapping("/{id}")
    public ResponseEntity<OrderResponse> updateOrder(
            @PathVariable Long id,
            @Valid @RequestBody UpdateOrderRequest request) {
        return ResponseEntity.ok(orderService.update(id, request));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> deleteOrder(@PathVariable Long id) {
        orderService.delete(id);
        return ResponseEntity.noContent().build();
    }
}
```

### Request Validation

```java
// Use records with Jakarta Validation annotations
public record CreateOrderRequest(
    @NotBlank(message = "Product ID is required")
    String productId,

    @Min(value = 1, message = "Quantity must be at least 1")
    @Max(value = 10000, message = "Quantity cannot exceed 10000")
    int quantity,

    @Email(message = "Invalid email format")
    @NotBlank(message = "Customer email is required")
    String customerEmail
) {}
```

### Error Response Format

```java
// Consistent error response
public record ErrorResponse(
    String message,
    String code,
    List<String> details,
    Instant timestamp
) {
    public ErrorResponse(String message, String code) {
        this(message, code, List.of(), Instant.now());
    }

    public ErrorResponse(String message, String code, List<String> details) {
        this(message, code, details, Instant.now());
    }
}
```

### Pagination

```java
// Service returns Page<T>
public Page<OrderResponse> findAll(Pageable pageable) {
    return orderRepository.findAll(pageable)
        .map(this::toResponse);
}

// Controller: /api/v1/orders?page=0&size=20&sort=createdAt,desc
@GetMapping
public ResponseEntity<Page<OrderResponse>> list(
        @PageableDefault(size = 20, sort = "createdAt", direction = Sort.Direction.DESC)
        Pageable pageable) {
    return ResponseEntity.ok(orderService.findAll(pageable));
}
```

---

## JPA and Hibernate Patterns

### Entity Design

```java
@Entity
@Table(name = "orders")
public class Order {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false)
    private String productId;

    @Column(nullable = false)
    private int quantity;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private OrderStatus status;

    @Column(nullable = false, updatable = false)
    private Instant createdAt;

    private Instant updatedAt;

    // JPA requires a no-arg constructor
    protected Order() {}

    public Order(String productId, int quantity) {
        this.productId = productId;
        this.quantity = quantity;
        this.status = OrderStatus.CREATED;
        this.createdAt = Instant.now();
    }

    // Business methods on the entity
    public void cancel() {
        if (this.status == OrderStatus.SHIPPED) {
            throw new IllegalStateException("Cannot cancel a shipped order");
        }
        this.status = OrderStatus.CANCELLED;
        this.updatedAt = Instant.now();
    }

    @PreUpdate
    void onUpdate() {
        this.updatedAt = Instant.now();
    }

    // Getters — no setters for fields that shouldn't change
    public Long getId() { return id; }
    public String getProductId() { return productId; }
    public int getQuantity() { return quantity; }
    public OrderStatus getStatus() { return status; }
    public Instant getCreatedAt() { return createdAt; }
    public Instant getUpdatedAt() { return updatedAt; }
}
```

### N+1 Query Prevention

```java
// ❌ N+1 problem — fetches orders, then each customer separately
List<Order> orders = orderRepository.findAll();
orders.forEach(o -> o.getCustomer().getName()); // N additional queries!

// ✅ Fix 1: JOIN FETCH in JPQL
@Query("SELECT o FROM Order o JOIN FETCH o.customer WHERE o.status = :status")
List<Order> findByStatusWithCustomer(@Param("status") OrderStatus status);

// ✅ Fix 2: @EntityGraph
@EntityGraph(attributePaths = {"customer", "items"})
List<Order> findByStatus(OrderStatus status);

// ✅ Fix 3: Batch fetching (in application.yml)
// spring.jpa.properties.hibernate.default_batch_fetch_size: 16
```

### DTO Projection (Record-based)

```java
// ✅ Project directly to a record — no entity loading, no N+1
public record OrderSummary(Long id, String productId, String statusName) {}

@Query("""
    SELECT new com.company.app.dto.OrderSummary(o.id, o.productId, o.status)
    FROM Order o
    WHERE o.customer.id = :customerId
    """)
List<OrderSummary> findOrderSummariesByCustomer(@Param("customerId") Long customerId);

// ✅ Interface-based projection (Spring Data generates the impl)
public interface OrderProjection {
    Long getId();
    String getProductId();
    OrderStatus getStatus();
}

List<OrderProjection> findByCustomerId(Long customerId);
```

### Audit Fields

```java
// Spring Data JPA auditing — auto-set created/updated timestamps
@MappedSuperclass
@EntityListeners(AuditingEntityListener.class)
public abstract class Auditable {
    @CreatedDate
    @Column(updatable = false)
    private Instant createdAt;

    @LastModifiedDate
    private Instant updatedAt;

    @CreatedBy
    @Column(updatable = false)
    private String createdBy;

    @LastModifiedBy
    private String updatedBy;
}

// Enable: @EnableJpaAuditing on config class
```

---

## Spring Security

### Minimal Setup (JWT-based API)

```java
@Configuration
@EnableWebSecurity
public class SecurityConfig {

    @Bean
    public SecurityFilterChain filterChain(HttpSecurity http) throws Exception {
        return http
            .csrf(csrf -> csrf.disable()) // Disable for stateless API
            .sessionManagement(session ->
                session.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
            .authorizeHttpRequests(auth -> auth
                .requestMatchers("/api/auth/**").permitAll()
                .requestMatchers("/actuator/health").permitAll()
                .requestMatchers(HttpMethod.GET, "/api/public/**").permitAll()
                .anyRequest().authenticated())
            .oauth2ResourceServer(oauth2 ->
                oauth2.jwt(Customizer.withDefaults()))
            .build();
    }

    @Bean
    public PasswordEncoder passwordEncoder() {
        return new BCryptPasswordEncoder();
    }
}
```

### Method-Level Security

```java
@Service
public class OrderService {

    @PreAuthorize("hasRole('ADMIN') or #customerId == authentication.principal.id")
    public List<Order> getOrdersByCustomer(Long customerId) {
        return orderRepository.findByCustomerId(customerId);
    }

    @PreAuthorize("hasRole('ADMIN')")
    public void deleteOrder(Long orderId) {
        orderRepository.deleteById(orderId);
    }
}
```

---

## Testing with Spring Boot

### Test Slice Cheat Sheet

| Annotation | What it loads | Use for |
|-----------|--------------|---------|
| `@WebMvcTest` | Controllers, filters, converters | HTTP layer testing |
| `@DataJpaTest` | JPA repos, EntityManager, DataSource | Database query testing |
| `@JsonTest` | Jackson ObjectMapper | Serialization/deserialization |
| `@RestClientTest` | RestTemplate/WebClient | External API call testing |
| `@WebFluxTest` | WebFlux controllers | Reactive controller testing |

### Testcontainers for Integration Tests

```java
@SpringBootTest
@Testcontainers
class OrderIntegrationTest {

    @Container
    static PostgreSQLContainer<?> postgres = new PostgreSQLContainer<>("postgres:16-alpine");

    @DynamicPropertySource
    static void configureProperties(DynamicPropertyRegistry registry) {
        registry.add("spring.datasource.url", postgres::getJdbcUrl);
        registry.add("spring.datasource.username", postgres::getUsername);
        registry.add("spring.datasource.password", postgres::getPassword);
    }

    @Autowired WebTestClient webTestClient;

    @Test
    void shouldCreateAndRetrieveOrder() {
        var created = webTestClient.post().uri("/api/v1/orders")
            .contentType(MediaType.APPLICATION_JSON)
            .bodyValue("""
                {"productId": "PROD-1", "quantity": 5, "customerEmail": "test@example.com"}
                """)
            .exchange()
            .expectStatus().isCreated()
            .expectBody(OrderResponse.class)
            .returnResult().getResponseBody();

        webTestClient.get().uri("/api/v1/orders/" + created.id())
            .exchange()
            .expectStatus().isOk()
            .expectBody()
            .jsonPath("$.productId").isEqualTo("PROD-1")
            .jsonPath("$.quantity").isEqualTo(5);
    }
}
```

---

## Observability and Monitoring

### Actuator Endpoints

```yaml
# application.yml
management:
  endpoints:
    web:
      exposure:
        include: health,info,metrics,prometheus
  endpoint:
    health:
      show-details: when-authorized
  metrics:
    tags:
      application: ${spring.application.name}
```

### Custom Metrics

```java
@Service
@RequiredArgsConstructor
public class OrderService {
    private final MeterRegistry meterRegistry;

    public OrderResponse createOrder(CreateOrderRequest request) {
        var timer = Timer.builder("order.creation")
            .description("Time to create an order")
            .tag("product", request.productId())
            .register(meterRegistry);

        return timer.record(() -> {
            // creation logic
            meterRegistry.counter("orders.created",
                "product", request.productId()).increment();
            return doCreate(request);
        });
    }
}
```

### Structured Logging

```java
// Use SLF4J with structured key-value pairs
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

@Service
public class OrderService {
    private static final Logger log = LoggerFactory.getLogger(OrderService.class);

    public OrderResponse createOrder(CreateOrderRequest request) {
        log.info("Creating order for product={} quantity={}",
            request.productId(), request.quantity());

        var order = doCreate(request);

        log.info("Order created orderId={} status={}",
            order.id(), order.status());

        return order;
    }
}
```

---

## Spring Boot 3.x Migration Notes

Key changes from Spring Boot 2.x:

| Change | Details |
|--------|---------|
| Java baseline | Requires Java 17+ |
| Package namespace | `javax.*` → `jakarta.*` (Jakarta EE 10) |
| Security DSL | Lambda-based configuration (no `.and()` chaining) |
| Native compilation | GraalVM native image support via Spring AOT |
| Observability | Micrometer Observation API replaces manual instrumentation |
| HTTP interfaces | Declarative HTTP clients with `@HttpExchange` |
| Problem Details | RFC 9457 error responses via `ProblemDetail` |
| Virtual threads | `spring.threads.virtual.enabled: true` (Spring Boot 3.2+) |

### Jakarta EE Migration

```java
// ❌ Old (Spring Boot 2.x)
import javax.persistence.Entity;
import javax.validation.constraints.NotNull;
import javax.servlet.http.HttpServletRequest;

// ✅ New (Spring Boot 3.x)
import jakarta.persistence.Entity;
import jakarta.validation.constraints.NotNull;
import jakarta.servlet.http.HttpServletRequest;
```

### Declarative HTTP Clients (Spring Boot 3.2+)

```java
// Define interface for external API calls
@HttpExchange("/api/products")
public interface ProductClient {

    @GetExchange("/{id}")
    ProductResponse getProduct(@PathVariable String id);

    @PostExchange
    ProductResponse createProduct(@RequestBody CreateProductRequest request);
}

// Register as a bean
@Bean
ProductClient productClient(RestClient.Builder builder) {
    var restClient = builder.baseUrl("https://api.products.com").build();
    var factory = HttpServiceProxyFactory
        .builderFor(RestClientAdapter.create(restClient)).build();
    return factory.createClient(ProductClient.class);
}
```