---
name: spring-data-jpa
description: Spring Data JPA patterns — entity design, relationships, repositories, custom queries, projections, pagination, and N+1 prevention.
---

# Spring Data JPA

## Entity Design

```java
@Entity
@Table(name = "users")
@EntityListeners(AuditingEntityListener.class)
public class User {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, unique = true)
    private String email;

    @Column(nullable = false)
    private String password;

    @CreatedDate
    @Column(updatable = false)
    private LocalDateTime createdAt;

    @LastModifiedDate
    private LocalDateTime updatedAt;
}
```

## Relationships

```java
// OneToMany — use Set, not List, to avoid Hibernate bugs
@OneToMany(mappedBy = "user", cascade = CascadeType.ALL, fetch = FetchType.LAZY)
private Set<Order> orders = new HashSet<>();

// ManyToOne
@ManyToOne(fetch = FetchType.LAZY)
@JoinColumn(name = "user_id", nullable = false)
private User user;

// ManyToMany — define owning side
@ManyToMany
@JoinTable(
    name = "user_roles",
    joinColumns = @JoinColumn(name = "user_id"),
    inverseJoinColumns = @JoinColumn(name = "role_id")
)
private Set<Role> roles = new HashSet<>();
```

## Repository

```java
@Repository
public interface UserRepository extends JpaRepository<User, Long> {

    Optional<User> findByEmail(String email);

    boolean existsByEmail(String email);

    @Query("SELECT u FROM User u WHERE u.status = :status ORDER BY u.createdAt DESC")
    Page<User> findByStatus(@Param("status") UserStatus status, Pageable pageable);

    // Projection for lightweight queries
    @Query("SELECT u.id as id, u.email as email, u.name as name FROM User u WHERE u.id = :id")
    Optional<UserSummary> findSummaryById(@Param("id") Long id);
}
```

## N+1 Prevention

```java
// Bad: triggers N+1 when accessing user.getOrders()
List<User> users = userRepository.findAll();

// Good: JOIN FETCH
@Query("SELECT u FROM User u LEFT JOIN FETCH u.orders WHERE u.status = 'ACTIVE'")
List<User> findActiveUsersWithOrders();

// Good: EntityGraph
@EntityGraph(attributePaths = {"orders", "orders.items"})
List<User> findAll();
```

## Pagination

```java
// Controller
@GetMapping
public Page<UserResponse> list(
    @RequestParam(defaultValue = "0") int page,
    @RequestParam(defaultValue = "20") int size,
    @RequestParam(defaultValue = "createdAt") String sort
) {
    var pageable = PageRequest.of(page, size, Sort.by(sort).descending());
    return userService.findAll(pageable);
}

// Service
public Page<UserResponse> findAll(Pageable pageable) {
    return userRepository.findAll(pageable).map(this::toResponse);
}
```

## Transactions

```java
@Service
@Transactional(readOnly = true)  // default for reads
public class OrderService {

    @Transactional  // override for writes
    public OrderResponse createOrder(CreateOrderRequest request) {
        // all saves here run in one transaction
    }
}
```

## Rules
- Always use `FetchType.LAZY` by default; override with `@EntityGraph` when needed
- Never call `save()` on an entity already managed in the transaction (it's automatic)
- Use projections (interfaces) for read-only queries that don't need the full entity
- Add `@Index` annotations on columns used in WHERE clauses
- Keep entity lifecycle methods (`@PrePersist`, `@PreUpdate`) simple — no business logic
