# Clean Code Rules

These rules apply to all Java code in this project at all times.

## Naming
- Classes: PascalCase nouns (`UserService`, `OrderRepository`)
- Methods: camelCase verbs (`findById`, `createOrder`, `isEmailValid`)
- Variables: camelCase, meaningful names — no `temp`, `data`, `obj`, `x`
- Constants: UPPER_SNAKE_CASE in an enum or `static final` field
- No abbreviations unless universally understood (`id`, `url`, `dto`)

## Methods
- Maximum 20 lines per method. Extract private methods if longer.
- Maximum 3 parameters. Use a request object/record if more are needed.
- One level of abstraction per method — don't mix high-level orchestration with low-level string manipulation
- No boolean parameters that change method behavior — use two methods or an enum

## Classes
- Single Responsibility Principle — one class, one reason to change
- No `Utils` or `Helper` classes. Put behavior with the data it operates on.
- Prefer `final` classes when not designed for inheritance
- No public fields — always use private fields with accessors

## Comments
- Write zero comments if the code is self-explanatory
- Add a comment only for non-obvious decisions (workarounds, constraints, performance trade-offs)
- Never leave `// TODO`, `// FIXME`, or commented-out code in production code
- Javadoc on public service methods: what it does, what it throws, not how it works

## Error Handling
- Use specific custom exceptions (`UserNotFoundException`, `DuplicateEmailException`)
- Never catch `Exception` or `Throwable` except at the top-level handler
- Never swallow exceptions silently (`catch (Exception e) {}` is forbidden)
- Always include the cause when wrapping exceptions

## Immutability
- Use Java records for DTOs (they are immutable by default)
- Prefer `final` fields in entities
- Return unmodifiable collections from service methods
