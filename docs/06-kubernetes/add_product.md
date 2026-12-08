Good — now the **Ingress routing is working**. The request reached Product Service, because we're getting:

```json
{"message":"Failed to fetch products"}
```

So the problem is now **Product Service → MySQL connectivity/query**, not frontend or Ingress.

Let's troubleshoot only that.

### 1. Check Product Service logs

Run:

```bash
kubectl logs deployment/product-service --tail=50
```

### 2. Check MySQL Pod

```bash
kubectl get pods -l app=mysql
```

Then:

```bash
kubectl get svc mysql
```

Expected:

```text
mysql   ClusterIP   ...   3306/TCP
```

### 3. Test Product Service directly inside the Pod

```bash
kubectl exec deployment/product-service -- wget -qO- http://localhost:8082/health
```

Expected:

```json
{"service":"product-service","status":"UP","database":"UP"}
```

If it says:

```json
"database":"DOWN"
```

then MySQL connection is the issue.

### 4. Check Product Service environment

```bash
kubectl exec deployment/product-service -- printenv | grep -E '^DB_|^PORT'
```

Expected:

```text
PORT=8082
DB_HOST=mysql
DB_PORT=3306
DB_USER=nexcart
DB_NAME=nexcart
```

Don't print `DB_PASSWORD`.

---

### Most important

Please run **this first**:

```bash
kubectl logs deployment/product-service --tail=50
```

The log should tell us the exact MySQL error. Paste that output here, and we'll fix the actual cause rather than changing anything unnecessarily.


======================================================

Great — now the root cause is **confirmed**.

Your Product Service is healthy:

```text
/health → database: UP
```

But the actual products table is missing:

```text
Table 'nexcart.products' doesn't exist
```

This happened because **Docker Compose MySQL and Kubernetes MySQL are separate MySQL instances**. Your products table/data existed in the Docker Compose MySQL, but the new Kubernetes MySQL started with an empty database.

## Fix: create `products` table in Kubernetes MySQL

First connect to the MySQL Pod:

```bash
kubectl exec -it deployment/mysql -- mysql -unexcart -pnexcart123 nexcart
```

Then run:

```sql
CREATE TABLE products (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    stock INT NOT NULL
);
```

Insert your test products:

```sql
INSERT INTO products (name, price, stock) VALUES
('Wireless Headphones', 2999.00, 25),
('Mechanical Keyboard', 4999.00, 15),
('Gaming Mouse', 1999.00, 30);
```

Verify:

```sql
SELECT * FROM products;
```

You should see the products.

Exit:

```sql
exit
```

### Then test Product Service

```bash
curl http://192.168.16.131:8088/api/products
```

You should now get:

```json
[
  {
    "id": 1,
    "name": "Wireless Headphones",
    "price": "2999.00",
    "stock": 25
  }
]
```

Then refresh your Windows browser:

```text
http://192.168.16.131:8088
```

Products should load. ✅

### One important observation

You also had these earlier:

```text
Database health check failed: getaddrinfo EAI_AGAIN mysql
```

but later:

```json
{"service":"product-service","status":"UP","database":"UP"}
```

So the **DNS/MySQL connectivity issue recovered**. The current blocking issue is simply:

```text
MySQL database exists
        ↓
nexcart database exists
        ↓
products table ❌ missing
```

After this works, we'll make the database initialization **declarative** instead of manually creating tables, so rebuilding the Kubernetes environment doesn't lose this setup.
================================