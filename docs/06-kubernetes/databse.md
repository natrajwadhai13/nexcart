Exactly right. ✅ **Step 5.6 is complete.**

The warning is harmless because `nexc​​art` was originally created with `kubectl create namespace` and then changed to declarative management with `kubectl apply`. Kubernetes automatically added the missing annotation.

Current state:

```text
NexCart Namespace
└── nexcart
    ├── Pods          0
    ├── Services      0
    └── Deployments   0
```

## Step 5.7 — Database Layer

Now we'll deploy the four databases required by NexCart:

```text
PostgreSQL → User Service
PostgreSQL → Order Service
MySQL      → Product Service
MongoDB    → Payment Service
Redis      → Notification Service
```

For the **local kind lab**, we'll keep this simple and use Kubernetes `Deployment + Service + PVC`. Later, when we move to AKS, we can discuss whether to use managed databases or keep them inside AKS.

### First: one important kind requirement

Your Docker images currently exist on **Windows Docker Desktop**, but your Kubernetes cluster is running inside the Ubuntu VM.

Therefore, the kind cluster **cannot automatically see those Windows images**.

We'll handle that after the database layer by either:

* building/loading the images into the Ubuntu kind nodes, or
* using a registry.

For local practice, we'll use the simpler **kind image loading** approach.

---

### Step 5.7.1 — Create database directory

In Windows VS Code:

```text
kubernetes/
└── databases/
    ├── postgres.yaml
    ├── mysql.yaml
    ├── mongodb.yaml
    └── redis.yaml
```

We'll do **PostgreSQL first**, verify it, then add the others.

Create:

```text
kubernetes/databases/postgres.yaml
```

with:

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
          image: postgres:17
          ports:
            - containerPort: 5432
          env:
            - name: POSTGRES_USER
              value: nexcart
            - name: POSTGRES_PASSWORD
              value: nexcart123
            - name: POSTGRES_DB
              value: nexcart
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

### Apply it

On Ubuntu:

```bash
cd /home/devops/nexcart
kubectl apply -f kubernetes/databases/postgres.yaml
```

Then:

```bash
kubectl get pods
kubectl get svc
kubectl get pvc
```

We want to see PostgreSQL reach:

```text
postgres-xxxxx   1/1   Running
```

and:

```text
postgres   ClusterIP   ...   5432/TCP
```

### Don't create MySQL/MongoDB/Redis yet

Let's first make sure PostgreSQL works correctly in Kubernetes.

Send me the output of:

```bash
kubectl get pods
kubectl get svc
kubectl get pvc
```

Then we'll continue with MySQL.

==================================

Pod          → Running ✅
Ready        → True ✅
Service      → postgres:5432 ✅
PVC          → Bound, 1Gi ✅
Storage      → standard StorageClass ✅
Database     → nexcart ✅
User         → nexcart ✅
Timezone     → UTC ✅

========================================

Perfect. ✅ **PostgreSQL is fully working in Kubernetes.**

Your output confirms all important pieces:

```text
Pod          → Running ✅
Ready        → True ✅
Service      → postgres:5432 ✅
PVC          → Bound, 1Gi ✅
Storage      → standard StorageClass ✅
Database     → nexcart ✅
User         → nexcart ✅
Timezone     → UTC ✅
```

The `Events` section is also clean:

```text
Successfully pulled image
Created container
Started container
```

So there is **no Kubernetes issue here**.

## Step 5.7.1 — PostgreSQL DONE

One useful observation for your interview:

> I deployed PostgreSQL using a Kubernetes Deployment, exposed it internally using a ClusterIP Service, and persisted the database data using a PersistentVolumeClaim. The PostgreSQL container initializes the database with UTC timezone.

---

# Step 5.7.2 — Deploy MySQL

Now create this file in your Windows VS Code:

```text
kubernetes/databases/mysql.yaml
```

Use:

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
          image: mysql:8.4
          ports:
            - containerPort: 3306
          env:
            - name: MYSQL_ROOT_PASSWORD
              value: nexcart123
            - name: MYSQL_DATABASE
              value: nexcart
            - name: MYSQL_USER
              value: nexcart
            - name: MYSQL_PASSWORD
              value: nexcart123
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

Then on Ubuntu:

```bash
cd /home/devops/nexcart
kubectl apply -f kubernetes/databases/mysql.yaml
```

Check:

```bash
kubectl get pods
kubectl get svc
kubectl get pvc
```

We want:

```text
mysql-xxxxx       1/1   Running
postgres-xxxxx    1/1   Running
```

and:

```text
mysql       ClusterIP    ...    3306/TCP
postgres    ClusterIP    ...    5432/TCP
```

### Important

Notice the application will **not** use:

```text
localhost:3307
```

inside Kubernetes.

Later Product Service will connect using the Kubernetes DNS/service name:

```text
mysql:3306
```

Similarly:

```text
user-service → postgres:5432
order-service → postgres:5432
payment-service → mongodb:27017
notification-service → redis:6379
```

This is one of the key differences between our **local Docker environment** and **Kubernetes service discovery**.

For now, deploy only **MySQL** and send me:

```bash
kubectl get pods
kubectl get svc
kubectl get pvc
```

Then we'll deploy MongoDB and Redis.

=====================================

Yes 👍, time बचाने के लिए **MongoDB + Redis दोनों साथ में** deploy करते हैं.

Create these two files in VS Code:

### `kubernetes/databases/mongodb.yaml`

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
          image: mongo:8
          ports:
            - containerPort: 27017
          env:
            - name: MONGO_INITDB_ROOT_USERNAME
              value: nexcart
            - name: MONGO_INITDB_ROOT_PASSWORD
              value: nexcart123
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

### `kubernetes/databases/redis.yaml`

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
          image: redis:7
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

### Apply all three databases together

Since you already have PostgreSQL and are creating MySQL too:

```bash
cd /home/devops/nexcart

kubectl apply -f kubernetes/databases/postgres.yaml
kubectl apply -f kubernetes/databases/mysql.yaml
kubectl apply -f kubernetes/databases/mongodb.yaml
kubectl apply -f kubernetes/databases/redis.yaml
```

Then check everything together:

```bash
kubectl get pods
kubectl get svc
kubectl get pvc
```

You should eventually have:

```text
postgres    Running
mysql       Running
mongodb     Running
redis       Running
```

and:

```text
postgres    5432
mysql       3306
mongodb     27017
redis       6379
```

**Don't worry if one initially shows `ContainerCreating`**—database images may take some time to download.

Send me the output of:

```bash
kubectl get pods
kubectl get svc
kubectl get pvc
```

Then we'll move directly to **backend services**, where the interesting Kubernetes work starts.


=============================

Kubernetes concepts already practiced

You've now practically covered:

Namespace
Deployment
Service
ClusterIP
PersistentVolumeClaim
StorageClass
Labels/selectors
Container environment variables
Volume mounts
Kubernetes DNS/service discover

