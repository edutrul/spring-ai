# Testing Rules

## Test Coverage Requirements
- Service layer: 85% minimum line coverage
- Controller layer: all endpoints tested (happy path + main error paths)
- Security: authentication and authorization paths tested
- Integration: at least one end-to-end test per API endpoint

## Test Types and Their Scope

**Unit tests** (`@ExtendWith(MockitoExtension.class)`)
- Test a single class in isolation
- Mock all dependencies with `@Mock`
- Fast — no Spring context, no database
- Live in `src/test/java/.../service/` or `...repository/`

**Controller tests** (`@WebMvcTest`)
- Test the HTTP layer only (routing, serialization, validation, response codes)
- Mock the service layer with `@MockBean`
- Do NOT test business logic here

**Integration tests** (`@SpringBootTest`)
- Test multiple layers working together
- Use `@Transactional` to roll back changes after each test
- Use `TestContainers` for real database if needed
- Keep integration test count minimal — they are slow

## Test Naming

Use descriptive method names following this pattern:
```
methodUnderTest_whenCondition_thenExpectedOutcome
```

Examples:
- `createUser_whenEmailAlreadyExists_throwsConflictException`
- `getUser_whenIdNotFound_returns404`
- `login_whenCredentialsValid_returnsJwtToken`

## What Must Be Tested
- All happy paths
- All expected exception paths (404, 400, 409, 403)
- All security rules (unauthenticated → 401, wrong role → 403)
- Input validation (missing required fields, invalid format, out-of-range values)
- Edge cases: empty list, single item, maximum page size

## What Not to Test
- Framework behavior (Spring's own annotations work as documented)
- Simple getters/setters
- Auto-generated code (Lombok, Mapstruct)
- Configuration classes unless they have conditional logic

## Test Data
- Use builder patterns (static factory methods) for test data creation
- No `new User(1L, "test@test.com", ...)` constructors with many args in tests
- Prefer realistic test data over `"test"`, `"foo"`, `"bar"`
- Never share mutable test state between tests
