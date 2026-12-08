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


=========================================

Great. I checked the **actual Kubernetes ZIP** and will preserve your existing configuration. The six files contain the exact ports, probes, resources, environment variables, and Ingress routes currently used by your working deployment. 

Now let's complete Helm **in one batch**.

## 6.13 Create the remaining Helm templates

You are currently here:

```bash
cd /home/devops/nexcart/helm/nexcart
```

### 1. `order-service.yaml`

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: order-service
spec:
  replicas: 1
  selector:
    matchLabels:
      app: order-service
  template:
    metadata:
      labels:
        app: order-service
    spec:
      containers:
        - name: order-service
          image: "{{ .Values.images.orderService.repository }}:{{ .Values.images.orderService.tag }}"
          imagePullPolicy: IfNotPresent
          ports:
            - containerPort: 8083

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

---
apiVersion: v1
kind: Service
metadata:
  name: order-service
spec:
  selector:
    app: order-service
  ports:
    - port: 8083
      targetPort: 8083
```

---

### 2. `payment-service.yaml`

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: payment-service
spec:
  replicas: 1
  selector:
    matchLabels:
      app: payment-service
  template:
    metadata:
      labels:
        app: payment-service
    spec:
      containers:
        - name: payment-service
          image: "{{ .Values.images.paymentService.repository }}:{{ .Values.images.paymentService.tag }}"
          imagePullPolicy: IfNotPresent
          ports:
            - containerPort: 8084

          readinessProbe:
            httpGet:
              path: /health
              port: 8084
            initialDelaySeconds: 10
            periodSeconds: 10
            timeoutSeconds: 3
            failureThreshold: 3

          livenessProbe:
            httpGet:
              path: /health
              port: 8084
            initialDelaySeconds: 30
            periodSeconds: 20
            timeoutSeconds: 3
            failureThreshold: 3

          resources:
            requests:
              cpu: "100m"
              memory: "128Mi"
            limits:
              cpu: "500m"
              memory: "256Mi"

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

---
apiVersion: v1
kind: Service
metadata:
  name: payment-service
spec:
  selector:
    app: payment-service
  ports:
    - port: 8084
      targetPort: 8084
```

---

### 3. `notification-service.yaml`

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
          image: "{{ .Values.images.notificationService.repository }}:{{ .Values.images.notificationService.tag }}"
          imagePullPolicy: IfNotPresent
          ports:
            - containerPort: 8085

          readinessProbe:
            httpGet:
              path: /health
              port: 8085
            initialDelaySeconds: 10
            periodSeconds: 10
            timeoutSeconds: 3
            failureThreshold: 3

          livenessProbe:
            httpGet:
              path: /health
              port: 8085
            initialDelaySeconds: 30
            periodSeconds: 20
            timeoutSeconds: 3
            failureThreshold: 3

          resources:
            requests:
              cpu: "100m"
              memory: "128Mi"
            limits:
              cpu: "500m"
              memory: "256Mi"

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

---

### 4. `api-gateway.yaml`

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
          image: "{{ .Values.images.apiGateway.repository }}:{{ .Values.images.apiGateway.tag }}"
          imagePullPolicy: IfNotPresent
          ports:
            - containerPort: 8080

          readinessProbe:
            httpGet:
              path: /health
              port: 8080
            initialDelaySeconds: 10
            periodSeconds: 10
            timeoutSeconds: 3
            failureThreshold: 3

          livenessProbe:
            httpGet:
              path: /health
              port: 8080
            initialDelaySeconds: 30
            periodSeconds: 20
            timeoutSeconds: 3
            failureThreshold: 3

          resources:
            requests:
              cpu: "100m"
              memory: "128Mi"
            limits:
              cpu: "500m"
              memory: "256Mi"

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

---

