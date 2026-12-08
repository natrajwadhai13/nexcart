Exactly. 👍 We continue in this order, but **one step at a time** so the project doesn't get confusing:

```text
5.11  ConfigMap + Secrets
  ↓
5.12  Health Checks + Resource Requests/Limits
  ↓
5.13  ServiceAccount + RBAC
  ↓
5.14  NetworkPolicy
  ↓
Phase 6  Helm
  ↓
Phase 7  Security
  ↓
Phase 8  Observability
  ↓
Phase 9  Terraform
  ↓
Phase 10 Azure AKS
  ↓
Phase 11 Key Vault + Identity
  ↓
Phase 12 GitLab CI/CD
  ↓
Phase 13 ArgoCD / GitOps
```

Let's start **Step 5.11**.

# Step 5.11 — ConfigMap + Secrets

Currently our backend YAMLs contain configuration and credentials directly:

```yaml
env:
  - name: DB_HOST
    value: "mysql"

  - name: DB_PASSWORD
    value: "nexcart123"
```

That's not a good production practice.

We'll separate:

### ConfigMap

For **non-sensitive configuration**:

```text
DB_HOST
DB_PORT
DB_NAME
SERVICE URLs
```

### Secret

For **sensitive information**:

```text
DB_USERNAME
DB_PASSWORD
MONGO credentials
```

Architecture:

```text
                 Kubernetes
                     │
          ┌──────────┴──────────┐
          │                     │
      ConfigMap               Secret
          │                     │
     non-sensitive          sensitive
          │                     │
          └──────────┬──────────┘
                     ↓
               Backend Pods
```

---

## 5.11.1 Create ConfigMap

Create:

```text
kubernetes/configmap.yaml
```

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: nexcart-config
data:
  POSTGRES_HOST: "postgres"
  POSTGRES_PORT: "5432"
  POSTGRES_DB: "nexcart"

  MYSQL_HOST: "mysql"
  MYSQL_PORT: "3306"
  MYSQL_DB: "nexcart"

  MONGODB_HOST: "mongodb"
  MONGODB_PORT: "27017"

  REDIS_HOST: "redis"
  REDIS_PORT: "6379"

  USER_SERVICE_URL: "http://user-service:8081"

  PRODUCT_SERVICE_URL: "http://product-service:8082"

  ORDER_SERVICE_URL: "http://order-service:8083"

  PAYMENT_SERVICE_URL: "http://payment-service:8084"

  NOTIFICATION_SERVICE_URL: "http://notification-service:8085"
```

Apply:

```bash
kubectl apply -f kubernetes/configmap.yaml
```

Verify:

```bash
kubectl get configmap
```

Details:

```bash
kubectl describe configmap nexcart-config
```

---

# 5.11.2 Create Kubernetes Secret

Create:

```text
kubernetes/secrets.yaml
```

For our local lab, we'll use `stringData`. Kubernetes will handle the encoding.

```yaml
apiVersion: v1
kind: Secret
metadata:
  name: nexcart-secrets
type: Opaque
stringData:
  POSTGRES_USERNAME: "nexcart"
  POSTGRES_PASSWORD: "nexcart123"

  MYSQL_USERNAME: "nexcart"
  MYSQL_PASSWORD: "nexcart123"

  MONGODB_USERNAME: "nexcart"
  MONGODB_PASSWORD: "nexcart123"
```

Apply:

```bash
kubectl apply -f kubernetes/secrets.yaml
```

Verify:

```bash
kubectl get secrets
```

You should see:

```text
nexc​​art-secrets
```

You can inspect metadata:

```bash
kubectl describe secret nexcart-secrets
```

**Don't use `kubectl get secret -o yaml` casually**, because that displays the encoded secret values.

---

# 5.11.3 Update User Service

Now we'll remove the hardcoded PostgreSQL configuration from:

```text
kubernetes/backend/user-service.yaml
```

The container environment should become:

```yaml
env:
  - name: JAVA_TOOL_OPTIONS
    value: "-Duser.timezone=UTC"

  - name: SPRING_DATASOURCE_URL
    value: "jdbc:postgresql://postgres:5432/nexcart?options=-c%20TimeZone%3DUTC"

  - name: SPRING_DATASOURCE_USERNAME
    valueFrom:
      secretKeyRef:
        name: nexcart-secrets
        key: POSTGRES_USERNAME

  - name: SPRING_DATASOURCE_PASSWORD
    valueFrom:
      secretKeyRef:
        name: nexcart-secrets
        key: POSTGRES_PASSWORD
