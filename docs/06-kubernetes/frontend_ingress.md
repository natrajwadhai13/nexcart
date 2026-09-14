Yes, continue from where we stopped. 👍

# Step 5.10 — Frontend Deployment + Ingress

First, start your Ubuntu VM and verify the cluster:

```bash
kubectl get nodes
kubectl get pods
```

If all previous pods are running, continue.

## 5.10.1 — Frontend Deployment

Create:

```text
kubernetes/frontend/frontend.yaml
```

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
          image: nexcart/frontend:1.0
          imagePullPolicy: IfNotPresent
          ports:
            - containerPort: 80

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

Apply:

```bash
kubectl apply -f kubernetes/frontend/frontend.yaml
```

Check:

```bash
kubectl get pods
kubectl get svc
```

You should see:

```text
frontend-xxxxx   1/1   Running
```

and:

```text
frontend   ClusterIP   ...   80/TCP
```

---

# Step 5.10.2 — Install Ingress Controller

For kind, we'll use the **NGINX Ingress Controller**.

Apply:

```bash
kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/controller-v1.13.3/deploy/static/provider/kind/deploy.yaml
```

Then check:

```bash
kubectl get pods -n ingress-nginx
```

Wait until the controller becomes:

```text
ingress-nginx-controller   1/1   Running
```

---

# Step 5.10.3 — Create Ingress

Create:

```text
kubernetes/ingress/nexcart-ingress.yaml
```

```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: nexcart-ingress
spec:
  ingressClassName: nginx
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
```

Apply:

```bash
kubectl apply -f kubernetes/ingress/nexcart-ingress.yaml
```

Verify:

```bash
kubectl get ingress
```

---

## One important point about your kind VM

Because your kind cluster is running **inside Ubuntu**, and Ubuntu itself is a VMware VM, accessing it from Windows requires exposing the Ingress port from the kind node/VM.

Before we configure that, let's first verify that the frontend and Ingress controller are healthy.

Run these:

```bash
kubectl get pods
kubectl get svc
kubectl get pods -n ingress-nginx
kubectl get ingress
```

Send me the output.

Then I'll give you the **exact Windows → VMware Ubuntu → kind → NGINX Ingress access method**, so you can open NexCart in your Windows browser.

================================

Perfect. ✅ **Step 5.10 is healthy.** All NexCart workloads are running, and NGINX Ingress is also `1/1 Running`.

The `RESTARTS` values are not a current failure—pods are currently `READY 1/1` and `Running`. We can investigate those later during troubleshooting.

Now we need to make the application accessible from your **Windows browser**.

### First test Ingress inside the Ubuntu VM

Run:

```bash
curl -I http://localhost
```

Then:

```bash
curl http://localhost
```

And test the API route:

```bash
curl http://localhost/api/users
```

If the frontend is returned, you'll see HTML from Nginx.

If `/api/users` returns your user-service response, then the routing is working:

```text
Windows Browser
      ↓
Ubuntu VM
      ↓
NGINX Ingress
   ┌──┴──────────┐
   ↓             ↓
Frontend      API Gateway
                  ↓
             User Service
                  ↓
              PostgreSQL
```

### One important issue to check

Your Ingress currently shows:

```text
ADDRESS: localhost
```

That's because the kind Ingress setup is designed around the kind node's localhost port mapping.

So **don't try `http://192.168.16.131` yet**.

Run these three commands first:

```bash
curl -I http://localhost
curl http://localhost
curl http://localhost/api/users
```

Send me their output. Then I'll give you the cleanest way to access **NexCart from your Windows browser** without changing the cluster unnecessarily.
============================================

Good — this output reveals an important issue. The **Ingress itself is not what is returning the 404**.

`curl http://localhost` is returning:

```text
Welcome to My Practice Project
```

That means port 80 on the Ubuntu VM is currently being served by **Ubuntu's own Nginx**, not the kind Ingress controller.

So our request path is currently:

```text
curl localhost:80
      ↓
Ubuntu Nginx
      ↓
Practice Project
```

