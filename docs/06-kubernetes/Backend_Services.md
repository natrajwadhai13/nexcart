Excellent. ✅ **Database layer is completely ready.**

Current Kubernetes state:

```text
NexCart Namespace
│
├── PostgreSQL   1/1 Running   → 5432
├── MySQL        1/1 Running   → 3306
├── MongoDB      1/1 Running   → 27017
└── Redis        1/1 Running   → 6379
```

And all four PVCs are **Bound** with 1 GiB persistent storage. ✅

### Kubernetes concepts already practiced

You've now practically covered:

* Namespace
* Deployment
* Service
* ClusterIP
* PersistentVolumeClaim
* StorageClass
* Labels/selectors
* Container environment variables
* Volume mounts
* Kubernetes DNS/service discovery

---

# Step 5.8 — Backend Services

Now we'll deploy:

```text
API Gateway        → 8080
User Service       → 8081 → PostgreSQL
Product Service    → 8082 → MySQL
Order Service      → 8083 → PostgreSQL
Payment Service    → 8084 → MongoDB
Notification       → 8085 → Redis
```

But there's one important issue before we create the manifests:

### Our images are on Windows Docker Desktop

```text
Windows Docker
├── nexcart/user-service:1.0
├── nexcart/order-service:1.0
├── nexcart/product-service:1.0
├── nexcart/payment-service:1.0
├── nexcart/notification-service:1.0
├── nexcart/api-gateway:1.0
└── nexcart/frontend:1.0
```

Your Kubernetes cluster is inside the **Ubuntu VM**, so the kind node cannot directly use those Windows images.

Therefore, before deploying backend services, we need to get the images into the kind cluster.

### First check from Ubuntu

Run:

```bash
docker images | grep nexcart
```

and:

```bash
kind get clusters
```

Send me the output.

If the NexCart images aren't present on Ubuntu—and they most likely aren't—we'll transfer/load them into the kind cluster in the fastest way, then deploy all six backend services.

==============================


Exactly as expected. 👍

Ubuntu has **no NexCart application images**, while the kind cluster exists:

```text
kind cluster → nexcart ✅
NexCart images on Ubuntu → none ❌
```

Since the images were built on **Windows Docker Desktop**, the cleanest approach for our lab is to transfer them to Ubuntu and load them into kind.

## Step 5.8.1 — Transfer Docker images to Ubuntu

### On Windows PowerShell

From your NexCart project directory, save all 7 images into one archive:

```powershell
docker save `
  nexcart/user-service:1.0 `
  nexcart/order-service:1.0 `
  nexcart/product-service:1.0 `
  nexcart/payment-service:1.0 `
  nexcart/notification-service:1.0 `
  nexcart/api-gateway:1.0 `
  nexcart/frontend:1.0 `
  -o nexcart-images.tar
```

Verify:

```powershell
dir nexcart-images.tar
```

It will be a fairly large file because the images contain their runtime dependencies.

### Transfer it to Ubuntu

Use `scp` from Windows:

```powershell
scp .\nexcart-images.tar devops@192.168.16.131:/home/devops/
```

> If your Ubuntu VM's IP is still `192.168.16.131`, this command is correct.

Then SSH into Ubuntu:

```powershell
ssh devops@192.168.16.131
```

### On Ubuntu

Verify the archive:

```bash
ls -lh /home/devops/nexcart-images.tar
```

Load it into Docker:

```bash
docker load -i /home/devops/nexcart-images.tar
```

Verify:

```bash
docker images | grep nexcart
```

You should see all seven:

```text
nexcart/user-service
nexcart/order-service
nexcart/product-service
nexcart/payment-service
nexcart/notification-service
nexcart/api-gateway
nexcart/frontend
```

### Step 5.8.2 — Load images into kind

Now run:

```bash
kind load docker-image nexcart/user-service:1.0 --name nexcart
kind load docker-image nexcart/order-service:1.0 --name nexcart
kind load docker-image nexcart/product-service:1.0 --name nexcart
kind load docker-image nexcart/payment-service:1.0 --name nexcart
kind load docker-image nexcart/notification-service:1.0 --name nexcart
kind load docker-image nexcart/api-gateway:1.0 --name nexcart
kind load docker-image nexcart/frontend:1.0 --name nexcart
```

Verify the kind node has them:

```bash
docker exec nexcart-control-plane crictl images | grep nexcart
```

### Why this step matters

Our local flow is currently:

```text
Windows
  │
  ├── Docker Build
  │
  └── nexcart images
          │
          │ scp
          ↓
Ubuntu
  │
  └── Docker
          │
          │ kind load
          ↓
Kubernetes
  │
  └── nexcart-control-plane
```

