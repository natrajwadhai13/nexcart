Perfect. Structure clear hai. **Order Service abhi simple hai** — sirf `OrderController.java` hai, koi Entity/Repository nahi. Ab isi ko PostgreSQL + JPA me convert karenge.

Ab next **exactly ye 3 commands** run karo:

### 1. `pom.xml` check

```powershell
Get-Content .\pom.xml
```

### 2. `OrderController.java` check

```powershell
Get-Content .\src\main\java\com\nexcart\orderservice\controller\OrderController.java
```

### 3. PostgreSQL check

```powershell
docker exec nexcart-postgres pg_isready -U nexcart -d nexcart
```

Expected:

```text
accepting connections
```

### Uske baad

In teenon commands ka **complete output yahin paste karo**.

Phir main tumhare existing code ke according exact changes dunga:

```text
OrderController
      ↓
OrderRepository
      ↓
Order Entity
      ↓
PostgreSQL
      ↓
orders table
```

Aur existing APIs ko preserve rakhenge:

```text
GET    /api/orders
GET    /api/orders/{id}
POST   /api/orders
```

Saath me ye bhi verify karenge:

```text
BUILD SUCCESS
       ↓
Application startup
       ↓
PostgreSQL connection
       ↓
POST order
       ↓
DB record
       ↓
GET order
       ↓
Restart service
       ↓
Data still exists
```

**Restart persistence test important hai**, kyunki isi se confirm hoga ki Order Service genuinely PostgreSQL par migrate ho gaya hai, in-memory nahi.

================================

Perfect. **PostgreSQL ready hai**, aur current `OrderController` clearly in-memory hai. Ab database integration karte hain.

## Step 1 — `pom.xml` update karo

`spring-boot-starter-data-jpa` aur PostgreSQL driver add karna hai.

Current `<dependencies>` ko **exactly** isse replace karo:

```xml
<dependencies>

    <dependency>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-web</artifactId>
    </dependency>

    <dependency>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-actuator</artifactId>
    </dependency>

    <dependency>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-validation</artifactId>
    </dependency>

    <!-- PostgreSQL + JPA -->
    <dependency>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-data-jpa</artifactId>
    </dependency>

    <dependency>
        <groupId>org.postgresql</groupId>
        <artifactId>postgresql</artifactId>
        <scope>runtime</scope>
    </dependency>

    <dependency>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-test</artifactId>
        <scope>test</scope>
    </dependency>

</dependencies>
```

---

# Step 2 — `application.yml`

File:

```text
application/order-service/src/main/resources/application.yml
```

Usko replace karo:

```yaml
spring:
  application:
    name: order-service

  datasource:
    url: jdbc:postgresql://localhost:5432/nexcart
    username: nexcart
    password: nexcart123
    driver-class-name: org.postgresql.Driver

  jpa:
    hibernate:
      ddl-auto: update
    show-sql: true
    properties:
      hibernate:
        format_sql: true

server:
  port: 8083

management:
  endpoints:
    web:
      exposure:
        include: health,info,metrics
```

---

# Step 3 — `Order.java` create karo

Folder:

```text
src/main/java/com/nexcart/orderservice/entity
```

PowerShell:

```powershell
New-Item -ItemType Directory -Force .\src\main\java\com\nexcart\orderservice\entity
```

Ab file create/open karo:

```powershell
notepad .\src\main\java\com\nexcart\orderservice\entity\Order.java
```

Is code ko paste karo:

```java
package com.nexcart.orderservice.entity;

import jakarta.persistence.*;

@Entity
@Table(name = "orders")
public class Order {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false)
    private Long userId;

    @Column(nullable = false)
    private Long productId;

    @Column(nullable = false)
    private int quantity;

    @Column(nullable = false)
    private String status;

    public Order() {
    }

    public Order(Long userId, Long productId, int quantity, String status) {
        this.userId = userId;
        this.productId = productId;
        this.quantity = quantity;
        this.status = status;
    }

    public Long getId() {
        return id;
    }

    public Long getUserId() {
        return userId;
    }

    public Long getProductId() {
        return productId;
    }

    public int getQuantity() {
        return quantity;
    }

    public String getStatus() {
        return status;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public void setUserId(Long userId) {
        this.userId = userId;
    }

    public void setProductId(Long productId) {
        this.productId = productId;
    }

    public void setQuantity(int quantity) {
        this.quantity = quantity;
    }

    public void setStatus(String status) {
        this.status = status;
    }
}
```

---

# Step 4 — Repository create karo

Folder:

```powershell
New-Item -ItemType Directory -Force .\src\main\java\com\nexcart\orderservice\repository
```

File:

```powershell
notepad .\src\main\java\com\nexcart\orderservice\repository\OrderRepository.java
```

Paste:

```java
package com.nexcart.orderservice.repository;

import com.nexcart.orderservice.entity.Order;
import org.springframework.data.jpa.repository.JpaRepository;

public interface OrderRepository extends JpaRepository<Order, Long> {
}
```

---

# Step 5 — Controller replace karo

Current controller mein:

```java
private final List<Order> orders = new ArrayList<>();
```

wala in-memory logic remove karna hai.

File:

```powershell
notepad .\src\main\java\com\nexcart\orderservice\controller\OrderController.java
```

