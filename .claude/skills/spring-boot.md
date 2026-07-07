---
name: spring-boot
description: Spring Boot 3.x core patterns — project structure, auto-configuration, beans, configuration properties, exception handling, and REST API design.
---

# Spring Boot 3.x Core Patterns

## Project Structure

```
src/
  main/
    java/com/example/app/
      controller/     # @RestController — HTTP layer only
      service/        # @Service — business logic
      repository/     # @Repository — data access
      dto/            # Request/response DTOs
      entity/         # JPA entities
      config/         # @Configuration classes
      exception/      # Custom exceptions + @ControllerAdvice
      security/       # Security config
    resources/
      application.yml
      application-dev.yml
      application-prod.yml
      db/migration/   # Flyway SQL files
  test/
    java/com/example/app/
      controller/     # @WebMvcTest
      service/        # Unit tests
      integration/    # @SpringBootTest
```

## Bean Declaration

Prefer constructor injection. Never use field injection.

```java
@Service
public class UserService {
    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;

    public UserService(UserRepository userRepository, PasswordEncoder passwordEncoder) {
        this.userRepository = userRepository;
        this.passwordEncoder = passwordEncoder;
    }
}
```

## Configuration Properties

```java
@ConfigurationProperties(prefix = "app")
@Validated
public record AppProperties(
    @NotBlank String jwtSecret,
    @Min(1) long jwtExpirationMs,
    @NotBlank String allowedOrigins
) {}
```

```yaml
app:
  jwt-secret: ${JWT_SECRET}
  jwt-expiration-ms: 86400000
  allowed-origins: https://example.com
```

## REST Controller

```java
@RestController
@RequestMapping("/api/v1/users")
@RequiredArgsConstructor
public class UserController {

    private final UserService userService;

    @GetMapping("/{id}")
    public ResponseEntity<UserResponse> getUser(@PathVariable Long id) {
        return ResponseEntity.ok(userService.findById(id));
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public UserResponse createUser(@Valid @RequestBody CreateUserRequest request) {
        return userService.create(request);
    }
}
```

## Exception Handling

```java
@ControllerAdvice
public class GlobalExceptionHandler {

    @ExceptionHandler(ResourceNotFoundException.class)
    @ResponseStatus(HttpStatus.NOT_FOUND)
    public ErrorResponse handleNotFound(ResourceNotFoundException ex) {
        return new ErrorResponse(ex.getMessage(), LocalDateTime.now());
    }

    @ExceptionHandler(MethodArgumentNotValidException.class)
    @ResponseStatus(HttpStatus.BAD_REQUEST)
    public ErrorResponse handleValidation(MethodArgumentNotValidException ex) {
        var errors = ex.getBindingResult().getFieldErrors().stream()
            .map(e -> e.getField() + ": " + e.getDefaultMessage())
            .toList();
        return new ErrorResponse(String.join(", ", errors), LocalDateTime.now());
    }
}
```

## DTO Pattern

Never expose JPA entities in API responses. Always use DTOs.

```java
// Request DTO
public record CreateUserRequest(
    @NotBlank @Email String email,
    @NotBlank @Size(min = 8) String password,
    @NotBlank String name
) {}

// Response DTO
public record UserResponse(
    Long id,
    String email,
    String name,
    LocalDateTime createdAt
) {}
```

Map in the service layer:
```java
public UserResponse create(CreateUserRequest request) {
    var user = new User();
    user.setEmail(request.email());
    user.setPassword(passwordEncoder.encode(request.password()));
    user.setName(request.name());
    var saved = userRepository.save(user);
    return new UserResponse(saved.getId(), saved.getEmail(), saved.getName(), saved.getCreatedAt());
}
```