not:

```text
curl localhost:80
      ↓
Kind NGINX Ingress
      ↓
NexCart Frontend
```

And `/api/users` therefore gets a 404 from Ubuntu Nginx.

## Let's verify the actual kind Ingress port

Run these commands:

```bash
kubectl get ingress
```

```bash
kubectl get svc -n ingress-nginx
```

And most importantly:

```bash
docker port nexcart-control-plane
```

Also check Ubuntu's Nginx:

```bash
sudo ss -lntp | grep ':80'
```

### Don't stop Ubuntu Nginx yet

It may be part of your Linux/web-server practice, and we don't need to remove or modify it.

Once you send those outputs, I'll give you the exact port mapping so you can access NexCart from Windows without disturbing your existing Ubuntu Nginx.


=================================

Bilkul. 👍 Aaj ke **Phase 5 – Kubernetes** ka notes project ke `docs/06-kubernetes/` ke liye bana dete hain. Isme sirf theory nahi, **exact commands, YAML concepts, architecture, troubleshooting aur aaj ka actual implementation** rahega.

# `docs/06-kubernetes/kubernetes.md`

````markdown
# NexCart – Kubernetes

## 1. Objective

Deploy the NexCart application on a local Kubernetes cluster using kind.

The goal is to practice:

- Kubernetes Cluster
- Namespace
- Pods
- Deployments
- Services
- ClusterIP
- PersistentVolumeClaim (PVC)
- StorageClass
- Environment Variables
- Kubernetes DNS / Service Discovery
- NGINX Ingress
- Frontend and Backend deployment
- Local Kubernetes troubleshooting

---

# 2. Local Kubernetes Environment

## VM

OS:
Ubuntu 24.04.4 LTS

Hostname:
k8s-master

Resources:
- CPU: 12
- RAM: 3.8 GiB
- Disk: approximately 98 GiB

## Container Runtime

containerd:
2.2.1

Docker:
29.2.1

## Kubernetes Tools

kubectl:
v1.36.3

kind:
v0.30.0

Helm:
v4.2.4

---

# 3. Kubernetes Cluster

A local Kubernetes cluster was created using kind.

Command:

```bash
kind create cluster --name nexcart
````

Verify:

```bash
kind get clusters
```

Expected:

```text
nexc​​art
```

Verify nodes:

```bash
kubectl get nodes
```

Expected:

```text
nexc​​art-control-plane   Ready   control-plane
```

Check cluster information:

```bash
kubectl cluster-info
```

Check all pods:

```bash
kubectl get pods -A
```

---

# 4. Kubernetes Namespace

NexCart workloads are deployed inside a dedicated namespace.

Create namespace:

```bash
kubectl create namespace nexcart
```

Set it as the current namespace:

```bash
kubectl config set-context --current --namespace=nexcart
```

Verify:

```bash
kubectl get namespace nexcart
```

Verify current namespace:

```bash
kubectl config view --minify --output 'jsonpath={..namespace}'
```

Expected:

```text
nexcart
```

---

# 5. Namespace Manifest

File:

```text
kubernetes/namespace.yaml
```

Content:

```yaml
apiVersion: v1
kind: Namespace
metadata:
  name: nexcart
```

Apply:

```bash
kubectl apply -f kubernetes/namespace.yaml
```

Verify:

```bash
kubectl get namespace nexcart
```

Note:

The namespace was initially created using:

```bash
kubectl create namespace nexcart
```

Later the same resource was managed declaratively using:

```bash
kubectl apply -f kubernetes/namespace.yaml
```

This generated a warning about the
`kubectl.kubernetes.io/last-applied-configuration`
annotation.

The warning was harmless because kubectl automatically patched the annotation.

---

# 6. NexCart Kubernetes Architecture

The local Kubernetes architecture:

```text
                    Windows Browser
                          |
                          |
                    NGINX Ingress
                          |
                    +-----+------+
                    |            |
                    v            v
                Frontend     API Gateway
                                |
              +-----------------+----------------+
              |          |          |             |
              v          v          v             v
         User Service Product   Order Service   Other APIs
              |       Service        |
              |          |           |
              v          v           v
          PostgreSQL   MySQL      PostgreSQL

         Payment Service ------> MongoDB

         Notification Service -> Redis
