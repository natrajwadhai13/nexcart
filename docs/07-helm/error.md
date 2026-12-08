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
