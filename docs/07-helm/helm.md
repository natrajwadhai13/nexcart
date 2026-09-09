# Phase 6 — Helm

Now we'll convert the **working Kubernetes YAML deployment into a reusable Helm chart**. We won't change the application.

The goal is to demonstrate Helm properly in your interview/project:

```text
Existing Kubernetes YAML
        ↓
     Helm Chart
        ↓
values.yaml
        ↓
helm install
        ↓
Kubernetes
```

## 6.1 First, check current Kubernetes files

From your Ubuntu VM:

```bash
cd /home/devops/nexcart

ls kubernetes
```

You should have files similar to:

```text
namespace.yaml
configmap.yaml
secrets.yaml
postgres.yaml
mysql.yaml
mongodb.yaml
redis.yaml
user-service.yaml
product-service.yaml
order-service.yaml
payment-service.yaml
notification-service.yaml
api-gateway.yaml
frontend.yaml
ingress.yaml
```

**Don't delete these files.** We'll keep them as the original Kubernetes manifests and create Helm separately.

---

# 6.2 Create Helm chart

Run:

```bash
cd /home/devops/nexcart

mkdir -p helm/nexcart/templates

cd helm/nexcart

touch Chart.yaml
touch values.yaml

touch templates/configmap.yaml
touch templates/secret.yaml
touch templates/postgres.yaml
touch templates/mysql.yaml
touch templates/mongodb.yaml
touch templates/redis.yaml
touch templates/user-service.yaml
touch templates/product-service.yaml
touch templates/order-service.yaml
touch templates/payment-service.yaml
touch templates/notification-service.yaml
touch templates/api-gateway.yaml
touch templates/frontend.yaml
touch templates/ingress.yaml
```

Check:

```bash
tree helm/nexcart
```

Expected:

```text
helm/nexcart
├── Chart.yaml
├── values.yaml
└── templates
    ├── api-gateway.yaml
    ├── configmap.yaml
    ├── frontend.yaml
    ├── ingress.yaml
    ├── mongodb.yaml
    ├── mysql.yaml
    ├── notification-service.yaml
    ├── payment-service.yaml
    ├── postgres.yaml
    ├── product-service.yaml
    ├── redis.yaml
    ├── secret.yaml
    ├── user-service.yaml
    └── order-service.yaml
```

---

# 6.3 `Chart.yaml`

Open:

```text
helm/nexcart/Chart.yaml
```

Put:

```yaml
apiVersion: v2
name: nexcart
description: NexCart Cloud-Native E-Commerce Platform
type: application
version: 1.0.0
appVersion: "1.0"
```

### Interview meaning

`Chart.yaml` contains the metadata of the Helm chart.

Important fields:

```text
name        → chart name
version     → Helm chart version
appVersion  → application version
type        → application chart
```

---

# 6.4 `values.yaml`

This is the most important Helm file because we'll move configurable values here.

Put this in:

```text
helm/nexcart/values.yaml
```

```yaml
namespace: nexcart

images:
  userService:
    repository: nexcart/user-service
    tag: "1.0"

  productService:
    repository: nexcart/product-service
    tag: "1.0"

  orderService:
    repository: nexcart/order-service
    tag: "1.0"

  paymentService:
    repository: nexcart/payment-service
    tag: "1.0"

  notificationService:
    repository: nexcart/notification-service
    tag: "1.0"

  apiGateway:
    repository: nexcart/api-gateway
    tag: "1.0"

  frontend:
    repository: nexcart/frontend
    tag: "1.0"

postgres:
  image: postgres
  tag: "17"

mysql:
  image: mysql
  tag: "8.4"

mongodb:
  image: mongo
  tag: "8"

redis:
  image: redis
  tag: "7"

services:
  userService:
    port: 8081

  productService:
    port: 8082

  orderService:
    port: 8083

  paymentService:
    port: 8084

  notificationService:
    port: 8085

  apiGateway:
    port: 8080

  frontend:
    port: 80

ingress:
  enabled: true
  className: nginx
```

Now instead of hardcoding:

```yaml
image: nexcart/product-service:1.0
```

we can use:

```yaml
image: "{{ .Values.images.productService.repository }}:{{ .Values.images.productService.tag }}"
```