```

---

# 7. Database Layer

The NexCart application uses four database technologies.

## Database Mapping

| Service              | Database   | Kubernetes Service | Port  |
| -------------------- | ---------- | ------------------ | ----- |
| User Service         | PostgreSQL | postgres           | 5432  |
| Order Service        | PostgreSQL | postgres           | 5432  |
| Product Service      | MySQL      | mysql              | 3306  |
| Payment Service      | MongoDB    | mongodb            | 27017 |
| Notification Service | Redis      | redis              | 6379  |

---

# 8. PostgreSQL

File:

```text
kubernetes/databases/postgres.yaml
```

Resources created:

```text
PersistentVolumeClaim
Deployment
Service
```

PostgreSQL configuration:

```text
Database: nexcart
Username: nexcart
Password: nexcart123
Port: 5432
```

Apply:

```bash
kubectl apply -f kubernetes/databases/postgres.yaml
```

Verify:

```bash
kubectl get pods
kubectl get svc
kubectl get pvc
```

PostgreSQL was successfully verified:

```text
postgres Pod       → Running
postgres Service   → 5432
postgres PVC       → Bound
```

PostgreSQL logs confirmed:

```text
database system is ready to accept connections
```

The PostgreSQL container also initialized using UTC:

```text
default time zone ... Etc/UTC
```

---

# 9. MySQL

File:

```text
kubernetes/databases/mysql.yaml
```

Configuration:

```text
Database: nexcart
Username: nexcart
Password: nexcart123
Container Port: 3306
```

Resources:

```text
PersistentVolumeClaim
Deployment
Service
```

Service:

```text
mysql:3306
```

---

# 10. MongoDB

File:

```text
kubernetes/databases/mongodb.yaml
```

Configuration:

```text
Username: nexcart
Password: nexcart123
Port: 27017
```

MongoDB Service:

```text
mongodb:27017
```

MongoDB connection used by Payment Service:

```text
mongodb://nexcart:nexcart123@mongodb:27017/?authSource=admin
```

---

# 11. Redis

File:

```text
kubernetes/databases/redis.yaml
```

Redis:

```text
Port: 6379
```

Redis Service:

```text
redis:6379
```

Redis is used by Notification Service.

---

# 12. PersistentVolumeClaim

Each database was configured with a PVC.

Example:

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
```

Verify:

```bash
kubectl get pvc
```

Expected:

```text
postgres-pvc   Bound   1Gi
mysql-pvc      Bound   1Gi
mongodb-pvc    Bound   1Gi
redis-pvc      Bound   1Gi
```

The local kind cluster automatically used the
`standard` StorageClass.

---

# 13. Database Final Verification

Command:

```bash
kubectl get pods
```

Result:

```text
mongodb     1/1 Running
mysql       1/1 Running
postgres    1/1 Running
redis       1/1 Running
```

Services:

```bash
kubectl get svc
```

Result:

```text
mongodb     ClusterIP   27017
mysql       ClusterIP   3306
postgres    ClusterIP   5432
redis       ClusterIP   6379
```

PVCs:

```bash
kubectl get pvc
```

All database PVCs were:

```text
Bound
```

---

# 14. Docker Images for Kubernetes

The seven NexCart application images were built locally.

Images:

```text
nexcart/user-service:1.0
nexcart/order-service:1.0
nexcart/product-service:1.0
nexcart/payment-service:1.0
nexcart/notification-service:1.0
nexcart/api-gateway:1.0
nexcart/frontend:1.0
```

Initially the images were built on Windows Docker Desktop.

For the Kubernetes lab, the application images were built directly on the Ubuntu VM.

This avoided:

```text
docker save
scp
docker load
```

The images were then loaded into the kind cluster.

---

# 15. Loading Images into kind

A script was used:

```text
kind_load_docker.sh
```

The script loaded:

```text
nexcart/user-service:1.0
nexcart/order-service:1.0
nexcart/product-service:1.0
nexcart/payment-service:1.0
nexcart/notification-service:1.0
nexcart/api-gateway:1.0
nexcart/frontend:1.0
```

The output confirmed that every image was loaded into:

```text
nexcart-control-plane
```

Verify images:

```bash
docker images | grep nexcart
```

---

# 16. Important: Docker Compose vs Kubernetes Networking

This was an important concept during the implementation.

Docker Compose used host port mappings.

Example:

```yaml
postgres:
  ports:
    - "5432:5432"
```

MySQL:

```yaml
mysql:
  ports:
    - "3307:3306"
```

This means:

```text
Host Port : Container Port
5432      : 5432
3307      : 3306
```

For an application running directly on the host:

```text
localhost:5432
localhost:3307
```

can be used.

---

# 17. Kubernetes Service Discovery

In Kubernetes, application Pods should not use localhost to communicate with another Pod.

For example:

Incorrect:

```text
localhost:5432
```

Correct:

```text
postgres:5432
```

Why?

Because:

```text
localhost
```

inside a Pod means the current Pod itself.

PostgreSQL is running in a different Pod.

Kubernetes provides a Service:

```text
postgres
```

Therefore:

```text
User Service Pod
       |
       v
postgres:5432
       |
       v
PostgreSQL Pod
```

Similarly:

```text
Product Service
       |
       v
mysql:3306
```

```text
Payment Service
       |
       v
mongodb:27017
```

```text
Notification Service
       |
       v
redis:6379
```

---

# 18. Backend Services

Six backend services were deployed.

```text
kubernetes/backend/
├── user-service.yaml
├── product-service.yaml
├── order-service.yaml
├── payment-service.yaml
├── notification-service.yaml
└── api-gateway.yaml
```

Each backend contains:

```text
Deployment
Service
```

---

# 19. User Service

Image:

```text
nexcart/user-service:1.0
```

Port:

```text
8081
```

Database:

```text
postgres:5432
```

Environment variables:

```text
SPRING_DATASOURCE_URL
SPRING_DATASOURCE_USERNAME
SPRING_DATASOURCE_PASSWORD
JAVA_TOOL_OPTIONS
```

UTC was configured:

```text
-Duser.timezone=UTC
```

Service:

```text
user-service:8081
```

---

# 20. Product Service

Image:

```text
nexcart/product-service:1.0
```

Port:

```text
8082
```

Database:

```text
mysql:3306
```

Environment variables:

```text
DB_HOST=mysql
DB_PORT=3306
DB_USER=nexcart
DB_PASSWORD=nexcart123
DB_NAME=nexcart
```

Service:

```text
product-service:8082
```

---

# 21. Order Service

Image:

```text
nexcart/order-service:1.0
```

Port:

```text
8083
```

Database:

```text
postgres:5432
```

Service:

```text
order-service:8083
```

UTC:

```text
-Duser.timezone=UTC
```

---

# 22. Payment Service

Image:

```text
nexcart/payment-service:1.0
```

Port:

```text
8084
```

MongoDB:

```text
mongodb:27017
```

Service:

```text
payment-service:8084
```

---

# 23. Notification Service

Image:

```text
nexcart/notification-service:1.0
```

Port:

```text
8085
```

Redis:

```text
redis:6379
```

Service:

```text
notification-service:8085
```

---

# 24. API Gateway

Image:

```text
nexcart/api-gateway:1.0
```

Port:

```text
8080
```

The API Gateway was configured to communicate with the User Service using Kubernetes DNS:

```text
http://user-service:8081
```

Environment variable:

```text
USER_SERVICE_URL=http://user-service:8081
```

Service:

```text
api-gateway:8080
```

---

# 25. Deploying Backend Services

