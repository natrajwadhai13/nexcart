Exactly. We found the issue. ✅

Your frontend has this hardcoded URL:

```javascript
const PRODUCT_API = "http://localhost:8082/api/products";
```

And the built `dist` also contains the same URL. 

When you open the frontend from your Windows laptop, `localhost:8082` means **Windows laptop**, not Ubuntu/Kubernetes.

### Correct Kubernetes approach

Don't expose Product Service directly to the laptop. We should route:

```text
Laptop Browser
     ↓
192.168.16.131:8088
     ↓
NGINX Ingress
     ↓
Frontend
```

And API:

```text
Browser
  ↓
/api/products
  ↓
Ingress
  ↓
product-service:8082
```

### Step 1 — Change frontend

Open:

```text
application/frontend/src/main.jsx
```

Change:

```javascript
const PRODUCT_API = "http://localhost:8082/api/products";
```

to:

```javascript
const PRODUCT_API = "/api/products";
```

This is better because the browser will call:

```text
http://192.168.16.131:8088/api/products
```

instead of:

```text
http://localhost:8082/api/products
```

### Step 2 — Build frontend

From:

```bash
cd /home/devops/nexcart/application/frontend
```

run:

```bash
npm run build
```

### Step 3 — Rebuild Docker image

Because your frontend is compiled into the Docker image:

```bash
cd /home/devops/nexcart
docker build -t nexcart/frontend:1.0 application/frontend
```

### Step 4 — Load new image into Kind

```bash
kind load docker-image nexcart/frontend:1.0 --name nexcart
```

### Step 5 — Restart frontend

```bash
kubectl rollout restart deployment/frontend
```

Then:

```bash
kubectl rollout status deployment/frontend
```

### Step 6 — Test API through Ingress

Before opening browser, test from Ubuntu:

```bash
curl http://192.168.16.131:8088/api/products
```

Expected product JSON:

```json
[
  {
    "id": 1,
    "name": "...",
    "price": ...,
    "stock": ...
  }
]
```

Then refresh your Windows browser:

```text
http://192.168.16.131:8088
```

The products should load.

**One important point:** our current Ingress only has `/api/users` routed to API Gateway. We need to add `/api/products` → `product-service` as well. So **don't stop after changing the frontend**; after the build/redeploy, we'll update the Ingress route.