```

Notice:

```text
username → Secret
password → Secret
```

---

# 5.11.4 Update Order Service

In:

```text
kubernetes/backend/order-service.yaml
```

use:

```yaml
env:
  - name: JAVA_TOOL_OPTIONS
    value: "-Duser.timezone=UTC"

  - name: SPRING_DATASOURCE_URL
    value: "jdbc:postgresql://postgres:5432/nexcart?options=-c%20TimeZone%3DUTC"

  - name: SPRING_DATASOURCE_USERNAME
    valueFrom:
      secretKeyRef:
        name: nexcart-secrets
        key: POSTGRES_USERNAME

  - name: SPRING_DATASOURCE_PASSWORD
    valueFrom:
      secretKeyRef:
        name: nexcart-secrets
        key: POSTGRES_PASSWORD
```

---

# 5.11.5 Update Product Service

For Product Service:

```yaml
env:
  - name: PORT
    value: "8082"

  - name: DB_HOST
    valueFrom:
      configMapKeyRef:
        name: nexcart-config
        key: MYSQL_HOST

  - name: DB_PORT
    valueFrom:
      configMapKeyRef:
        name: nexcart-config
        key: MYSQL_PORT

  - name: DB_USER
    valueFrom:
      secretKeyRef:
        name: nexcart-secrets
        key: MYSQL_USERNAME

  - name: DB_PASSWORD
    valueFrom:
      secretKeyRef:
        name: nexcart-secrets
        key: MYSQL_PASSWORD

  - name: DB_NAME
    valueFrom:
      configMapKeyRef:
        name: nexcart-config
        key: MYSQL_DB
```

Now the application gets:

```text
DB_HOST     ← ConfigMap
DB_PORT     ← ConfigMap
DB_NAME     ← ConfigMap

DB_USER     ← Secret
DB_PASSWORD ← Secret
```

---

# 5.11.6 Update Payment Service

```yaml
env:
  - name: MONGO_URI
    value: "mongodb://nexcart:nexcart123@mongodb:27017/?authSource=admin"
```

For now, we should improve this further rather than leaving credentials embedded in the URI.

Use:

```yaml
env:
  - name: MONGODB_HOST
    valueFrom:
      configMapKeyRef:
        name: nexcart-config
        key: MONGODB_HOST

  - name: MONGODB_PORT
    valueFrom:
      configMapKeyRef:
        name: nexcart-config
        key: MONGODB_PORT

  - name: MONGODB_USERNAME
    valueFrom:
      secretKeyRef:
        name: nexcart-secrets
        key: MONGODB_USERNAME

  - name: MONGODB_PASSWORD
    valueFrom:
      secretKeyRef:
        name: nexcart-secrets
        key: MONGODB_PASSWORD
```

**But there is a catch:** your current `payment-service` Python code expects the existing `MONGO_URI` environment variable. So we should **not change this blindly**.

For this service, we'll inspect/adapt the application configuration before modifying it.

---

# 5.11.7 Apply ConfigMap and Secret

First:

```bash
kubectl apply -f kubernetes/configmap.yaml
kubectl apply -f kubernetes/secrets.yaml
```

Verify:

```bash
kubectl get configmap
kubectl get secrets
```

Then update the **User Service, Order Service and Product Service** YAMLs as above.

Apply:

```bash
kubectl apply -f kubernetes/backend/user-service.yaml
kubectl apply -f kubernetes/backend/order-service.yaml
kubectl apply -f kubernetes/backend/product-service.yaml
```

Check:

```bash
kubectl get pods
```

Kubernetes will create new Pods because the Deployment configuration changed.

### Don't modify Payment Service yet

Because its Python code currently uses `MONGO_URI`, we'll handle that correctly rather than breaking a working service.

---

## What we have achieved

Before:

```text
Deployment YAML
   ├── DB_HOST
   ├── DB_USER
   ├── DB_PASSWORD
   └── DB configuration
```

After:

```text
ConfigMap ───────→ non-sensitive configuration
                         ↓
Secret ──────────→ credentials
                         ↓
                    Application
```

And later, in Azure:

```text
Azure Key Vault
       ↓
AKS Workload Identity
       ↓
Kubernetes Secret
       ↓
