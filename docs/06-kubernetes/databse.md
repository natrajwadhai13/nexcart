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
