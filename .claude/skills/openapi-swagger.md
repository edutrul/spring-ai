---
name: openapi-swagger
description: OpenAPI 3.0 documentation with Springdoc — @Operation, @ApiResponse, @Schema, global config, and security scheme setup.
---

# OpenAPI / Swagger with Springdoc

## Dependency (Maven)

```xml
<dependency>
    <groupId>org.springdoc</groupId>
    <artifactId>springdoc-openapi-starter-webmvc-ui</artifactId>
    <version>2.3.0</version>
</dependency>
```

## Global Configuration

```java
@Configuration
public class OpenApiConfig {

    @Bean
    public OpenAPI openAPI() {
        return new OpenAPI()
            .info(new Info()
                .title("Spring AI Demo API")
                .description("AI-first Spring Boot API")
                .version("1.0.0")
                .contact(new Contact()
                    .name("Eduardo Telaya")
                    .url("https://eduardotelaya.com")))
            .addSecurityItem(new SecurityRequirement().addList("bearerAuth"))
            .components(new Components()
                .addSecuritySchemes("bearerAuth", new SecurityScheme()
                    .name("bearerAuth")
                    .type(SecurityScheme.Type.HTTP)
                    .scheme("bearer")
                    .bearerFormat("JWT")));
    }
}
```

## Controller Annotations

```java
@Tag(name = "Users", description = "User management endpoints")
@RestController
@RequestMapping("/api/v1/users")
public class UserController {

    @Operation(
        summary = "Get user by ID",
        description = "Returns a single user. Requires authentication."
    )
    @ApiResponses({
        @ApiResponse(responseCode = "200", description = "User found",
            content = @Content(schema = @Schema(implementation = UserResponse.class))),
        @ApiResponse(responseCode = "401", description = "Unauthorized"),
        @ApiResponse(responseCode = "404", description = "User not found")
    })
    @GetMapping("/{id}")
    public ResponseEntity<UserResponse> getUser(@PathVariable Long id) { ... }

    @Operation(summary = "Create user", description = "Creates a new user account.")
    @ApiResponses({
        @ApiResponse(responseCode = "201", description = "User created"),
        @ApiResponse(responseCode = "400", description = "Validation error"),
        @ApiResponse(responseCode = "409", description = "Email already exists")
    })
    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public UserResponse createUser(@Valid @RequestBody CreateUserRequest request) { ... }
}
```

## DTO Schema Annotations

```java
@Schema(description = "Request to create a new user account")
public record CreateUserRequest(
    @Schema(description = "User email address", example = "user@example.com")
    @NotBlank @Email
    String email,

    @Schema(description = "Password (min 8 characters)", minLength = 8)
    @NotBlank @Size(min = 8)
    String password,

    @Schema(description = "Display name", example = "Alice Smith")
    @NotBlank
    String name
) {}
```

## application.yml — Springdoc Config

```yaml
springdoc:
  api-docs:
    path: /api-docs
  swagger-ui:
    path: /swagger-ui
    operations-sorter: method
    tags-sorter: alpha
  show-actuator: false
```

## Disable in Production

```yaml
# application-prod.yml
springdoc:
  swagger-ui:
    enabled: false
  api-docs:
    enabled: false
```