### 5. `frontend.yaml`

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: frontend
spec:
  replicas: 1
  selector:
    matchLabels:
      app: frontend
  template:
    metadata:
      labels:
        app: frontend
    spec:
      containers:
        - name: frontend
          image: "{{ .Values.images.frontend.repository }}:{{ .Values.images.frontend.tag }}"
          imagePullPolicy: IfNotPresent
          ports:
            - containerPort: 80

          readinessProbe:
            httpGet:
              path: /
              port: 80
            initialDelaySeconds: 5
            periodSeconds: 10
            timeoutSeconds: 3
            failureThreshold: 3

          livenessProbe:
            httpGet:
              path: /
              port: 80
            initialDelaySeconds: 15
            periodSeconds: 20
            timeoutSeconds: 3
            failureThreshold: 3

          resources:
            requests:
              cpu: "50m"
              memory: "64Mi"
            limits:
              cpu: "200m"
              memory: "128Mi"

---
apiVersion: v1
kind: Service
metadata:
  name: frontend
spec:
  selector:
    app: frontend
  ports:
    - port: 80
      targetPort: 80
```

---

### 6. `ingress.yaml`

This preserves the Ingress you are currently using, including `/api/products`. 

```yaml
{{- if .Values.ingress.enabled }}
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: nexcart-ingress
spec:
  ingressClassName: {{ .Values.ingress.className }}
  rules:
    - http:
        paths:
          - path: /
            pathType: Prefix
            backend:
              service:
                name: frontend
                port:
                  number: 80

          - path: /api/users
            pathType: Prefix
            backend:
              service:
                name: api-gateway
                port:
                  number: 8080

          - path: /api/products
            pathType: Prefix
            backend:
              service:
                name: product-service
                port:
                  number: 8082
{{- end }}
```

---

# 6.14 Fix Product Service values

Make sure your existing:

```text
helm/nexcart/templates/product-service.yaml
```

uses:

```yaml
image: "{{ .Values.images.productService.repository }}:{{ .Values.images.productService.tag }}"
```

and **not**:

```yaml
image: nexcart/product-service:1.0
```

Same principle applies to User Service.

---

# 6.15 Validate the complete chart

Now run:

```bash
cd /home/devops/nexcart/helm/nexcart
```

Then:

```bash
helm lint .
```

Expected:

```text
1 chart(s) linted, 0 chart(s) failed
```

Then:

```bash
helm template nexcart .
```

And save it:

```bash
helm template nexcart . > rendered.yaml
```

Now check all application components:

```bash
grep -E 'name: (postgres|mysql|mongodb|redis|user-service|product-service|order-service|payment-service|notification-service|api-gateway|frontend)' rendered.yaml
```

### We want to see all of these

```text
postgres
mysql
mongodb
redis
user-service
product-service
order-service
payment-service
notification-service
api-gateway
frontend
```

Then verify the number of Deployments:

```bash
grep -c '^kind: Deployment' rendered.yaml
```

Expected:

```text
11
```

And Services:

```bash
grep -c '^kind: Service' rendered.yaml
```

Expected:

```text
11
```

Plus the PVCs, ConfigMap, Secret and Ingress.

---

## ⚠️ Don't run `helm install` yet

First run these **three commands**:

```bash
helm lint .
```

```bash
helm template nexcart . > rendered.yaml
```

```bash
grep -c '^kind: Deployment' rendered.yaml
```

Send me the output.

If we get **11 Deployments**, we'll move to the important part: **installing the Helm release without destroying your currently working Kubernetes deployment**, then verify the complete application.

========================================

Perfect. ✅ **Helm chart is fully rendered correctly.**

Your validation now confirms:

```text
Deployments:          11 ✅
Services:             11 ✅
PersistentVolumeClaims: 4 ✅
ConfigMap:             1 ✅
Secret:                1 ✅
Ingress:               1 ✅
```

And `helm lint` passed.

So **Phase 6 Helm — chart creation and validation is complete.**

## 6.17 — Install the Helm release

⚠️ Your existing Kubernetes resources already have the same names (`postgres`, `mysql`, `user-service`, etc.). Therefore **do not run `helm install nexcart .` into the existing `nexcart` namespace yet**. Helm will encounter resources that already exist and aren't owned by the new release.

For a safe Helm test, create a **separate namespace**:

```bash
kubectl create namespace nexcart-helm
```

Then install:

```bash
helm install nexcart-helm . -n nexcart-helm
```

Check:

```bash
helm list -A
```

Then:

```bash
kubectl get pods -n nexcart-helm
```

And:

```bash
kubectl get svc -n nexcart-helm
```

### One important point

Your Helm chart currently contains the **local database data definitions**, but the new Helm release will create **new PostgreSQL/MySQL/MongoDB/Redis PVCs** in `nexc art-helm`.

Therefore, this Helm test is primarily to prove:

> **Helm can install the entire NexCart Kubernetes stack independently.**

Your original working `nexc art` namespace remains untouched.

Run these commands:

```bash
kubectl create namespace nexcart-helm
helm install nexcart-helm . -n nexcart-helm
helm list -A
```

Then send me the output. We'll handle any installation issue before proceeding to **Helm upgrade → rollback → uninstall**, which is important for the interview demonstration.


============================

Yes — this error is clear, and **your original `nexc art` application is not broken**.

### What happened

The Helm release is being installed into:

```text
nexc art-helm
```

but the **NGINX Ingress Controller is cluster-wide**. It sees that your existing Ingress already has:

```text
host: _
path: /
```

in:

```text
nexc art/nexc art-ingress
```

Your Helm chart is trying to create the same:

```text
host: _
path: /
```

in the new namespace.

NGINX Ingress doesn't allow the same host/path combination twice, even across namespaces.

That's why you get:

```text
admission webhook "validate.nginx.ingress.kubernetes.io" denied
host "_" and path "/" is already defined
```

## Best solution for our Helm lab

Since we're only testing Helm installation in a second namespace, **disable Ingress for the Helm test**.

This is actually a good Helm concept: make Ingress configurable through `values.yaml`.

### Step 1 — Edit `values.yaml`

Open:

```text
/home/devops/nexcart/helm/nexcart/values.yaml
```

Change:

```yaml
ingress:
  enabled: true
  className: nginx