All backend manifests can be deployed together:

```bash
kubectl apply -f kubernetes/backend/
```

Verify:

```bash
kubectl get deployments
kubectl get pods
kubectl get svc
```

All six backend services reached:

```text
1/1 Running
```

---

# 26. Frontend Deployment

File:

```text
kubernetes/frontend/frontend.yaml
```

Frontend image:

```text
nexcart/frontend:1.0
```

Container port:

```text
80
```

Frontend Service:

```text
frontend:80
```

Apply:

```bash
kubectl apply -f kubernetes/frontend/frontend.yaml
```

Verify:

```bash
kubectl get pods
kubectl get svc
```

Frontend Pod:

```text
1/1 Running
```

---

# 27. NGINX Ingress Controller

NGINX Ingress Controller was installed for the kind cluster.

Command:

```bash
kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/controller-v1.13.3/deploy/static/provider/kind/deploy.yaml
```

Verify:

```bash
kubectl get pods -n ingress-nginx
```

Expected:

```text
ingress-nginx-controller   1/1   Running
```

---

# 28. NexCart Ingress

File:

```text
kubernetes/ingress/nexcart-ingress.yaml
```

Ingress routes:

```text
/            → frontend:80

/api/users   → api-gateway:8080
```

Manifest:

```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: nexcart-ingress
spec:
  ingressClassName: nginx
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
```

Apply:

```bash
kubectl apply -f kubernetes/ingress/nexcart-ingress.yaml
```

Verify:

```bash
kubectl get ingress
```

---

# 29. Ingress Troubleshooting

Initially:

```bash
curl http://localhost
```

returned:

```text
Welcome to My Practice Project
```

This was not the Kubernetes frontend.

The reason was that Ubuntu's own NGINX was already listening on:

```text
0.0.0.0:80
```

Check:

```bash
sudo ss -lntp | grep ':80'
```

Output confirmed:

```text
nginx
0.0.0.0:80
```

Therefore:

```text
localhost:80
      |
      v
Ubuntu NGINX
```

instead of:

```text
localhost:80
      |
      v
Kubernetes Ingress
```

Ubuntu NGINX was kept running because it is also part of the Linux/web-server practice environment.

---

# 30. Kubernetes Ingress Service

Check:

```bash
kubectl get svc -n ingress-nginx
```

The Ingress Controller exposed:

```text
80:31821
443:30345
```

The NodePort was available inside the kind/Kubernetes networking environment.

---

# 31. Local Port Forward

For temporary external access, port-forwarding was used:

```bash
kubectl port-forward \
  -n ingress-nginx \
  svc/ingress-nginx-controller \
  8088:80 \
  --address=0.0.0.0
```

Output:

```text
Forwarding from 0.0.0.0:8088 -> 80
```

Windows browser access:

```text
http://192.168.16.131:8088
```

This successfully reached the Kubernetes frontend.

Important:

`kubectl port-forward` is temporary.

If the terminal running port-forward is closed, the access stops.

This is acceptable for local testing.

A permanent access method will be configured later.

---

# 32. Final Local Kubernetes Architecture

```text
Windows Browser
      |
      | :8088
      v
Ubuntu VM
      |
      v
kubectl port-forward
      |
      v
NGINX Ingress Controller
      |
      +----------------------+
      |                      |
      v                      v
Frontend                 API Gateway
:80                       :8080
                            |
             +--------------+-------------+
             |              |             |
             v              v             v
        User Service   Product Service  Order Service
           :8081           :8082           :8083
             |                |               |
             v                v               v
         PostgreSQL         MySQL          PostgreSQL

         Payment Service :8084
                 |
                 v
              MongoDB

      Notification Service :8085
                 |
                 v
               Redis
```

---

# 33. Useful Kubernetes Commands

## Cluster

```bash
kubectl get nodes
kubectl cluster-info
kubectl get pods -A
```

## Namespace

```bash
kubectl get namespaces
kubectl get pods -n nexcart
```

## Pods

