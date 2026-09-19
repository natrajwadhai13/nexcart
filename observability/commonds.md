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