```

to:

```yaml
ingress:
  enabled: false
  className: nginx
```

Your existing `nexc art` namespace will continue using its current Ingress.

---

### Step 2 — Re-render

Run:

```bash
helm template nexcart . > rendered.yaml
```

Verify Ingress is no longer rendered:

```bash
grep '^kind: Ingress' rendered.yaml
```

It should return **nothing**.

Also check:

```bash
grep -c '^kind: Deployment' rendered.yaml
```

Expected:

```text
11
```

And:

```bash
grep -c '^kind: Service' rendered.yaml
```

Expected:

```text
11
```

---

### Step 3 — Install again

The previous Helm installation failed, so first check:

```bash
helm list -n nexcart-helm
```

If there is no release, simply run:

```bash
helm install nexcart-helm . -n nexcart-helm
```

Then:

```bash
helm list -A
```

You should see something similar to:

```text
NAME             NAMESPACE       STATUS    CHART
nexc art-helm    nexc art-helm   deployed  nexcart-1.0.0
```

Then:

```bash
kubectl get pods -n nexcart-helm
```

### ⚠️ One expected issue

The Helm release creates **new databases with empty data** because these are new PVCs. So the Product Service may initially show:

```text
Table 'nexcart.products' doesn't exist
```

That's expected and is **not a Helm failure**. We'll handle database initialization separately.

For now, the objective is:

```text
Helm
 ↓
11 Deployments
11 Services
4 PVCs
ConfigMap
Secret
 ↓
Helm Release = DEPLOYED
```

Run the `values.yaml` change and then:

```bash
helm template nexcart . > rendered.yaml
grep '^kind: Ingress' rendered.yaml
helm install nexcart-helm . -n nexcart-helm
```

=========================


Excellent. ✅ **Payment Service is now completely healthy.**

Current Helm namespace:

```text
nexc art-helm
```

All **11 Pods are Running and Ready**:

```text
api-gateway             1/1 Running ✅
frontend                1/1 Running ✅
mongodb                 1/1 Running ✅
mysql                   1/1 Running ✅
notification-service    1/1 Running ✅
order-service           1/1 Running ✅
payment-service         1/1 Running ✅
postgres                1/1 Running ✅
product-service         1/1 Running ✅
redis                   1/1 Running ✅
user-service            1/1 Running ✅
```

The Payment Service is also successfully answering:

```text
GET /health → 200 OK
```

So the issue is resolved.

## Helm Phase — Current Status

We've now demonstrated:

```text
Helm Chart
   ↓
