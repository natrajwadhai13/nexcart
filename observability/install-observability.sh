#!/bin/bash
set -e

NAMESPACE="monitoring"

echo "Creating monitoring namespace..."
kubectl create namespace "$NAMESPACE" \
  --dry-run=client -o yaml | kubectl apply -f -

echo "Updating Helm repositories..."
helm repo add prometheus-community \
  https://prometheus-community.github.io/helm-charts
helm repo add grafana \
  https://grafana.github.io/helm-charts
helm repo update

echo "Installing Prometheus and Grafana..."
helm upgrade --install monitoring \
  prometheus-community/kube-prometheus-stack \
  --namespace "$NAMESPACE" \
  -f observability/values/monitoring-values.yaml

echo "Installing Loki..."
helm upgrade --install loki grafana/loki \
  --namespace "$NAMESPACE" \
  -f observability/values/loki-values.yaml

##################
echo "Removing old manually-managed Alloy ConfigMap..."

kubectl delete configmap alloy \
  -n monitoring \
  --ignore-not-found=true

echo "Installing Alloy..."

helm upgrade --install alloy grafana/alloy \
  --namespace "$NAMESPACE" \
  -f observability/values/alloy-values.yaml

##################

echo "Applying alert rules..."
kubectl apply -f observability/alerts/alert-rules.yaml

echo "Observability installation completed."