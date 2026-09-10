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