helm lint              ✅
   ↓
helm template          ✅
   ↓
11 Deployments         ✅
11 Services            ✅
4 PVCs                 ✅
ConfigMap              ✅
Secret                 ✅
Ingress template       ✅
   ↓
helm install           ✅
   ↓
Pod troubleshooting    ✅
   ↓
helm upgrade           ✅
   ↓
All services healthy   ✅
```

### One thing still important for Helm interviews

We should now demonstrate:

**1. Helm upgrade**

Change a harmless value such as a replica count or image tag, then:

```bash
helm upgrade nexcart-helm . -n nexcart-helm
```

**2. Helm history**

```bash
helm history nexcart-helm -n nexcart-helm
```

**3. Helm rollback**

```bash
helm rollback nexcart-helm 1 -n nexcart-helm
```

**4. Verify**

```bash
helm list -n nexcart-helm
kubectl get pods -n nexcart-helm
```

Then we'll have a proper **Helm upgrade/rollback scenario**, which is much more valuable for your DevOps interview than just `helm install`.

### After Helm

Once upgrade + rollback are verified, we'll move to:

**Phase 7 — Security**

```text
SonarQube
Gitleaks
OWASP Dependency Check
Trivy
OWASP ZAP
Nexus Repository
Fortify
```

Then:

```text
Phase 8 → Observability
Phase 9 → Terraform
Phase 10 → Azure AKS
Phase 11 → Key Vault + Identity
Phase 12 → Production GitLab CI/CD
Phase 13 → Argo CD / GitOps
```

**Next immediate step: Helm upgrade → history → rollback.**


=========================================

Yes. We’ll complete the **Helm upgrade → history → rollback** workflow safely.

One important point: your **revision 1 had the old Payment Service `1.0` issue**, while the current release with Payment `1.1` is healthy. So we should **not rollback directly to revision 1**.

## Step 1 — Check current Helm history

Run:

```bash
helm history nexcart-helm -n nexcart-helm
```

You should see something similar to:

```text
REVISION    STATUS
1           superseded
2           deployed
```

If revision `2` is your current healthy release, we'll create **revision 3** with a harmless change and then rollback to revision 2.

---

# Step 2 — Create a harmless Helm change

Open:

```text
helm/nexcart/values.yaml
```

Add this at the bottom:

```yaml
releaseNote: "helm-upgrade-test-1"
```

So the end of your file becomes:

```yaml
ingress:
  enabled: false
  className: nginx

releaseNote: "helm-upgrade-test-1"
```

Now open:

```text
helm/nexcart/templates/api-gateway.yaml
```

Find the Deployment metadata:

```yaml
metadata:
  name: api-gateway
```

Change it to:

```yaml
metadata:
  name: api-gateway
  annotations:
    nexcart.devops/release-note: "{{ .Values.releaseNote }}"
