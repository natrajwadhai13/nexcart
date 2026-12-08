Yes. **Next topic: ServiceAccount**. We'll implement it in the NexCart Helm chart, one step at a time.

### Step 1 — Create a dedicated ServiceAccount

Create:

```bash
nano templates/serviceaccount.yaml
```

Put exactly:

```yaml
apiVersion: v1
kind: ServiceAccount
metadata:
  name: nexcart-sa
```

Save and exit.

### Step 2 — Validate

Run:

```bash
helm lint .
```

If it passes, run:

```bash
helm template nexcart-helm . | grep -A5 -B2 "name: nexcart-sa"
```

Expected:

```yaml
apiVersion: v1
kind: ServiceAccount
metadata:
  name: nexcart-sa
```

**Don't attach it to the deployments yet.** First create and validate the ServiceAccount object; then we'll attach it to the required workloads and verify it with `kubectl`.


===================================

Perfect ✅ **ServiceAccount template is valid.**

Verified:

```text
helm lint .
1 chart(s) linted, 0 chart(s) failed
```

And Helm rendered:

```yaml
kind: ServiceAccount
metadata:
  name: nexcart-sa
```

### Step 2 — Attach ServiceAccount to the application Pods

Abhi ServiceAccount object sirf create hua hai; Pods use nahi kar rahe.

Hum **all 7 application services** ko `nexc​art-sa` use karwa sakte hain.

Har Deployment ke andar:

```yaml
spec:
  template:
    metadata:
      labels:
        app: ...
    spec:
      serviceAccountName: nexcart-sa
      containers:
```

Add करना है.

### Fastest safe way

In these 7 files:

```text
templates/user-service.yaml
templates/product-service.yaml
templates/order-service.yaml
templates/payment-service.yaml
templates/notification-service.yaml
templates/api-gateway.yaml
templates/frontend.yaml
```

`containers:` ke **just above** add:

```yaml
      serviceAccountName: nexcart-sa
```

Example:

```yaml
    spec:
      serviceAccountName: nexcart-sa
      containers:
        - name: payment-service
```

⚠️ Existing probes, env, resources etc. ko touch mat karna.

### Then validate

```bash
helm lint .
```

Agar pass:

```bash
helm template nexcart-helm . | grep -n -B3 -A3 "serviceAccountName"
```

Expected 7 occurrences:

```text
serviceAccountName: nexcart-sa
```

**Uske baad hi Helm upgrade karenge.**


==============================

### Next Step — Apply ServiceAccount Configuration

Pehle Helm chart ko upgrade karo:

```bash
cd /home/devops/nexcart/helm/nexcart

helm lint .
```

Agar lint successful hai, run:

```bash
helm upgrade nexcart-helm . -n nexcart-helm
```

### 1. Pods verify karo

```bash
kubectl get pods -n nexcart-helm
```

### 2. ServiceAccount verify karo

```bash
kubectl get serviceaccount -n nexcart-helm
```

Expected:

```text
NAME         SECRETS   AGE
default      0         ...
nexc​art-sa   0         ...
```

### 3. Pod mein ServiceAccount verify karo

```bash
kubectl get pod -n nexcart-helm \
  -l app=payment-service \
  -o jsonpath='{.items[0].spec.serviceAccountName}{"\n"}'
```

Expected:

```text
nexc​art-sa
```

Agar output `nexc​art-sa` aata hai, to ServiceAccount successfully attach ho gaya hai.

Uske baad hum **RBAC — Role aur RoleBinding** implement karenge.