```bash
kubectl get pods
kubectl describe pod <pod-name>
kubectl logs <pod-name>
kubectl logs -f <pod-name>
```

## Deployments

```bash
kubectl get deployments
kubectl describe deployment <deployment-name>
```

## Services

```bash
kubectl get svc
kubectl describe svc <service-name>
```

## PVC

```bash
kubectl get pvc
kubectl describe pvc <pvc-name>
```

## Ingress

```bash
kubectl get ingress
kubectl describe ingress nexcart-ingress
```

## Apply

```bash
kubectl apply -f <file>.yaml
```

Apply directory:

```bash
kubectl apply -f kubernetes/backend/
```

## Delete a resource

```bash
kubectl delete -f <file>.yaml
```

Do not delete the entire kind cluster unless the cluster needs to be recreated.

---

# 34. Troubleshooting Method

When a Pod is not working:

```text
Problem
   ↓
kubectl get pods
   ↓
kubectl describe pod
   ↓
kubectl logs
   ↓
Check Service
   ↓
Check Endpoints
   ↓
Check Database
```

Useful commands:

```bash
kubectl get pods
kubectl describe pod <pod>
kubectl logs <pod>
kubectl get svc
kubectl get endpoints
```

For Ingress:

```bash
kubectl get ingress
kubectl get svc -n ingress-nginx
kubectl get pods -n ingress-nginx
kubectl logs -n ingress-nginx deployment/ingress-nginx-controller
```

---

# 35. Important Kubernetes Concepts Practiced

During this phase:

* Cluster
* Node
* Namespace
* Pod
* Deployment
* ReplicaSet
* Service
* ClusterIP
* NodePort
* Ingress
* Ingress Controller
* PersistentVolumeClaim
* StorageClass
* Labels
* Selectors
* Environment Variables
* Container Ports
* Kubernetes DNS
* Service Discovery
* Volume Mounts
* Configured database connectivity
* Container image management

---

# 36. Current Status

## Completed

```text
✅ Kubernetes tools installed
✅ kind installed
✅ Helm installed
✅ kind cluster created
✅ Kubernetes node Ready
✅ NexCart namespace
✅ PostgreSQL
✅ MySQL
✅ MongoDB
✅ Redis
✅ PVCs
✅ Backend services
✅ API Gateway
✅ Frontend
✅ NGINX Ingress
✅ Internal Kubernetes networking
✅ Database connectivity
✅ Windows browser access
```

## Next

```text
Step 5.11
ConfigMap + Kubernetes Secrets
```

The current YAML files contain credentials such as:

```text
nexcart123
```

For the next step, these credentials will be moved out of Deployment manifests into Kubernetes Secrets.

After that:

```text
ConfigMap
   ↓
Secrets
   ↓
Health Checks
   ↓
Resource Requests/Limits
   ↓
RBAC / ServiceAccount
   ↓
NetworkPolicy
   ↓
Helm
```

---

# 37. Important Production Note

The current Kubernetes database deployments are designed for the local learning environment.

For production Azure AKS, databases should be evaluated separately.

Possible production architecture:

```text
AKS
 |
 +-- Application Services
 |
 +-- Azure Database for PostgreSQL
 +-- Azure Database for MySQL
 +-- Azure Cosmos DB / MongoDB-compatible option
 +-- Azure Cache for Redis
```

For the local lab, databases inside Kubernetes are intentionally used to practice:

* Stateful workloads
* PVC
* Storage
* Service discovery
* Database connectivity
* Kubernetes troubleshooting

---

# 38. Phase 5 Checkpoint

Phase:

```text
Phase 5 – Kubernetes
```

Status:

```text
COMPLETED
```

Major achievement:

The complete NexCart multi-service application is now running inside a local Kubernetes cluster.

The application contains:

```text
7 Application Containers
4 Database Technologies
6 Backend Services
1 Frontend
1 API Gateway
1 Ingress Controller
Persistent Storage
Kubernetes Service Discovery
```