```

So this is only a **Deployment annotation**. It doesn't change application behavior.

---

# Step 3 — Validate Helm chart

From:

```bash
cd /home/devops/nexcart/helm/nexcart
```

Run:

```bash
helm lint .
```

Expected:

```text
1 chart(s) linted, 0 chart(s) failed
```

Then:

```bash
helm template nexcart-helm . > rendered.yaml
```

Verify the annotation:

```bash
grep -A3 "release-note" rendered.yaml
```

You should see:

```yaml
nexc art.devops/release-note: "helm-upgrade-test-1"
```

Depending on the exact output formatting, the important part is:

```text
helm-upgrade-test-1
```

---

# Step 4 — Helm Upgrade

Now perform the actual upgrade:

```bash
helm upgrade nexcart-helm . -n nexcart-helm
```

Expected:

```text
Release "nexc art-helm" has been upgraded. Happy Helming!
NAME: nexc art-helm
NAMESPACE: nexc art-helm
STATUS: deployed
REVISION: 3
```

Your revision should now become **3**.

Check:

```bash
helm list -n nexcart-helm
```

Expected:

```text
NAME            NAMESPACE       REVISION    STATUS
nexc art-helm   nexc art-helm   3           deployed
```

---

# Step 5 — Check Helm History

Run:

```bash
helm history nexcart-helm -n nexcart-helm
```

Expected conceptually:

```text
REVISION    STATUS
1           superseded
2           superseded
3           deployed
```

This is important for the interview.

You can explain:

> "Helm maintains release history for every install and upgrade. Each successful upgrade creates a new revision, which allows us to rollback to a previous known-good release."

---

# Step 6 — Verify application before rollback

Make sure everything is healthy:

```bash
kubectl get pods -n nexcart-helm
```

You should have:

```text
api-gateway             1/1 Running
frontend                1/1 Running
mongodb                 1/1 Running
mysql                   1/1 Running
notification-service    1/1 Running
order-service           1/1 Running
payment-service         1/1 Running
postgres                1/1 Running
product-service         1/1 Running
redis                   1/1 Running
user-service            1/1 Running
```

Also verify the important Payment Service:

```bash
kubectl logs -n nexcart-helm deployment/payment-service --tail=10
```

You should see successful health checks such as:

```text
GET /health HTTP/1.1" 200 OK
```

---

# Step 7 — Rollback to revision 2

Now we intentionally rollback the harmless revision 3.

```bash
helm rollback nexcart-helm 2 -n nexcart-helm
```

Expected:

```text
Rollback was a success! Happy Helming!
```

**Important:** Helm will create a **new revision**, rather than deleting history.

So history will become approximately:

```text
REVISION    STATUS
1           superseded
2           superseded
3           superseded
4           deployed
```

Revision 4 represents the rollback operation, with the configuration restored from revision 2.

---

# Step 8 — Verify rollback

Run:

```bash
helm history nexcart-helm -n nexcart-helm
```

Then:

```bash
helm list -n nexcart-helm
```

And:

```bash
kubectl get pods -n nexcart-helm
```

All pods should return to:

```text
1/1 Running
```

Especially:

```bash
kubectl get pod -n nexcart-helm -l app=payment-service
```

Then:

```bash
kubectl logs -n nexcart-helm deployment/payment-service --tail=10
```

Confirm:

```text
200 OK
```

---

## What we have demonstrated

```text
Helm Install
     │
     ▼
Revision 1
     │
     ▼
Payment fix
     │
     ▼
Revision 2  ← Known good
     │
     ▼
Harmless Helm Upgrade
     │
     ▼
Revision 3
     │
     ▼
helm rollback → Revision 2
     │
     ▼
Revision 4  ← Restored known-good configuration
```

### Interview explanation

> "In NexCart, I use Helm to package and manage Kubernetes deployments. Every Helm upgrade creates a new release revision. Before making changes, I validate the chart using `helm lint` and `helm template`. If an upgrade introduces an issue, I use `helm history` to identify the last known-good revision and `helm rollback` to restore it. Helm preserves the release history, so the rollback itself creates a new revision."

**Start with Step 1 only for now:**

```bash
helm history nexcart-helm -n nexcart-helm
```

Paste the output here. Then we'll use your **actual revision numbers** rather than assuming them.

==============================

Perfect. This history is clear.

Your revisions are:

| Revision | Status       | Meaning                                                     |
| -------: | ------------ | ----------------------------------------------------------- |
|        1 | superseded   | Initial Helm install — Payment `1.0` issue                  |
|        2 | superseded   | **Last known-good release** — Payment `1.1` fix             |
|        3 | failed       | Upgrade failed because of incorrect `annotations` placement |
|        4 | **deployed** | Current successful upgrade                                  |

So **revision 2 is the rollback target**.

### Step 1 — Rollback to revision 2

Run:

```bash
helm rollback nexcart-helm 2 -n nexcart-helm
```

Expected:

```text
Rollback was a success! Happy Helming!
```

It should create a **new revision**, most likely revision 5.

### Step 2 — Check history

```bash
helm history nexcart-helm -n nexcart-helm
```

You should see approximately:

```text
1   superseded
2   superseded
3   failed
4   superseded
5   deployed
```

Notice an important Helm concept:

> Rollback does **not** delete revision 4. Helm creates a new revision containing the configuration from revision 2.

### Step 3 — Verify workloads

```bash
kubectl get pods -n nexcart-helm
```

All NexCart pods should ideally be:

```text
1/1 Running
```

Especially verify Payment:

```bash
kubectl get pod -n nexcart-helm -l app=payment-service
```

and:

```bash
kubectl logs -n nexcart-helm deployment/payment-service --tail=10
```

You should see successful:

```text
GET /health ... 200 OK
```

### Step 4 — Verify Helm release

```bash
helm list -n nexcart-helm
```

Expected:

```text
STATUS    deployed
REVISION  5
```

This completes the important Helm lifecycle:

```text
helm install
      ↓