Complete code:

```java
package com.nexcart.orderservice.controller;

import com.nexcart.orderservice.entity.Order;
import com.nexcart.orderservice.repository.OrderRepository;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/orders")
public class OrderController {

    private final OrderRepository orderRepository;

    public OrderController(OrderRepository orderRepository) {
        this.orderRepository = orderRepository;
    }

    @GetMapping
    public List<Order> getOrders() {
        return orderRepository.findAll();
    }

    @GetMapping("/{id}")
    public ResponseEntity<Order> getOrder(@PathVariable Long id) {

        return orderRepository.findById(id)
                .map(ResponseEntity::ok)
                .orElseGet(() -> ResponseEntity.notFound().build());
    }

    @PostMapping
    public Order createOrder(@RequestBody Order order) {

        order.setId(null);
        order.setStatus("CREATED");

        return orderRepository.save(order);
    }
}
```

### Important

Pehle:

```java
new Order(orders.size() + 1L, ...)
```

se ID generate hoti thi.

Ab:

```java
@GeneratedValue(strategy = GenerationType.IDENTITY)
```

PostgreSQL ID generate karega.

Ye production-style approach hai.

---

# Step 6 — Verify files

Run:

```powershell
Get-ChildItem -Recurse -Filter *.java | Select-Object FullName
```

Ab approximately ye hona chahiye:

```text
OrderServiceApplication.java
controller\OrderController.java
entity\Order.java
repository\OrderRepository.java
```

---

# Step 7 — Build

```powershell
mvn clean package
```

Expected:

```text
BUILD SUCCESS
```

Agar error aaye to **build output pura paste karna**, especially `[ERROR]` wali lines.

---

# Step 8 — Start Order Service

Build successful hone ke baad:

```powershell
mvn spring-boot:run "-Dspring-boot.run.jvmArguments=-Duser.timezone=Asia/Kolkata"
```

Yahan timezone argument intentionally de raha hoon, kyunki **User Service mein PostgreSQL connection ke time `Asia/Calcutta` issue aaya tha**. Isse same problem avoid hogi.

Successful startup mein roughly:

```text
HikariPool ... Start completed
Hibernate ...
Tomcat started on port 8083
Started OrderServiceApplication
```

dikhega.

---

# Step 9 — Health check

**New PowerShell window** kholo:

```powershell
Invoke-RestMethod http://localhost:8083/actuator/health
```

Expected:

```text
status
------
UP
```

---

# Step 10 — Check orders

```powershell
Invoke-RestMethod http://localhost:8083/api/orders
```

Expected initially:

```text
[]
```

---

# Step 11 — Create Order

```powershell
$order = @{
    userId = 1
    productId = 3
    quantity = 2
} | ConvertTo-Json

Invoke-RestMethod `
    -Uri http://localhost:8083/api/orders `
    -Method Post `
    -ContentType "application/json" `
    -Body $order
```

Expected:

```text
id          : 1
userId      : 1
productId   : 3
quantity    : 2
status      : CREATED
```

---

# Step 12 — GET order

```powershell
Invoke-RestMethod http://localhost:8083/api/orders
```

Expected:

```text
id userId productId quantity status
-- ------ --------- -------- ------
1  1      3         2        CREATED
```

Then:

```powershell
Invoke-RestMethod http://localhost:8083/api/orders/1
```

---

# Step 13 — PostgreSQL directly verify karo

Ye **important** hai. Sirf API response se DB integration confirm nahi karenge.

Run:

```powershell
docker exec nexcart-postgres psql -U nexcart -d nexcart -c "SELECT * FROM orders;"
```

Expected something like:

```text
 id | userid | productid | quantity | status
----+--------+-----------+----------+---------
  1 |      1 |         3 |        2 | CREATED
```

Column naming Hibernate ki naming strategy ke according `userid`/`productid` ya similar aa sakti hai; main point hai **record PostgreSQL ke `orders` table mein hona chahiye**.

---

# Step 14 — Restart Persistence Test

Ab sabse important test.

Order Service terminal mein:

```text
Ctrl + C
```

Phir:

```powershell
mvn spring-boot:run "-Dspring-boot.run.jvmArguments=-Duser.timezone=Asia/Kolkata"
```

New terminal:

```powershell
Invoke-RestMethod http://localhost:8083/api/orders
```

Agar order ab bhi dikhta hai:

```text
1  1  3  2  CREATED
```

to migration **successfully complete**.

Because:

```text
Before restart
    ↓
Order exists
    ↓
Application stopped
    ↓
Application started again
    ↓
Order still exists
    ↓
PostgreSQL persistence confirmed
```

---

## Order Service ka final architecture

```text
                    Order Service
                         |
                         v
                OrderController
                         |
                         v
                  OrderRepository
                         |
                         v
                     JPA/Hibernate
                         |
                         v
                     PostgreSQL
                         |
                         v
                    orders table
```

Aur ab User Service aur Order Service dono PostgreSQL use karenge:

```text
User Service  ──────> PostgreSQL ──> users

Order Service ──────> PostgreSQL ──> orders
```

**Ab Step 1–14 sequence follow karo.** Agar kahin error aata hai, us point ka output paste karo; main wahi se fix karwaunga.
