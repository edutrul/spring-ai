# Spring AI

**AI-first engineering workflows for Java and Spring Boot.**

`spring-ai` is a structured `.claude/` configuration that transforms Claude Code into a disciplined Java engineering assistant — not a chat toy. It brings the same methodology as [`drupal-ai`](https://github.com/edutrul/drupal-ai) to the Spring Boot ecosystem.

---

## Why it exists

Most engineers use AI tools randomly. They paste code, ask questions, and get suggestions that may or may not follow the project's architecture. The results are inconsistent, the patterns drift, and the team's standards erode.

`spring-ai` solves this by encoding expertise into the AI session itself:

- **Skills** teach the AI your stack — Spring Boot 3, Spring Security, JPA, Flyway, OpenAPI
- **Agents** specialize the AI for specific tasks — code review, security audit, test review, API review
- **Rules** enforce standards automatically — architecture layering, security constraints, naming conventions
- **Hooks** automate quality gates — tests, Checkstyle, OpenAPI validation
- **Commands** provide repeatable workflows — `/review-pr` gives a structured PR review every time

The result: consistent code quality, faster PR reviews, and an AI that actually knows what it's doing in your Spring Boot project.

---

## Featured Command: `/review-pr`

```
/review-pr
```

Reviews the current branch diff against `main` (or a specific PR if given a number). Produces a structured report covering:

| Section | What it checks |
|---------|---------------|
| Architecture | Controller→Service→Repository layering, DTO usage, dependency injection |
| Spring Boot | Annotations, configuration, exception handling, response codes |
| JPA / Database | Relationships, N+1 risks, `@Transactional`, migrations |
| Security | JWT, OAuth2, CORS, input validation, OWASP risks |
| Testing | JUnit 5, Mockito, coverage gaps, missing edge cases |
| OpenAPI | Documentation completeness, schema annotations |
| CI/CD | GitHub Actions, environment config, Dockerfile |

**Output format:**

```markdown
# PR Review
## Summary
## Risk Level — Low / Medium / High
## Architecture Review
## Spring Boot Review
## JPA / Database Review
## Security Review
## Testing Review
## OpenAPI / Documentation Review
## CI/CD Review
## Required Changes
## Recommended Improvements
## Suggested Tests
## Final Recommendation
APPROVE / REQUEST CHANGES / NEEDS HUMAN REVIEW
```

---

## Skills

Each skill is a focused, versionable knowledge file loaded into the AI session when relevant.

| Skill | Description |
|-------|-------------|
| `spring-boot.md` | Project structure, bean lifecycle, REST controllers, DTOs, exception handling |
| `spring-security-jwt.md` | SecurityFilterChain, JWT filter, method security, CORS |
| `spring-data-jpa.md` | Entity design, relationships, N+1 prevention, pagination, transactions |
| `testing-junit-mockito.md` | Unit tests, `@WebMvcTest`, `@SpringBootTest`, MockMvc, test builders |
| `postgres-flyway.md` | Migration naming, SQL patterns, index strategy, rollback safety |
| `openapi-swagger.md` | Springdoc setup, `@Operation`, `@Schema`, security scheme |

---

## Agents

| Agent | Role |
|-------|------|
| `java-reviewer` | General Java/Spring code review — correctness, patterns, performance |
| `security-reviewer` | Security-focused review — JWT, OWASP Top 10, Spring Security config |
| `test-reviewer` | Test quality — coverage gaps, design, JUnit 5/Mockito correctness |
| `api-reviewer` | REST API design — naming, HTTP methods, response codes, OpenAPI completeness |

---

## Rules

Rules are always-on constraints applied to every AI output automatically.

| Rule file | What it enforces |
|-----------|-----------------|
| `spring-boot.md` | Layering, constructor injection, no entity exposure in API, transaction placement |
| `clean-code.md` | Naming, method length, single responsibility, no magic strings |
| `solid.md` | SOLID principles with Java/Spring examples |
| `testing.md` | Coverage requirements, test type scope, naming conventions |
| `security.md` | Auth, authorization, input validation, data handling, dependency scanning |

---

## Hooks

Shell scripts that run automatically on Claude Code events.

| Hook | Trigger | What it does |
|------|---------|--------------|
| `run-tests.sh` | PostToolUse (after code changes) | Runs `mvn test` or Gradle test suite |
| `checkstyle.sh` | PostToolUse (after Java files change) | Runs Checkstyle against configured rules |
| `openapi-validate.sh` | PostToolUse (after API changes) | Validates generated OpenAPI spec with Redocly |

Configure hooks in `.claude/settings.json`:

```json
{
  "hooks": {
    "PostToolUse": [
      {
        "matcher": "Edit|Write",
        "hooks": [
          { "type": "command", "command": ".claude/hooks/run-tests.sh" }
        ]
      }
    ]
  }
}
```

---

## Example Workflow

```bash
# Start a new feature
git checkout -b feature/add-order-endpoint

# Implement the feature with Spring Boot patterns loaded
# Claude uses the spring-boot, spring-data-jpa, openapi-swagger skills automatically

# Run a structured PR review before opening the PR
/review-pr

# Output:
# PR Review
# Risk Level: Medium
# Required Changes:
# - [BLOCKER] OrderService.java: @Transactional missing on createOrder()
# - [BLOCKER] OrderController.java: Entity exposed directly in response — use OrderResponse DTO
# Final Recommendation: REQUEST CHANGES

# Fix issues, re-run
/review-pr
# Final Recommendation: APPROVE
```

---

## Folder Structure

```
spring-ai/
├── .gitignore
├── README.md
└── .claude/
    ├── commands/
    │   └── review-pr.md          # /review-pr slash command
    ├── skills/
    │   ├── spring-boot.md
    │   ├── spring-security-jwt.md
    │   ├── spring-data-jpa.md
    │   ├── testing-junit-mockito.md
    │   ├── postgres-flyway.md
    │   └── openapi-swagger.md
    ├── agents/
    │   ├── java-reviewer.md
    │   ├── security-reviewer.md
    │   ├── test-reviewer.md
    │   └── api-reviewer.md
    ├── rules/
    │   ├── spring-boot.md
    │   ├── clean-code.md
    │   ├── solid.md
    │   ├── testing.md
    │   └── security.md
    └── hooks/
        ├── run-tests.sh
        ├── checkstyle.sh
        └── openapi-validate.sh
```

---

## How It Mirrors Drupal AI

This project follows the exact same methodology as [`drupal-ai`](https://github.com/edutrul/drupal-ai):

| Layer | Drupal AI | Spring AI |
|-------|-----------|-----------|
| Skills | Drupal hooks, services, entity API, caching | Spring Boot, JPA, Security, OpenAPI |
| Agents | drupal-reviewer, drupal-backend-dev | java-reviewer, security-reviewer |
| Rules | phpcs, drupal.md, frontend.md | spring-boot.md, clean-code.md, solid.md |
| Hooks | session-start.sh, session-resume.sh | run-tests.sh, checkstyle.sh |
| Command | /review-pr (Drupal-specific) | /review-pr (Spring Boot-specific) |

Same architecture, different domain. AI-first development is infrastructure, not a shortcut.

---

## Author

**Eduardo Telaya**  
Senior Software Engineer — Java, Spring Boot, Drupal, AI-assisted engineering  
[eduardotelaya.com](https://eduardotelaya.com) · [heydru.com](https://heydru.com) · [github.com/edutrul](https://github.com/edutrul)