Next phase:

```text
ConfigMap + Secrets
```

````

### Recommended file location

Save it as:

```text
nexcart/
└── docs/
    └── 06-kubernetes/
        └── kubernetes.md
````

Then commit it:

```powershell
git add docs/06-kubernetes/kubernetes.md
git commit -m "Add Kubernetes implementation documentation"
git push origin develop
```

**Note:** Maine notes mein aaj ke actual implementation aur troubleshooting ko preserve kiya hai—especially `localhost` vs Kubernetes Service DNS, Ubuntu Nginx `:80` conflict, kind image loading, PVCs, Ingress aur `kubectl port-forward`. Ye baad mein interview explanation ke liye bhi useful rahega.


==============================

Yes — if you mean **allow your Windows laptop to access the Kubernetes services running on the Ubuntu VM**, we used the VM IP:

```text
192.168.16.131
```

For the current Ingress, run this on **Ubuntu**:

```bash
kubectl port-forward -n ingress-nginx svc/ingress-nginx-controller 8088:80 --address=0.0.0.0
```

Keep this terminal **running**.

Then from your Windows laptop/browser:

```text
http://192.168.16.131:8088
```

### If you mean "allow all ports/access" from laptop

For the Ubuntu firewall, check first:

```bash
sudo ufw status
```

If UFW is active and you want to allow access from your laptop/network:

```bash
sudo ufw allow from 192.168.16.0/24
```

Or, for your current port-forward specifically:

```bash
sudo ufw allow 8088/tcp
```

**For our NexCart lab, use the `8088` port-forward approach.** Don't open all ports unnecessarily.

If you forgot the exact command we used before, this is the key one:

```bash
kubectl port-forward -n ingress-nginx svc/ingress-nginx-controller 8088:80 --address=0.0.0.0
```

===================================

Perfect. ✅ **Helm rendering is correct.**

Ingress will now be created with:

```text
Ingress class → nginx
/             → frontend:80
/api/users    → api-gateway:8080
/api/products → product-service:8082
```

No changes needed in `templates/ingress.yaml`.

### Step 2 — Apply the Helm upgrade

Run:

```bash
helm upgrade nexcart-helm . -n nexcart-helm
```

Then immediately check:

```bash
kubectl get ingress -n nexcart-helm
```

And:

```bash
kubectl describe ingress nexcart-ingress -n nexcart-helm
```

Send me the output of these commands.

**Don't test the browser yet**—first we'll confirm that Kubernetes created the Ingress and that NGINX accepted it.
======================

Excellent. ✅ **Ingress successfully deployed and NGINX has accepted it.**

Your Helm release is now:

```text
Revision: 6
Status: deployed
```

And Ingress:

```text
nexc​art-ingress
Ingress Class: nginx
```

Routing is correct:

```text
/              → frontend:80
/api/users     → api-gateway:8080
/api/products  → product-service:8082
```

The event:

```text
Scheduled for sync
```

confirms the **NGINX Ingress Controller processed the resource**.

### One thing to notice

```text
Address:
```

is empty.

That's normal in a local `kind` cluster depending on how the NGINX controller is exposed. We need to verify how your controller is exposed before deciding the URL.

### Next step — inspect NGINX

Run:

```bash id="xq2k8m"
kubectl get svc -n ingress-nginx
```

and:

```bash id="q1r5ye"
kubectl get pods -n ingress-nginx
```

Send both outputs.

Then we'll test:

```text
Browser/curl
    ↓
NGINX Ingress
    ↓
NexCart frontend
    ↓
