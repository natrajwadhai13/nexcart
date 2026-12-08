root@k8s-master:/home/devops/nexcart/helm/nexcart# helm install nexcart-helm . -n nexcart-helm
Error: INSTALLATION FAILED: server-side apply failed for object nexcart-helm/nexcart-ingress networking.k8s.io/v1, Kind=Ingress: admission webhook "validate.nginx.ingress.kubernetes.io" denied the request: host "\_" and path "/" is already defined in ingress nexcart/nexcart-ingress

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

Send me the output of the last command.

============================================================
Great — now the root cause is confirmed.

Your `main.py` still has this hardcoded local MongoDB URI:

```python
MONGO_URI = "mongodb://nexcart:nexcart123@localhost:27017/?authSource=admin"
```

Inside Kubernetes, `localhost` means **the Payment Service container itself**, not the MongoDB Pod.

But your Helm ConfigMap correctly provides:

```text
MONGODB_HOST=mongodb
MONGODB_PORT=27017
```

So this is an **application configuration issue**, not a Helm/Kubernetes networking issue.

### Correct fix

Change only the MongoDB configuration in:

```text
/home/devops/nexcart/application/payment-service/app/main.py
```

from:

```python
MONGO_URI = "mongodb://nexcart:nexcart123@localhost:27017/?authSource=admin"

client = MongoClient(MONGO_URI)
```

to:

```python
import os

MONGODB_HOST = os.getenv("MONGODB_HOST", "localhost")
MONGODB_PORT = os.getenv("MONGODB_PORT", "27017")
MONGODB_USERNAME = os.getenv("MONGODB_USERNAME", "nexcart")
MONGODB_PASSWORD = os.getenv("MONGODB_PASSWORD", "nexcart123")

MONGO_URI = (
    f"mongodb://{MONGODB_USERNAME}:{MONGODB_PASSWORD}"
    f"@{MONGODB_HOST}:{MONGODB_PORT}/?authSource=admin"
)

client = MongoClient(MONGO_URI)
```

This gives us:

### Local Docker

```text
MONGODB_HOST not set
        ↓
localhost
        ↓
localhost:27017
```

### Kubernetes

```text
ConfigMap
   ↓
MONGODB_HOST=mongodb
MONGODB_PORT=27017

Secret
   ↓
username/password

        ↓
mongodb:27017
```

That's exactly the configuration pattern we want for DevOps.

---

## Then rebuild the image

From:

```bash
cd /home/devops/nexcart
```

Build a **new version**, rather than reusing `1.0`:

```bash
docker build -t nexcart/payment-service:1.1 application/payment-service
```

Load it into kind:

```bash
kind load docker-image nexcart/payment-service:1.1 --name nexcart
```

Verify:

```bash
docker images | grep nexcart/payment-service
```

You should see:

```text
nexcart/payment-service   1.1
```

---

## Update Helm `values.yaml`

Change:

```yaml
paymentService:
  repository: nexcart/payment-service
  tag: "1.0"
```

**if your current structure has it that way**, or more likely in your current chart:

```yaml
images:
  paymentService:
    repository: nexcart/payment-service
    tag: "1.0"
```

to:

```yaml
images:
  paymentService:
    repository: nexcart/payment-service
    tag: "1.1"
```

Then:

```bash
helm lint .
```

```bash
helm template nexcart-helm . > rendered.yaml
```

And upgrade:

```bash
helm upgrade nexcart-helm . -n nexcart-helm
```

---

## Restore Payment Service

Remember we scaled it to zero:

```bash
kubectl scale deployment payment-service -n nexcart-helm --replicas=0
```

After Helm upgrade, check:

```bash
kubectl get deployment payment-service -n nexcart-helm
```

If it remains at zero:

```bash
kubectl scale deployment payment-service -n nexcart-helm --replicas=1
```

Then:

```bash
kubectl get pods -n nexcart-helm
```

And:

```bash
kubectl logs -n nexcart-helm -l app=payment-service
```

Finally:

```bash
kubectl get pod -n nexcart-helm -l app=payment-service
```

We want:

```text
READY   STATUS
1/1     Running
```

### This is actually a valuable DevOps lesson

We just found a classic container/Kubernetes problem:

```text
Works locally
    ↓
Hardcoded localhost
    ↓
Containerized
    ↓
localhost means container itself
    ↓
Database is another Pod
    ↓
Connection fails
```

And the proper solution is:

```text
Application
    ↓
Environment variables
    ↓
ConfigMap / Secret
    ↓
Kubernetes Service DNS
    ↓
MongoDB
```

**Make this small `main.py` change first. Don't run the rebuild yet if you want me to check the exact modified code.**