That's the key benefit of Helm.

---

# 6.5 ConfigMap template

Open:

```text
helm/nexcart/templates/configmap.yaml
```

Put:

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

---

# 6.6 Secret template

Open:

```text
helm/nexcart/templates/secret.yaml
```

For the local lab, use:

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

⚠️ **Important:** this is only for our local lab. Later, when we reach **Azure Key Vault**, these credentials will be removed from the Helm chart and handled securely.

---

# 6.7 PostgreSQL

Open:

```text
helm/nexcart/templates/postgres.yaml
```

```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: postgres-pvc
spec:
  accessModes:
    - ReadWriteOnce
  resources:
    requests:
      storage: 1Gi

---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: postgres
spec:
  replicas: 1
  selector:
    matchLabels:
      app: postgres
  template:
    metadata:
      labels:
        app: postgres
    spec:
      containers:
        - name: postgres
          image: "{{ .Values.postgres.image }}:{{ .Values.postgres.tag }}"
          ports:
            - containerPort: 5432
          env:
            - name: POSTGRES_DB
              value: "nexcart"
            - name: POSTGRES_USER
              valueFrom:
                secretKeyRef:
                  name: nexcart-secrets
                  key: POSTGRES_USERNAME
            - name: POSTGRES_PASSWORD
              valueFrom:
                secretKeyRef:
                  name: nexcart-secrets
                  key: POSTGRES_PASSWORD
          volumeMounts:
            - name: postgres-storage
              mountPath: /var/lib/postgresql/data
      volumes:
        - name: postgres-storage
          persistentVolumeClaim:
            claimName: postgres-pvc

---
apiVersion: v1
kind: Service
metadata:
  name: postgres
spec:
  selector:
    app: postgres
  ports:
    - port: 5432
      targetPort: 5432
```

---

# 6.8 MySQL

`templates/mysql.yaml`

```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: mysql-pvc
spec:
  accessModes:
    - ReadWriteOnce
  resources:
    requests:
      storage: 1Gi

---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: mysql
spec:
  replicas: 1
  selector:
    matchLabels:
      app: mysql
  template:
    metadata:
      labels:
        app: mysql
    spec:
      containers:
        - name: mysql
          image: "{{ .Values.mysql.image }}:{{ .Values.mysql.tag }}"
          ports:
            - containerPort: 3306
          env:
            - name: MYSQL_DATABASE
              value: "nexcart"
            - name: MYSQL_USER
              valueFrom:
                secretKeyRef:
                  name: nexcart-secrets
                  key: MYSQL_USERNAME
            - name: MYSQL_PASSWORD
              valueFrom:
                secretKeyRef:
                  name: nexcart-secrets
                  key: MYSQL_PASSWORD
            - name: MYSQL_ROOT_PASSWORD
              valueFrom:
                secretKeyRef:
                  name: nexcart-secrets
                  key: MYSQL_PASSWORD
          volumeMounts:
            - name: mysql-storage
              mountPath: /var/lib/mysql
      volumes:
        - name: mysql-storage
          persistentVolumeClaim:
            claimName: mysql-pvc

---
apiVersion: v1
kind: Service
metadata:
  name: mysql
spec:
  selector:
    app: mysql
  ports:
    - port: 3306
      targetPort: 3306
```

---

# 6.9 MongoDB

`templates/mongodb.yaml`

```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: mongodb-pvc
spec:
  accessModes:
    - ReadWriteOnce
  resources:
    requests:
      storage: 1Gi

---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: mongodb
spec:
  replicas: 1
  selector:
    matchLabels:
      app: mongodb
  template:
    metadata:
      labels:
        app: mongodb
    spec:
      containers:
        - name: mongodb
          image: "{{ .Values.mongodb.image }}:{{ .Values.mongodb.tag }}"
          ports:
            - containerPort: 27017
          env:
            - name: MONGO_INITDB_ROOT_USERNAME
              valueFrom:
                secretKeyRef:
                  name: nexcart-secrets
                  key: MONGODB_USERNAME
            - name: MONGO_INITDB_ROOT_PASSWORD
              valueFrom:
                secretKeyRef:
                  name: nexcart-secrets
                  key: MONGODB_PASSWORD
          volumeMounts:
            - name: mongodb-storage
              mountPath: /data/db
      volumes:
        - name: mongodb-storage
          persistentVolumeClaim:
            claimName: mongodb-pvc

---
apiVersion: v1
kind: Service
metadata:
  name: mongodb
spec:
  selector:
    app: mongodb
  ports:
    - port: 27017
      targetPort: 27017
```

