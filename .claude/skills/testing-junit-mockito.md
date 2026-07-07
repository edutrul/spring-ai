---
name: testing-junit-mockito
description: Testing patterns for Spring Boot — JUnit 5, Mockito, @WebMvcTest, @SpringBootTest, MockMvc, test data builders, and coverage expectations.
---

# Testing — JUnit 5 + Mockito + Spring Boot

## Unit Test — Service

```java
@ExtendWith(MockitoExtension.class)
class UserServiceTest {

    @Mock
    private UserRepository userRepository;

    @Mock
    private PasswordEncoder passwordEncoder;

    @InjectMocks
    private UserService userService;

    @Test
    void createUser_whenEmailNotTaken_returnsUserResponse() {
        // given
        var request = new CreateUserRequest("user@test.com", "password123", "Alice");
        when(userRepository.existsByEmail("user@test.com")).thenReturn(false);
        when(passwordEncoder.encode("password123")).thenReturn("hashed");
        when(userRepository.save(any(User.class))).thenAnswer(inv -> {
            var u = inv.getArgument(0, User.class);
            u.setId(1L);
            return u;
        });

        // when
        var result = userService.create(request);

        // then
        assertThat(result.email()).isEqualTo("user@test.com");
        assertThat(result.name()).isEqualTo("Alice");
        verify(userRepository).save(any(User.class));
    }

    @Test
    void createUser_whenEmailTaken_throwsConflictException() {
        when(userRepository.existsByEmail("taken@test.com")).thenReturn(true);

        assertThatThrownBy(() -> userService.create(new CreateUserRequest("taken@test.com", "pass", "Bob")))
            .isInstanceOf(ConflictException.class)
            .hasMessageContaining("email");
    }
}
```

## Controller Test — @WebMvcTest

```java
@WebMvcTest(UserController.class)
@Import(SecurityConfig.class)
class UserControllerTest {

    @Autowired
    private MockMvc mockMvc;

    @MockBean
    private UserService userService;

    @Autowired
    private ObjectMapper objectMapper;

    @Test
    @WithMockUser(roles = "USER")
    void getUser_whenExists_returns200() throws Exception {
        var response = new UserResponse(1L, "user@test.com", "Alice", LocalDateTime.now());
        when(userService.findById(1L)).thenReturn(response);

        mockMvc.perform(get("/api/v1/users/1"))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.email").value("user@test.com"))
            .andExpect(jsonPath("$.name").value("Alice"));
    }

    @Test
    void getUser_whenUnauthenticated_returns401() throws Exception {
        mockMvc.perform(get("/api/v1/users/1"))
            .andExpect(status().isUnauthorized());
    }

    @Test
    @WithMockUser
    void createUser_whenInvalidEmail_returns400() throws Exception {
        var request = new CreateUserRequest("not-an-email", "password123", "Alice");

        mockMvc.perform(post("/api/v1/users")
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(request)))
            .andExpect(status().isBadRequest());
    }
}
```

## Integration Test — @SpringBootTest

```java
@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
@AutoConfigureMockMvc
@Transactional
class UserIntegrationTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private UserRepository userRepository;

    @Test
    void createAndRetrieveUser_fullFlow() throws Exception {
        var request = new CreateUserRequest("int@test.com", "password123", "Bob");

        var createResult = mockMvc.perform(post("/api/v1/users")
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(request)))
            .andExpect(status().isCreated())
            .andReturn();

        var response = objectMapper.readValue(
            createResult.getResponse().getContentAsString(), UserResponse.class);

        mockMvc.perform(get("/api/v1/users/" + response.id()))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.email").value("int@test.com"));
    }
}
```

## Test Data Builder Pattern

```java
public class UserTestBuilder {
    private Long id = 1L;
    private String email = "test@test.com";
    private String name = "Test User";

    public static UserTestBuilder aUser() { return new UserTestBuilder(); }

    public UserTestBuilder withEmail(String email) { this.email = email; return this; }
    public UserTestBuilder withName(String name) { this.name = name; return this; }

    public User build() {
        var user = new User();
        user.setId(id);
        user.setEmail(email);
        user.setName(name);
        return user;
    }
}
```

## Coverage Expectations
- Service layer: 90%+ line coverage
- Controller layer: 100% happy path + main error paths
- Security: all authentication/authorization paths tested
- Integration: at least one E2E test per major flow
