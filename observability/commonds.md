# NexCart Observability

Local Kubernetes observability configuration for Prometheus, Grafana, Loki and Grafana Alloy.

## Namespace

```bash
kubectl create namespace monitoring
```

## Prometheus/Grafana

```bash
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update
helm install monitoring prometheus-community/kube-prometheus-stack -n monitoring -f values/monitoring-values.yaml
```

## Loki

```bash
helm repo add grafana https://grafana.github.io/helm-charts
helm repo update
helm install loki grafana/loki -n monitoring -f values/loki-values.yaml
```

## Alloy

```bash
helm install alloy grafana/alloy -n monitoring -f values/alloy-values.yaml
```

## Grafana access

```bash
kubectl port-forward -n monitoring svc/monitoring-grafana 3000:80 --address 0.0.0.0
```

Loki data source URL:
`http://loki-gateway.monitoring.svc.cluster.local`

## LogQL

All NexCart logs:

```logql
{namespace="nexcart-helm"}
```

Error logs:

```logql
{namespace="nexcart-helm"} |~ "(?i)error|exception|failed"
```

The dashboard JSON is a starter structure. Replace it with the exact Grafana export when available.

==================================

cd /home/devops/nexcart
git pull origin devops
chmod +x observability/install-observability.sh
./observability/install-observability.sh

====================================

✅ **Observability installation successfully completed!**

Your output confirms that all major components were deployed:

| Component              | Status                 |
| ---------------------- | ---------------------- |
| Monitoring namespace   | Configured             |
| Prometheus             | Upgraded successfully  |
| Grafana                | Upgraded successfully  |
| Loki                   | Upgraded successfully  |
| Grafana Alloy          | Upgraded successfully  |
| Prometheus alert rules | Created                |
| Installation script    | Completed successfully |

Important confirmation:

```text
prometheusrule.monitoring.coreos.com/nexcart-alert-rules created
Observability installation completed.
```

## Next Step: Verify Everything

Run these commands on `k8s-master`:

### 1. Check monitoring pods

```bash
kubectl get pods -n monitoring
```

### 2. Check alert rules

```bash
kubectl get prometheusrules -n monitoring
```

### 3. Check Alloy configuration

```bash
kubectl get configmap alloy -n monitoring \
  -o jsonpath='{.data.config\.alloy}'
```

### 4. Check Alloy logs

```bash
kubectl logs -n monitoring \
  -l app.kubernetes.io/name=alloy \
  --tail=50
```

### 5. Check NexCart application pods

```bash
kubectl get pods -n nexcart-helm
```

### 6. Check Loki gateway

```bash
kubectl get endpoints loki-gateway -n monitoring
```

### 7. Check Prometheus rules

```bash
kubectl get prometheusrules -n monitoring \
  nexcart-alert-rules -o yaml
```
=================================================

Observability ko **decommission** karne ke liye hum Prometheus, Grafana, Loki, Alloy aur Alertmanager ko safely remove karenge.

⚠️ **NexCart application ko delete nahi karna hai.** Sirf `monitoring` namespace aur uske resources remove karne hain.

## Step 1: Current Resources Verify Karein

Kubernetes master par run karein:

```bash
kubectl get pods -n monitoring
```

Helm releases check karein:

```bash
helm list -n monitoring
```

Expected releases:

```text
monitoring
loki
alloy
```

## Step 2: Observability Decommission Script

Repository ke andar script banayein:

```bash
cd /home/devops/nexc​art

nano observability/uninstall-observability.sh
```

Isme ye content paste karein:

```bash
#!/bin/bash

set -e

NAMESPACE="monitoring"

echo "Checking monitoring namespace..."

if ! kubectl get namespace "$NAMESPACE" >/dev/null 2>&1; then
    echo "Monitoring namespace does not exist."
    exit 0
fi

echo "Removing Alloy..."
helm uninstall alloy -n "$NAMESPACE" || true

echo "Removing Loki..."
helm uninstall loki -n "$NAMESPACE" || true

echo "Removing Prometheus and Grafana..."
helm uninstall monitoring -n "$NAMESPACE" || true

echo "Removing remaining monitoring resources..."
kubectl delete prometheusrule --all -n "$NAMESPACE" --ignore-not-found=true

echo "Deleting monitoring namespace..."
kubectl delete namespace "$NAMESPACE"

echo "Observability stack decommissioned successfully."
```

Save karein:

```text
CTRL + O
ENTER
CTRL + X
```

## Step 3: Script Execute Karein

```bash
chmod +x observability/uninstall-observability.sh
```

Run karein:

```bash
./observability/uninstall-observability.sh
```

## Step 4: Verify Decommission

```bash
kubectl get namespace monitoring
```

Expected:

```text
Error from server (NotFound): namespaces "monitoring" not found
```

Helm releases verify karein:

```bash
helm list -n monitoring
```

Expected: koi release nahi.

NexCart application verify karein:

```bash
kubectl get pods -n nexcart-helm
```

**Nexcart ke application pods running rehne chahiye.**

## Step 5: Git Commit and Push

Agar script GitLab mein rakhni hai:

```bash
git checkout devops
git add observability/uninstall-observability.sh
git commit -m "Add observability decommission script"
git push origin devops
```

> Note: Agar aap future mein Terraform se monitoring infrastructure create karenge, to ye manual Helm installation nahi, balki Terraform/Helm provider ke through manage ki ja sakti hai.

