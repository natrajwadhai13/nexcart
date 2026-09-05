# NexCart – Product Service

## Technology
- Node.js 22.14.0
- npm 10.9.2
- Express 5.1.0
- MySQL 8.4
- `mysql2`
- `cors`

## Service
- Port: `8082`
- Health: `/health`
- API: `/api/products`

## Database
Docker container: `nexcart-mysql`
- Database: `nexcart`
- User: `nexcart`
- Host port: `3307`

## Install
```powershell
npm install
npm install cors
```

## API testing

### Health
```powershell
Invoke-RestMethod http://localhost:8082/health
```

Expected:
```text
service         status database
-------         ------ --------
product-service UP     UP
```

### List
```powershell
Invoke-RestMethod http://localhost:8082/api/products
```

Verified products:
- id 1 – Laptop – 65000 – stock 10
- id 2 – Keyboard – 2500 – stock 30
- id 3 – Mouse – 1200 – stock 50

### Create
```powershell
$product = @{
    name = "Mouse"
    price = 1200
    stock = 50
} | ConvertTo-Json

Invoke-RestMethod `
  -Uri http://localhost:8082/api/products `
  -Method POST `
  -ContentType "application/json" `
  -Body $product
```

### Get
```powershell
Invoke-RestMethod http://localhost:8082/api/products/3
```

### 404 test
```powershell
Invoke-RestMethod http://localhost:8082/api/products/999
```

Expected HTTP 404:
```json
{"message":"Product not found"}
```

## MySQL implementation
The service uses a MySQL connection pool and parameterized SQL queries for GET/POST operations.

Table:
```sql
CREATE TABLE IF NOT EXISTS products (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  price DECIMAL(12,2) NOT NULL,
  stock INT NOT NULL
);
```

## CORS
The frontend runs on `http://localhost:5173`, while Product Service runs on `http://localhost:8082`. CORS is enabled for the frontend origin:

```javascript
app.use(cors({
  origin: "http://localhost:5173"
}));
```

This fixed the browser `Failed to fetch` error while direct PowerShell API calls were already working.

## Troubleshooting

### Problem: `Cannot POST /api/products`
Root cause: starter `server.js` did not contain a POST route.

Solution: added POST `/api/products`.

### Problem: browser shows `Failed to fetch`
Root cause: browser CORS policy blocked `http://localhost:5173` from calling `http://localhost:8082`.

Solution:
```powershell
npm install cors
```
Add:
```javascript
app.use(cors({
  origin: "http://localhost:5173"
}));
```

### Problem: local Windows MySQL port conflict
Existing Windows MySQL services use their own ports. NexCart Docker MySQL uses host port `3307`.

## Checkpoint
**Product Service + MySQL + frontend CORS integration complete.**