API Gateway
```

After that, we'll document this as the **Kubernetes Ingress checkpoint** and move to the remaining Kubernetes production concepts: **probes → resources → ConfigMap/Secret → SecurityContext → ServiceAccount/RBAC → NetworkPolicy**.
==================

Perfect. This confirms the NGINX Ingress Controller itself is healthy. ✅

```text
ingress-nginx-controller → Running 1/1
Service type             → LoadBalancer
External-IP              → <pending>
NodePort HTTP            → 31821
NodePort HTTPS           → 30345
```

`<pending>` is **expected in a local kind cluster** because there is no cloud load balancer to assign an external IP.

For our local VMware/kind setup, we'll test through the **NodePort**.

### Next step — find the kind node IP

Run:

```bash
kubectl get nodes -o wide
```

Then:

```bash
docker port nexcart-control-plane
```

Send me both outputs.

After that we'll test the actual NexCart Ingress URL with `curl`, and if that works, we'll have completed the **Ingress portion of the local Kubernetes phase**.
=============================

Good. We now know the kind node's IP:

```text
nexc​art-control-plane
Internal IP: 172.18.0.2
```

But **don't use `172.18.0.2:31821` from the host yet**. That IP belongs to the Docker network, and your NodePort may not be published to the VMware host.

Let's check the kind container's published ports.

Run:

```bash
docker inspect nexcart-control-plane \
  --format '{{json .HostConfig.PortBindings}}'
```

Also:

```bash
docker ps --filter name=nexc​art-control-plane
```

Send the output.

Then we'll determine the correct local URL, likely either:

```text
http://<VMware-IP>:31821
```

or a port that is explicitly mapped from the kind node to the VM.

**Important:** `docker port nexcart-control-plane` only showed `6443`, so currently Kubernetes API is published, but that doesn't tell us whether NodePort `31821` is reachable from the VM host.
============================

Exactly. This confirms the issue.

Your `kind` container currently publishes only:

```text
6443/tcp → 127.0.0.1:39385
```

So the NGINX NodePort:

```text
80 → 31821
443 → 30345
```

is **inside the kind Docker network**, but it is not published to the VMware host.

### Don't change the kind cluster yet

Since your existing cluster is working, I don't want to recreate it just to expose a port.

We can test the Ingress **from inside the kind node** first.

Run:

```bash id="3k7w0v"
docker exec nexcart-control-plane curl -I http://127.0.0.1:31821
```

If `curl` isn't available inside the node, run:

```bash id="f6g8n3"
docker run --rm --network kind curlimages/curl:latest \
  -I http://172.18.0.2:31821
```

### What we're proving

```text
NGINX Ingress
     ↓
NodePort 31821
     ↓
nexc​art-ingress
     ↓
frontend Service
     ↓
Frontend Pod
```

If that returns `HTTP/1.1 200 OK`, our **Ingress configuration is working**.

Run the first command and send me the output.
===========================

Perfect! ✅ **Ingress is working.**

Your test returned:

```text
HTTP/1.1 200 OK
Content-Type: text/html
```

So the complete path is working:

```text
NexCart Frontend
      ↑
   frontend Service
      ↑
  NGINX Ingress
      ↑
    NodePort 31821
      ↑
kind control-plane
```

### Kubernetes Ingress checkpoint ✅

We have now verified:

* ✅ NGINX Ingress Controller running
* ✅ `nexc​art-ingress` created by Helm
* ✅ `ingressClassName: nginx`
* ✅ `/` → frontend
* ✅ `/api/users` → API Gateway
* ✅ `/api/products` → Product Service
* ✅ NGINX successfully synced the Ingress
* ✅ HTTP request returns `200 OK`

One limitation remains: **the Ingress isn't exposed from the VMware host**, because the kind container only publishes port `6443`. That's okay for now; we don't need to recreate the cluster just for this.

---

## Next Kubernetes topic: Health Probes

Now we'll make the application more production-like by adding:

```text
Liveness Probe
      ↓
"Is my container/application alive?"

Readiness Probe
      ↓
"Can this pod receive traffic?"
```

We'll implement these through your **existing Helm templates**, not raw manifests.

Before changing anything, let's inspect what you already have.

Run:

```bash id="q1e7tb"
grep -Rni "livenessProbe\|readinessProbe\|startupProbe" templates/
```

Send the output.

If nothing is returned, that's fine—we'll add the probes properly to the relevant NexCart services.
