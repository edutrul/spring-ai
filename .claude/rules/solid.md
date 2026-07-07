# SOLID Principles — Spring Boot

## S — Single Responsibility

Each class has one reason to change.

```java
// Wrong: service handles business logic AND email formatting
public class UserService {
    public void createUser(CreateUserRequest request) {
        var user = save(request);
        String html = "<html>Welcome " + user.getName() + "</html>"; // formatting here = wrong
        emailService.send(user.getEmail(), html);
    }
}

// Right: delegate formatting to a dedicated class
public class UserService {
    public void createUser(CreateUserRequest request) {
        var user = save(request);
        emailService.sendWelcome(user); // WelcomeEmailBuilder handles formatting
    }
}
```

## O — Open/Closed

Open for extension, closed for modification. Use interfaces and strategy pattern.

```java
// Wrong: add new payment type = modify existing class
public class PaymentService {
    public void process(Payment payment) {
        if (payment.getType() == STRIPE) { ... }
        else if (payment.getType() == PAYPAL) { ... } // adding new type here = bad
    }
}

// Right: each provider implements the interface
public interface PaymentGateway {
    void process(Payment payment);
    boolean supports(PaymentType type);
}

@Component
public class StripeGateway implements PaymentGateway { ... }

@Component
public class PayPalGateway implements PaymentGateway { ... }
```

## L — Liskov Substitution

Subtypes must be substitutable for their base type without breaking behavior.

- Don't override methods to throw `UnsupportedOperationException`
- Don't return `null` from a method that the base type guarantees returns a value
- Implement interfaces fully — if you can't, the interface is too broad

## I — Interface Segregation

Clients should not be forced to depend on methods they don't use.

```java
// Wrong: one fat interface
public interface UserRepository {
    User findById(Long id);
    List<User> findAll();
    void save(User user);
    void exportToCSV(); // not all implementors need this
}

// Right: split by concern
public interface UserReader { User findById(Long id); }
public interface UserWriter { void save(User user); }
public interface UserExporter { void exportToCSV(); }
```

## D — Dependency Inversion

Depend on abstractions, not concretions.

```java
// Wrong: service depends on concrete class
public class UserService {
    private final JpaUserRepository repository; // concrete JPA class
}

// Right: depends on the interface
public class UserService {
    private final UserRepository repository; // Spring Data interface
}
```

Always inject interfaces. Spring auto-selects the implementation.