revision 1
      ↓
helm upgrade
      ↓
revision 2
      ↓
failed upgrade
      ↓
revision 3 = failed
      ↓
successful upgrade
      ↓
revision 4
      ↓
helm rollback revision 2
      ↓
revision 5 = restored known-good state
```

**Run only this now:**

```bash
helm rollback nexcart-helm 2 -n nexcart-helm
```

Then paste the output.

========================

"In my NexCart project, I use Helm for Kubernetes package and release management. Helm maintains release revisions, which gives us versioning and rollback capability. During one upgrade, revision 3 failed because of an invalid Kubernetes Deployment structure. I corrected the Helm template and successfully upgraded to revision 4. I then demonstrated rollback by reverting to revision 2, which was our previous known-good release. Helm created revision 5 for the rollback, and I verified that all 11 workloads were running and the Payment Service health endpoint returned HTTP 200."

==========================

Excellent. **Helm upgrade and rollback are now successfully completed.** ✅

Your final state is exactly what we wanted:

```text
Revision 5 → deployed
Rollback to revision 2
```

And the workloads are healthy:

```text
11/11 Pods → 1/1 Running
```

Payment Service is also healthy:

```text
GET /health → 200 OK
```

### What happened

Your Helm history now demonstrates a realistic production scenario:

```text
Revision 1  → Initial install
     ↓
Revision 2  → Payment Service fix / known-good
     ↓
Revision 3  → Failed upgrade
     ↓
Revision 4  → Successful upgrade
     ↓
Revision 5  → Rollback to revision 2
```

Notice that **revision 3 remains in history even though it failed**, and rollback didn't delete revisions 3 or 4. Helm created **revision 5** containing the configuration from revision 2.

### Interview explanation

You can explain it like this:

> "In my NexCart project, I use Helm for Kubernetes package and release management. Helm maintains release revisions, which gives us versioning and rollback capability. During one upgrade, revision 3 failed because of an invalid Kubernetes Deployment structure. I corrected the Helm template and successfully upgraded to revision 4. I then demonstrated rollback by reverting to revision 2, which was our previous known-good release. Helm created revision 5 for the rollback, and I verified that all 11 workloads were running and the Payment Service health endpoint returned HTTP 200."

### Phase 6 status

**Helm core workflow: COMPLETE ✅**

Covered:

* Helm Chart
* `Chart.yaml`
* `values.yaml`
* Helm templates
* ConfigMap/Secret templating
* Kubernetes Deployments
* Services
* PVCs
* Ingress templating
* `helm lint`
* `helm template`
* `helm install`
* `helm upgrade`
* `helm history`
* Failed release troubleshooting
* `helm rollback`
* Release revision management
* Post-rollback verification

**Next major phase: Phase 7 — Security**

We'll move into:

```text
NexCart
  │
  ├── SonarQube / SAST
  ├── OWASP Dependency-Check
  ├── Gitleaks
  ├── Trivy
  ├── OWASP ZAP
  ├── Nexus Repository
  └── Fortify (enterprise/optional)
```

And importantly, we'll build these into the **DevOps pipeline**, rather than spending more time on application features.
