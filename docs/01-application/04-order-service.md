# NexCart – Order Service

## Technology
- Java 21
- Spring Boot 3.5.6
- Maven
- Spring Data JPA
- PostgreSQL

## Service
- Port: `8083`
- API: `/api/orders`
- Health: `/actuator/health`

## PostgreSQL
Docker container: `nexcart-postgres`
- Database: `nexcart`
- User: `nexcart`
- Host port: `5432`

## Implementation
`Order` is a JPA entity mapped to the `orders` table.

`OrderRepository` extends:
```java
JpaRepository<Order, Long>
```

`OrderController` provides:
- `GET /api/orders`
- `GET /api/orders/{id}`
- `POST /api/orders`

## Configuration
```yaml
spring:
  datasource:
    url: jdbc:postgresql://localhost:5432/nexcart
    username: nexcart
    password: nexcart123
    driver-class-name: org.postgresql.Driver

  jpa:
    hibernate:
      ddl-auto: update
```

## Build
```powershell
mvn clean package
```

Expected:
```text
BUILD SUCCESS
```

## Run
```powershell
mvn spring-boot:run "-Dspring-boot.run.jvmArguments=-Duser.timezone=Asia/Kolkata"
```

## Create order
```powershell
$order = @{
    userId = 1
    productId = 3
    quantity = 2
} | ConvertTo-Json

Invoke-RestMethod `
  -Uri http://localhost:8083/api/orders `
  -Method POST `
  -ContentType "application/json" `
  -Body $order
```

Verified E2E order:
```text
id        : 3
userId    : 1
productId : 3
quantity  : 2
status    : CREATED
```

## PostgreSQL verification
```powershell
docker exec nexcart-postgres psql `
  -U nexcart `
  -d nexcart `
  -c "SELECT id, user_id, product_id, quantity, status FROM orders ORDER BY id;"
```

Verified rows included:
```text
1 | 1 | 3 | 2 | CREATED
2 | 1 | 3 | 2 | CREATED
3 | 1 | 3 | 2 | CREATED
```

## Persistence test
After stopping and restarting Order Service, the orders remained available through `/api/orders`. This confirms the service is PostgreSQL-backed rather than in-memory.

## Troubleshooting
If PostgreSQL reports:
```text
FATAL: invalid value for parameter "TimeZone": "Asia/Calcutta"
```
run the service with:
```powershell
mvn spring-boot:run "-Dspring-boot.run.jvmArguments=-Duser.timezone=Asia/Kolkata"
```

## Checkpoint
**Order Service + PostgreSQL integration complete.**