Application
```

That's the production-style evolution we want for NexCart.

**Start only with these two commands now:**

```bash
kubectl apply -f kubernetes/configmap.yaml
kubectl apply -f kubernetes/secrets.yaml
```

Then:

```bash
kubectl get configmap
kubectl get secrets
```

Send that output. We'll then update the three services safely and verify them before moving to **Step 5.12 — Health Checks + Resource Requests/Limits**.

============================


Perfect. ✅ **ConfigMap + Secret successfully created**, and User, Order, Product deployments are updated.

Now verify that the pods restarted and are using the new configuration.

### Step 5.11 — Verify

Run:

```bash
kubectl get pods
```

Then check the environment variables inside each pod:

```bash
kubectl exec deployment/user-service -- printenv | grep -E 'POSTGRES|JAVA_TOOL'
```

```bash
kubectl exec deployment/order-service -- printenv | grep -E 'POSTGRES|JAVA_TOOL'
```

```bash
kubectl exec deployment/product-service -- printenv | grep -E 'MYSQL'
```

For Product Service, you should see values coming from ConfigMap/Secret, for example:

```text
DB_HOST=mysql
DB_PORT=3306
DB_NAME=nexcart
DB_USER=nexcart
```

**Don't print passwords** in the terminal.

Finally verify application health:

```bash
kubectl get pods
kubectl logs deployment/user-service --tail=20
kubectl logs deployment/order-service --tail=20
kubectl logs deployment/product-service --tail=20
```

If all three are `Running` and logs show no configuration/database errors, **Step 5.11 is complete**.

Then we'll update the remaining **Payment, Notification and API Gateway** deployments to use ConfigMap/Secret.

============================

Yes. For **Notification Service**, your existing application expects:

```text
REDIS_HOST
REDIS_PORT
```

So we will take both from the **ConfigMap**.

Open:

```text
kubernetes/backend/notification-service.yaml
```

Use this complete file:

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: notification-service
spec:
  replicas: 1
  selector:
    matchLabels:
      app: notification-service
  template:
    metadata:
      labels:
        app: notification-service
    spec:
      containers:
        - name: notification-service
          image: nexcart/notification-service:1.0
          imagePullPolicy: IfNotPresent
          ports:
            - containerPort: 8085
          env:
            - name: REDIS_HOST
              valueFrom:
                configMapKeyRef:
                  name: nexcart-config
                  key: REDIS_HOST

            - name: REDIS_PORT
              valueFrom:
                configMapKeyRef:
                  name: nexcart-config
                  key: REDIS_PORT
---
apiVersion: v1
kind: Service
metadata:
  name: notification-service
spec:
  selector:
    app: notification-service
  ports:
    - port: 8085
      targetPort: 8085
```

### Apply

```bash
kubectl apply -f kubernetes/backend/notification-service.yaml
```

Then:

```bash
kubectl rollout status deployment/notification-service
```

Check:

```bash
kubectl get pod -l app=notification-service
```

Expected:

```text
notification-service-xxxxx   1/1   Running
```

Then verify logs:

```bash
kubectl logs deployment/notification-service --tail=30
```

### Verify environment

```bash
kubectl exec deployment/notification-service -- printenv | grep REDIS
```

Expected:

```text
REDIS_HOST=redis
REDIS_PORT=6379
```

**Notification Service is now using ConfigMap correctly.** ✅

Next is **API Gateway**, which only needs `USER_SERVICE_URL` from ConfigMap.
=================================================

## Step 5.11 — API Gateway

Now update:

```text
kubernetes/backend/api-gateway.yaml
```

Use this:

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: api-gateway
spec:
  replicas: 1
  selector:
    matchLabels:
      app: api-gateway
  template:
    metadata:
      labels:
        app: api-gateway
    spec:
      containers:
        - name: api-gateway
          image: nexcart/api-gateway:1.0
          imagePullPolicy: IfNotPresent
          ports:
            - containerPort: 8080
          env:
            - name: PORT
              value: "8080"

            - name: USER_SERVICE_URL
              valueFrom:
                configMapKeyRef:
                  name: nexcart-config
                  key: USER_SERVICE_URL
---
apiVersion: v1
kind: Service
metadata:
  name: api-gateway
spec:
  selector:
    app: api-gateway
  ports:
    - port: 8080
      targetPort: 8080
```

Apply:

```bash
kubectl apply -f kubernetes/backend/api-gateway.yaml
```

Check rollout:

```bash
kubectl rollout status deployment/api-gateway
```

Check pod:

```bash
kubectl get pod -l app=api-gateway
```

Verify ConfigMap value:

```bash
kubectl exec deployment/api-gateway -- printenv | grep USER_SERVICE
```

Expected:

```text
USER_SERVICE_URL=http://user-service:8081
```

Then check health:

```bash
kubectl exec deployment/api-gateway -- wget -qO- http://localhost:8080/health
```

Expected:

```json
{"service":"api-gateway","status":"UP"}
```

### Step 5.11 final verification

Run:

```bash
kubectl get pods
kubectl get configmap nexcart-config
kubectl get secret nexcart-secrets
```

All **7 application services** should be `1/1 Running`.

Once this is successful, **Step 5.11 ConfigMap + Secrets is complete**.

Then we move directly to **Step 5.12 — Health Checks + Resource Requests/Limits**.
