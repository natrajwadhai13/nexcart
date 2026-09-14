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
