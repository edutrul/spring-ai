# Security Rules

These rules are always enforced. No exceptions without a documented risk acceptance.

## Authentication
- All non-public endpoints require a valid JWT
- JWT secrets must be at least 256 bits, loaded from environment variables
- Access tokens expire in ≤ 1 hour
- Refresh tokens expire in ≤ 7 days and are single-use (rotated on each use)
- Failed login attempts must be rate-limited (≥ 5 failures = lockout or delay)

## Authorization
- Default deny: everything is blocked unless explicitly permitted
- Use `@PreAuthorize` for method-level access control
- Never trust data from the client to determine ownership — resolve from the database
- Admin-only endpoints live under `/api/v1/admin/**` and require `ROLE_ADMIN`

## Input Validation
- Validate all request bodies with `@Valid` and Bean Validation
- Validate path variables and query params with explicit constraints
- Maximum file upload size enforced at application level (`spring.servlet.multipart.max-file-size`)
- Never pass user input directly into shell commands, SQL queries, or file paths

## Data Handling
- Hash passwords with BCrypt, strength ≥ 12
- Never store plaintext passwords, tokens, or secrets anywhere
- Exclude sensitive fields from JSON serialization (`@JsonIgnore` on `password`)
- Encrypt PII at rest if required by compliance
- Audit log all writes to sensitive data (who, what, when)

## Transport
- HTTPS only in production; no HTTP fallback
- CORS allowlist must be explicit — never use `*` on authenticated endpoints
- Add security headers: `X-Content-Type-Options: nosniff`, `X-Frame-Options: DENY`, `Strict-Transport-Security`

## Error Handling
- Never expose stack traces or internal error details in API responses
- Return generic error messages to clients; log specific details server-side only
- 401 for unauthenticated, 403 for unauthorized — don't reveal which one it is when resource privacy matters

## Dependency Security
- Run `mvn dependency-check:check` before every release
- Address all CRITICAL and HIGH CVEs before deploying to production
- Keep Spring Boot and Spring Security on latest patch version

## Code Review
- Any change to `SecurityConfig`, `JwtAuthenticationFilter`, or `@PreAuthorize` rules requires a dedicated security review (use the `security-reviewer` agent)
