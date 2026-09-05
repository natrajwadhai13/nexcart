# NexCart – Phase 1.8 Application Testing / End-to-End Testing

## Test environment
Local Windows development environment with Docker database containers.

## Service ports
| Service | Port | Health |
|---|---:|---|
| User Service | 8081 | `/actuator/health` |
| Product Service | 8082 | `/health` |
| Order Service | 8083 | `/actuator/health` |
| Payment Service | 8084 | `/health` |
| Notification Service | 8085 | `/health` |
| Frontend | 5173 | browser UI |

## Database health
```powershell
docker exec nexcart-postgres pg_isready -U nexcart -d nexcart
docker exec nexcart-mysql mysqladmin ping -u nexcart -pnexcart123
docker exec nexcart-mongodb mongosh -u nexcart -p nexcart123 --authenticationDatabase admin --eval "db.adminCommand({ ping: 1 })"
docker exec nexcart-redis redis-cli ping
```

Verified:
- PostgreSQL: accepting connections
- MySQL: mysqld is alive
- MongoDB: `{ ok: 1 }`
- Redis: `PONG`

## Backend health
```powershell
Invoke-RestMethod http://localhost:8081/actuator/health
Invoke-RestMethod http://localhost:8082/health
Invoke-RestMethod http://localhost:8083/actuator/health
Invoke-RestMethod http://localhost:8084/health
Invoke-RestMethod http://localhost:8085/health
```

All five services were verified UP.

## E2E scenario
Test user:
```text
User ID: 1
Name: Natraj
Email: natraj@example.com
```

Test product:
```text
Product ID: 3
Name: Mouse
Price: 1200
Stock: 50
```

### 1. Create Order
```powershell
$order = @{
    userId = 1
    productId = 3
    quantity = 2
} | ConvertTo-Json

$newOrder = Invoke-RestMethod `
    -Uri http://localhost:8083/api/orders `
    -Method POST `
    -ContentType "application/json" `
    -Body $order
```

Verified:
```text
Order ID: 3
Status: CREATED
```

### 2. Verify Order in PostgreSQL
```powershell
docker exec nexcart-postgres psql -U nexcart -d nexcart -c "SELECT id, user_id, product_id, quantity, status FROM orders ORDER BY id;"
```

Order #3 was present.

### 3. Create Payment
```powershell
$payment = @{
    order_id = $newOrder.id
    amount = 130000
    currency = "INR"
} | ConvertTo-Json

$newPayment = Invoke-RestMethod `
    -Uri http://localhost:8084/api/payments `
    -Method POST `
    -ContentType "application/json" `
    -Body $payment
```

Verified MongoDB record:
```text
transaction_id: 7043c380-599d-4703-9888-c896ce06910d
order_id: 3
amount: 130000
currency: INR
status: SUCCESS
```

### 4. Create Notification
```powershell
$notification = @{
    user_id = $newOrder.userId
    message = "Your order #$($newOrder.id) has been created and payment was successful"
    channel = "EMAIL"
} | ConvertTo-Json

$newNotification = Invoke-RestMethod `
    -Uri http://localhost:8085/api/notifications `
    -Method POST `
    -ContentType "application/json" `
    -Body $notification
```

Verified Redis record:
```text
notification_id: 5260dcbb-3042-4868-96d8-a2ca6fe62fce
user_id: 1
status: QUEUED
```

## Frontend E2E verification
Frontend URL:
```text
http://localhost:5173/
```

Verified:
- NexCart UI loads
- Product cards load from Product Service
- Laptop, Keyboard and Mouse displayed
- Search works
- Product can be added to cart
- Cart count updates

### CORS issue and fix
Initial browser error:
```text
Failed to fetch. Make sure Product Service is running on port 8082.
```

Product Service itself was healthy. Root cause was browser CORS between ports 5173 and 8082.

Fixed by adding the `cors` package and:
```javascript
app.use(cors({
  origin: "http://localhost:5173"
}));
```

After the fix, products displayed correctly in the UI.

## Persistence verification
- Order data remained after Order Service restart.
- Payment data remained after Payment Service restart.
- Notification data remained after Notification Service restart.

## Scope note
Current frontend directly integrates with Product Service. The complete business chain was verified through backend APIs:
```text
User → Product → Order → Payment → Notification
```
The browser UI does not yet trigger the entire Order → Payment → Notification workflow automatically. That can be implemented later as a frontend/business-flow enhancement.

## Final Phase 1.8 checkpoint
**Application Testing / E2E testing complete.**

## Phase 1 checkpoint
Phase 1 application development and local integration is complete:
- Environment setup
- Five backend services
- Frontend
- PostgreSQL / MySQL / MongoDB / Redis
- Database integrations
- Local E2E verification
- Frontend Product API + CORS verification
