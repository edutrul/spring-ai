---
name: review-pr
description: Review the current PR or branch against main for Spring Boot architecture, security, JPA, tests, and CI/CD readiness.
---

Review the current git diff against `main` (or the current PR if a GitHub PR number is provided).

Run this to get the diff:
```bash
git diff main...HEAD
```

If a PR number is given, fetch it with:
```bash
gh pr diff <number>
```

Then perform a complete review using the following structure:

---

# PR Review

## Summary
Brief 2–3 sentence overview of what this PR does and its overall quality.

## Risk Level
**Low / Medium / High**
Justify the risk level with the most important factors.

---

## Architecture Review
- Does the code follow Controller → Service → Repository layering?
- Are services injected via constructor (no field injection with `@Autowired`)?
- Are DTOs used to decouple the API contract from JPA entities?
- Are there any God classes or methods that should be split?
- Is business logic leaking into controllers or repositories?

## Spring Boot Review
- Are Spring Boot best practices followed (proper use of `@RestController`, `@Service`, `@Repository`)?
- Are configuration properties externalized via `@ConfigurationProperties`?
- Are response codes appropriate (`@ResponseStatus`, `ResponseEntity`)?
- Is exception handling centralized via `@ControllerAdvice` / `@ExceptionHandler`?
- Are there any unnecessary `@Autowired` or circular dependencies?

## JPA / Database Review
- Are JPA entity relationships correct (`@OneToMany`, `@ManyToOne`, `@ManyToMany`, `@OneToOne`)?
- Are lazy/eager loading strategies set appropriately?
- Is `@Transactional` applied at the right level (service, not repository or controller)?
- Are there N+1 query risks? If so, is `@EntityGraph` or `JOIN FETCH` used?
- Are custom queries using `@Query` JPQL or native SQL reviewed for correctness?
- Are Flyway/Liquibase migration files present and correctly named?
- Are indexes defined for frequently queried columns?

## Security Review
- Is JWT validation correct (signature, expiry, claims)?
- Are endpoints properly secured with Spring Security (`@PreAuthorize`, `SecurityFilterChain`)?
- Is sensitive data (passwords, tokens) never logged or returned in responses?
- Are CORS policies correctly configured?
- Is OAuth2 resource server configuration correct?
- Are inputs validated with Bean Validation (`@Valid`, `@NotNull`, etc.)?
- Is SQL injection risk eliminated (no string concatenation in queries)?

## Testing Review
- Are unit tests written with JUnit 5 and Mockito?
- Are service layer tests mocking the repository layer?
- Are controller tests using `@WebMvcTest` with MockMvc?
- Are integration tests using `@SpringBootTest`?
- Is test coverage acceptable for the risk level of this PR?
- Are edge cases and error scenarios tested?
- Are tests named clearly (Given/When/Then or descriptive method names)?

## OpenAPI / Documentation Review
- Are API endpoints documented with `@Operation`, `@ApiResponse` (Springdoc/Swagger)?
- Are request/response models annotated with `@Schema`?
- Is the OpenAPI spec up to date with the changes in this PR?

## CI/CD Review
- Is the GitHub Actions workflow (or equivalent CI) running tests on this branch?
- Are environment-specific configurations handled via profiles (`application-prod.yml`)?
- Are secrets/credentials managed via environment variables, not hardcoded?
- Does the Dockerfile (if present) follow best practices (non-root user, multi-stage build)?

---

## Required Changes
List blocking issues that must be fixed before merging. Be specific: file, line, and what to change.

## Recommended Improvements
List non-blocking improvements that would improve quality, performance, or maintainability.

## Suggested Tests
List specific tests that are missing and should be added, with method signatures or scenarios.

---

## Final Recommendation

**APPROVE** — Code is production-ready. No blocking issues.

**REQUEST CHANGES** — Blocking issues listed above must be resolved before merge.

**NEEDS HUMAN REVIEW** — Changes involve security, data migrations, or architecture decisions requiring senior engineer sign-off.