Later, when we introduce **GitLab CI + ACR + AKS**, we won't manually transfer images. The CI pipeline will build and push images to **Azure Container Registry**, and AKS will pull them from ACR.

**Do the Windows `docker save` + `scp` first.** If the `scp` command gives an error, stop there and send me the exact error.
===================================


Haan, **directly Ubuntu VM me build karna actually better hai** for our current Kubernetes lab. 👍

Isse `docker save → scp → docker load → kind load` ka extra work bach jayega.

### Better flow

```text
Windows VS Code
      ↓
GitLab
      ↓
Ubuntu VM
      ↓
docker build
      ↓
kind cluster
      ↓
Kubernetes
```

Aur baad mein:

```text
GitLab CI
   ↓
ACR
   ↓
AKS
```

### But one important point

Ubuntu VM mein project already hai:

```text
/home/devops/nexcart
```

Aur aapke Dockerfiles GitLab `develop` branch mein push kiye hone chahiye.

First Ubuntu VM par:

```bash
cd /home/devops/nexcart
git status
git branch
```

Agar `develop` branch par nahi ho:

```bash
git checkout develop
git pull origin develop
```

Then verify Dockerfiles:

```bash
find application -name Dockerfile
```

Expected 7 Dockerfiles.

### Then directly build all 7

```bash
docker build -t nexcart/user-service:1.0 ./application/user-service
docker build -t nexcart/order-service:1.0 ./application/order-service
docker build -t nexcart/product-service:1.0 ./application/product-service
docker build -t nexcart/payment-service:1.0 ./application/payment-service
docker build -t nexcart/notification-service:1.0 ./application/notification-service
docker build -t nexcart/api-gateway:1.0 ./application/api-gateway
docker build -t nexcart/frontend:1.0 ./application/frontend
```

Then:

```bash
docker images | grep nexcart
```

### After that

Because we're using **kind**, load the locally built images into the kind node:

```bash
kind load docker-image nexcart/user-service:1.0 --name nexcart
kind load docker-image nexcart/order-service:1.0 --name nexcart
kind load docker-image nexcart/product-service:1.0 --name nexcart
kind load docker-image nexcart/payment-service:1.0 --name nexcart
kind load docker-image nexcart/notification-service:1.0 --name nexcart
kind load docker-image nexcart/api-gateway:1.0 --name nexcart
kind load docker-image nexcart/frontend:1.0 --name nexcart
```

So yes — **let's build directly on Ubuntu.** It's simpler for this local Kubernetes phase.

Start with:

```bash
cd /home/devops/nexcart
git status
git branch
find application -name Dockerfile
```

Send me the output. Then we'll build the images.


=============================

One small verification

docker exec nexcart-control-plane crictl images | grep nexcart


=============================

Great! 🎯 **All 6 backend services are running.**

Now we need to access them. Because you're using **kind inside the Ubuntu VM**, the Services are currently `ClusterIP`, so they are accessible **inside Kubernetes**, but not directly from your Windows browser.

## Step 5.9 — Test services from inside Kubernetes

First check:

```bash
kubectl get svc
```

You should have:

```text
api-gateway            8080
notification-service   8085
order-service          8083
payment-service        8084
product-service        8082
user-service           8081
```

### Test User Service

Run:

```bash
kubectl run curl-test --rm -it --image=curlimages/curl -- sh
```

Inside the temporary container:

```bash
curl http://user-service:8081/actuator/health
```

Expected:

```json
{"status":"UP"}
```

Then:

```bash
curl http://product-service:8082/health
```

Expected something like:

```json
{
  "service": "product-service",
  "status": "UP",
  "database": "UP"
}
```

Exit:

```bash
exit
```

---

# But how do we open NexCart in browser?

We haven't deployed the **Frontend** yet.

Our final local architecture will be:

```text
Windows Browser
      ↓
Ingress
      ↓
Frontend
      ↓
API Gateway
      ↓
┌───────────────┬───────────────┐
↓               ↓               ↓
User          Product          Order
↓               ↓               ↓
Postgres       MySQL          Postgres

Payment → MongoDB
Notification → Redis
```

So the next step is:

### **Step 5.10 — Frontend Deployment + Ingress**

We'll deploy:

```text
frontend
   ↓
nginx
   ↓
Ingress
   ↓
Windows Browser
```

and then you'll be able to access NexCart from your Windows browser.

**For now, run the curl test above.** This verifies that Kubernetes Service DNS and database connectivity are actually working before we expose the application externally.
