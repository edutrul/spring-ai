---
name: postgres-flyway
description: PostgreSQL + Flyway migration patterns — versioned SQL files, naming conventions, index strategies, rollback safety, and Docker Compose setup.
---

# PostgreSQL + Flyway

## Migration File Naming

```
src/main/resources/db/migration/
  V1__create_users_table.sql
  V2__add_roles_table.sql
  V3__add_user_roles_junction.sql
  V4__add_orders_table.sql
  V5__add_email_index_to_users.sql
```

Format: `V{version}__{description}.sql`
- Version must be monotonically increasing
- Double underscore separator is required
- Description uses underscores, not spaces

## Migration Examples

```sql
-- V1__create_users_table.sql
CREATE TABLE users (
    id          BIGSERIAL PRIMARY KEY,
    email       VARCHAR(255) NOT NULL UNIQUE,
    password    VARCHAR(255) NOT NULL,
    name        VARCHAR(100) NOT NULL,
    status      VARCHAR(20)  NOT NULL DEFAULT 'ACTIVE',
    created_at  TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    updated_at  TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_users_email ON users (email);
CREATE INDEX idx_users_status ON users (status) WHERE status = 'ACTIVE';

-- V2__create_roles_table.sql
CREATE TABLE roles (
    id   BIGSERIAL PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE user_roles (
    user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    role_id BIGINT NOT NULL REFERENCES roles(id) ON DELETE CASCADE,
    PRIMARY KEY (user_id, role_id)
);

INSERT INTO roles (name) VALUES ('ROLE_USER'), ('ROLE_ADMIN');
```

## application.yml — Flyway Config

```yaml
spring:
  datasource:
    url: jdbc:postgresql://${DB_HOST:localhost}:5432/${DB_NAME:appdb}
    username: ${DB_USER:postgres}
    password: ${DB_PASSWORD}
  jpa:
    hibernate:
      ddl-auto: validate
    properties:
      hibernate:
        dialect: org.hibernate.dialect.PostgreSQLDialect
        format_sql: true
  flyway:
    enabled: true
    baseline-on-migrate: false
    locations: classpath:db/migration
```

**Always set `ddl-auto: validate` in production.** Never use `create` or `create-drop` outside local dev.

## Docker Compose for Local Dev

```yaml
services:
  postgres:
    image: postgres:16-alpine
    environment:
      POSTGRES_DB: appdb
      POSTGRES_USER: postgres
      POSTGRES_PASSWORD: postgres
    ports:
      - "5432:5432"
    volumes:
      - pgdata:/var/lib/postgresql/data
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U postgres"]
      interval: 5s
      timeout: 5s
      retries: 5

volumes:
  pgdata:
```

## Rollback Safety Rules
- Migrations are forward-only — write undo scripts separately if needed
- Never modify an already-applied migration file (will cause checksum failure)
- Add columns as nullable first, then populate, then add NOT NULL constraint in a later migration
- For large tables, add indexes `CONCURRENTLY` in a separate migration
- Test migrations on a production-size data dump before deploying

## Index Strategy
```sql
-- Equality lookups
CREATE INDEX idx_orders_user_id ON orders (user_id);

-- Range queries
CREATE INDEX idx_orders_created_at ON orders (created_at DESC);

-- Composite for common filter patterns
CREATE INDEX idx_orders_user_status ON orders (user_id, status);

-- Partial indexes for selective queries
CREATE INDEX idx_orders_pending ON orders (created_at) WHERE status = 'PENDING';
```