---

# 6.10 Redis

`templates/redis.yaml`

```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: redis-pvc
spec:
  accessModes:
    - ReadWriteOnce
  resources:
    requests:
      storage: 1Gi

---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: redis
spec:
  replicas: 1
  selector:
    matchLabels:
      app: redis
  template:
    metadata:
      labels:
        app: redis
    spec:
      containers:
        - name: redis
          image: "{{ .Values.redis.image }}:{{ .Values.redis.tag }}"
          ports:
            - containerPort: 6379
          volumeMounts:
            - name: redis-storage
              mountPath: /data
      volumes:
        - name: redis-storage
          persistentVolumeClaim:
            claimName: redis-pvc

---
apiVersion: v1
kind: Service
metadata:
  name: redis
spec:
  selector:
    app: redis
  ports:
    - port: 6379
      targetPort: 6379
```

---

# 6.11 Backend services

We can make the service templates concise.

### User Service

`templates/user-service.yaml`

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: user-service
spec:
  replicas: 1
  selector:
    matchLabels:
      app: user-service
  template:
    metadata:
      labels:
        app: user-service
    spec:
      containers:
        - name: user-service
          image: "{{ .Values.images.userService.repository }}:{{ .Values.images.userService.tag }}"
          ports:
            - containerPort: 8081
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
          readinessProbe:
            httpGet:
              path: /actuator/health
              port: 8081
            initialDelaySeconds: 20
            periodSeconds: 10
          livenessProbe:
            httpGet:
              path: /actuator/health
              port: 8081
            initialDelaySeconds: 30
            periodSeconds: 20

---
apiVersion: v1
kind: Service
metadata:
  name: user-service
spec:
  selector:
    app: user-service
  ports:
    - port: 8081
      targetPort: 8081
```

### Product Service

`templates/product-service.yaml`

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: product-service
spec:
  replicas: 1
  selector:
    matchLabels:
      app: product-service
  template:
    metadata:
      labels:
        app: product-service
    spec:
      containers:
        - name: product-service
          image: "{{ .Values.images.productService.repository }}:{{ .Values.images.productService.tag }}"
          ports:
            - containerPort: 8082
          env:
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
            - name: DB_NAME
              valueFrom:
                configMapKeyRef:
                  name: nexcart-config
                  key: MYSQL_DB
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
          readinessProbe:
            httpGet:
              path: /health
              port: 8082
            initialDelaySeconds: 15
            periodSeconds: 10
          livenessProbe:
            httpGet:
              path: /health
              port: 8082
            initialDelaySeconds: 30
            periodSeconds: 20

---
apiVersion: v1
kind: Service
metadata:
  name: product-service
spec:
  selector:
    app: product-service
  ports:
    - port: 8082
      targetPort: 8082
```

---

I'll keep the remaining service templates following the **same structure as your already-working Kubernetes manifests**, rather than changing your application configuration.

For the first Helm checkpoint, however, **don't install anything yet**.

## 6.12 First Helm validation

Run:

```bash
cd /home/devops/nexcart/helm/nexcart

helm lint .
```

Then:

```bash
helm template nexcart .
```

And:

```bash
helm template nexcart . > rendered.yaml
```

Then inspect:

```bash
less rendered.yaml
```

### Why we do this before `helm install`

We want to catch:

```text
YAML syntax errors
        ↓
Helm template errors
        ↓
Wrong values
        ↓
Wrong Kubernetes manifests
```

before Helm touches the cluster.

---

### Important

Because your current Kubernetes deployment is already working, I recommend we **convert all existing manifests carefully instead of replacing everything blindly**.

So the next checkpoint is:

```bash
helm lint .
```

**Send me the output of `helm lint .`**. If it is successful, we'll complete the remaining service templates and then do:

```text
helm template
      ↓
helm install
      ↓
verify application
      ↓
helm upgrade
      ↓
helm rollback
```

That will complete the core **Helm phase**.
