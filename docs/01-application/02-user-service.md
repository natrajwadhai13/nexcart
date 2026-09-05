# NexCart – User Service

## Technology
- Java 21
- Spring Boot 3.5.6
- Maven
- Spring Data JPA
- PostgreSQL

## Service
- Port: `8081`
- API: `/api/users`
- Health: `/actuator/health`

## PostgreSQL
Docker container: `nexcart-postgres`
- Database: `nexcart`
- User: `nexcart`
- Host port: `5432`

## Datasource
```yaml
spring:
  datasource:
    url: jdbc:postgresql://localhost:5432/nexcart
    username: nexcart
    password: nexcart123
    driver-class-name: org.postgresql.Driver
```

## Entity
Table: `users`

Columns:
- `id` – generated primary key
- `name` – required
- `email` – required and unique

## Repository
`UserRepository extends JpaRepository<User, Long>`.

## Build and run
```powershell
mvn clean package
mvn spring-boot:run "-Dspring-boot.run.jvmArguments=-Duser.timezone=Asia/Kolkata"
```

## CRUD testing

### List
```powershell
Invoke-RestMethod http://localhost:8081/api/users
```

### Create
```powershell
Invoke-RestMethod `
  -Uri http://localhost:8081/api/users `
  -Method POST `
  -ContentType "application/json" `
  -Body '{"name":"Natraj","email":"natraj@example.com"}'
```

### Get
```powershell
Invoke-RestMethod http://localhost:8081/api/users/1
```

### Update
```powershell
Invoke-RestMethod `
  -Uri http://localhost:8081/api/users/1 `
  -Method PUT `
  -ContentType "application/json" `
  -Body '{"name":"Natraj Updated","email":"natraj.updated@example.com"}'
```

### Delete
```powershell
Invoke-RestMethod `
  -Uri http://localhost:8081/api/users/1 `
  -Method DELETE
```

## Database verification
```powershell
docker exec nexcart-postgres psql -U nexcart -d nexcart -c "\dt"
docker exec nexcart-postgres psql -U nexcart -d nexcart -c "SELECT * FROM users;"
```

Verified:
```text
 id |       email        |  name
----+--------------------+--------
  1 | natraj@example.com | Natraj
```

## Troubleshooting

### Problem
```text
FATAL: invalid value for parameter "TimeZone": "Asia/Calcutta"
```

### Root Cause
The Java client/JVM sent the legacy timezone name `Asia/Calcutta`, while PostgreSQL was configured with `Asia/Kolkata`.

### Solution
```powershell
docker exec nexcart-postgres psql -U nexcart -d nexcart -c "ALTER DATABASE nexcart SET timezone TO 'Asia/Kolkata';"
```

Run the service with:
```powershell
mvn spring-boot:run "-Dspring-boot.run.jvmArguments=-Duser.timezone=Asia/Kolkata"
```

Verify:
```powershell
docker exec nexcart-postgres psql -U nexcart -d nexcart -c "SHOW timezone;"
```

Expected:
```text
Asia/Kolkata
```

## Checkpoint
User Service + PostgreSQL integration complete.
