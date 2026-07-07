# Spring Boot Rules

These rules are always active for all Spring Boot code in this project.

## Architecture
- Enforce Controller → Service → Repository layering. No exceptions.
- Controllers handle HTTP concerns only: parse input, call service, return response.
- Services contain all business logic. No HTTP types (`HttpServletRequest`, `ResponseEntity`) in services.
- Repositories handle data access only. No business logic in repositories.

## Dependency Injection
- Constructor injection only. Never use `@Autowired` on fields.
- Declare injected fields as `private final`.
- Use `@RequiredArgsConstructor` (Lombok) when convenient.
- No circular dependencies — if two services depend on each other, extract a shared interface or a third service.

## Configuration
- Externalize all configuration. No hardcoded URLs, secrets, timeouts, or feature flags in code.
- Use `@ConfigurationProperties` for groups of related properties.
- Validate configuration at startup with `@Validated`.
- One `application.yml` per environment: `application-dev.yml`, `application-prod.yml`.

## DTOs
- Never expose JPA entities directly in API responses.
- Use Java records for DTOs (immutable, concise).
- Map between entity and DTO in the service layer, not the controller.

## Exception Handling
- All exception handling goes in a single `@ControllerAdvice` class.
- No try-catch in controllers for business exceptions.
- Use specific custom exceptions (`ResourceNotFoundException`, `ConflictException`).
- Never return a 200 OK with an error payload — use the correct HTTP status.

## Transactions
- `@Transactional(readOnly = true)` on read-only service methods.
- `@Transactional` on write operations (default propagation `REQUIRED`).
- Never put `@Transactional` on controllers or repositories.
- Keep transactions short — don't do slow I/O (HTTP calls, file operations) inside a transaction.

## Security
- Never disable CSRF without enabling JWT/stateless session management as a replacement.
- Always use `SecurityFilterChain` bean. Never extend `WebSecurityConfigurerAdapter`.
- Never use `http.authorizeRequests().anyRequest().permitAll()` in production.
- Log authentication failures but never log credentials or tokens.

## Logging
- Use SLF4J only. Never use `System.out.println`.
- Log at appropriate levels: DEBUG for trace, INFO for business events, WARN for recoverable issues, ERROR for failures.
- Never log sensitive data: passwords, tokens, PII.
- Use structured logging parameters: `log.info("User created: {}", userId)` not string concatenation.
