Excellent. ✅ **Kubernetes tooling is ready.**

Your versions:

```text
kubectl  v1.36.3
kind     v0.30.0
Helm     v4.2.4
```

One important point: **the Kubernetes cluster itself is not created yet.**

## Step 5.4 — Create NexCart Kubernetes Cluster

We'll use **kind** and start with a single-node cluster to keep RAM usage low.

Run:

```bash
kind create cluster --name nexcart
```

Then verify:

```bash
kubectl get nodes
```

Expected:

```text
NAME                     STATUS   ROLES           AGE   VERSION
nexcart-control-plane    Ready    control-plane   ...   v1.3x.x
```

Then:

```bash
kubectl cluster-info
```

And:

```bash
kubectl get pods -A
```

### Don't deploy NexCart yet

First send me the output of:

```bash
kind create cluster --name nexcart
kubectl get nodes
kubectl cluster-info
kubectl get pods -A
```

Once the cluster is **Ready**, we'll do **Step 5.5 — Kubernetes project structure + Namespace**, and then start deploying NexCart services one by one.


=======================

Perfect. ✅ **NexCart local Kubernetes cluster is Ready.**

We can now start the actual Kubernetes phase. Since your goal is hands-on practice, we'll build it in a production-like order rather than deploying everything at once.

# Phase 5 — Kubernetes

### Step 5.5 — Create NexCart Namespace

First create a dedicated namespace:

```bash
kubectl create namespace nexcart
```

Verify:

```bash
kubectl get namespaces
```

You should see:

```text
nexcart    Active
```

Then set `nexcart` as your default namespace for the current context:

```bash
kubectl config set-context --current --namespace=nexcart
```

Verify:

```bash
kubectl config view --minify --output 'jsonpath={..namespace}'
```

Expected:

```text
nexcart
```

### Why are we doing this?

Instead of putting NexCart workloads in the `default` namespace:

```text
Kubernetes Cluster
└── nexcart
    ├── frontend
    ├── api-gateway
    ├── user-service
    ├── product-service
    ├── order-service
    ├── payment-service
    └── notification-service
```

This gives us a clean boundary that we'll later use for:

* ConfigMaps
* Secrets
* ServiceAccounts
* RBAC
* NetworkPolicies
* Resource limits
* Helm
* ArgoCD

### Step 5.6 — Create the project Kubernetes directory

On **Windows**, in your NexCart repo, create:

```text
kubernetes/
├── namespace.yaml
├── configmap.yaml
├── secrets.yaml
├── databases/
├── backend/
├── frontend/
└── ingress/
```

For now, just create the folders. **Don't create the YAML files yet.**

Then run on Ubuntu:

```bash
kubectl get pods
kubectl get svc
```

Both should currently show no NexCart application workloads.

Send me the output, and then we'll create the **first real Kubernetes manifest: `namespace.yaml`**, followed by the database layer.

==========================================

Yes, that's correct. ✅

`No resources found in nexcart namespace` means the namespace is created and currently has **no Services**, which is exactly what we expect before deploying NexCart.

Let's proceed.

## Step 5.6 — Create Kubernetes project structure

On **Windows VS Code**, inside:

```text
nexcart/
```

create:

```text
kubernetes/
├── namespace.yaml
├── configmap.yaml
├── secrets.yaml
├── databases/
├── backend/
├── frontend/
└── ingress/
```

### 1. Create `namespace.yaml`

Put this in:

```text
kubernetes/namespace.yaml
```

```yaml
apiVersion: v1
kind: Namespace
metadata:
  name: nexcart
```

Even though we already created the namespace manually, we'll keep the YAML because later **GitOps/ArgoCD should manage Kubernetes resources from Git**.

### 2. Apply it

From the NexCart project directory on Ubuntu, after the file is available there:

```bash
kubectl apply -f kubernetes/namespace.yaml
```

Verify:

```bash
kubectl get namespace nexcart
```

Expected:

```text
NAME      STATUS   AGE
nexcart   Active   ...
```

### Important — don't copy the whole project manually

Our eventual flow is:

```text
Windows VS Code
      ↓
Git
      ↓
GitLab
      ↓
ArgoCD
      ↓
Kubernetes
```

For the moment, while learning local Kubernetes, we'll apply manifests manually. Later we'll replace that manual deployment with **Helm + ArgoCD GitOps**.

### Next

After applying `namespace.yaml`, run:

```bash
kubectl get pods
kubectl get svc
kubectl get deployments
```

You should get:

```text
No resources found in nexcart namespace.
```

That's expected.

Then we'll create the **NexCart database layer** in Kubernetes: PostgreSQL, MySQL, MongoDB and Redis.


=========================