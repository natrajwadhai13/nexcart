#!/bin/bash

set -euo pipefail

# ============================================================
# NexCart Observability Installation
# ============================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

NAMESPACE="monitoring"
RELEASE_NAME="monitoring"

: "${GRAFANA_ADMIN_USER:?GRAFANA_ADMIN_USER is required}"
: "${GRAFANA_ADMIN_PASSWORD:?GRAFANA_ADMIN_PASSWORD is required}"
: "${MONITORING_CHART_VERSION:?MONITORING_CHART_VERSION is required}"

# ------------------------------------------------------------
# 01. Verify Required Tools
# ------------------------------------------------------------

echo "Verifying required tools..."

for TOOL in kubectl helm
do
    if ! command -v "$TOOL" >/dev/null 2>&1; then
        echo "ERROR: $TOOL is not installed."
        exit 1
    fi
done

# ------------------------------------------------------------
# 02. Verify Kubernetes Cluster
# ------------------------------------------------------------

echo "Verifying Kubernetes cluster..."

kubectl config current-context

kubectl get nodes

kubectl get storageclass managed-csi

kubectl get namespace nexcart-dev

# ------------------------------------------------------------
# 03. Create Monitoring Namespace
# ------------------------------------------------------------

echo "Creating monitoring namespace..."

kubectl create namespace "$NAMESPACE" \
    --dry-run=client \
    -o yaml | kubectl apply -f -

# ------------------------------------------------------------
# 04. Configure Grafana Credentials
# ------------------------------------------------------------

echo "Configuring Grafana credentials..."

kubectl create secret generic grafana-admin-secret \
    --namespace "$NAMESPACE" \
    --from-literal=admin-user="$GRAFANA_ADMIN_USER" \
    --from-literal=admin-password="$GRAFANA_ADMIN_PASSWORD" \
    --dry-run=client \
    -o yaml | kubectl apply -f -

# ------------------------------------------------------------
# 05. Configure Helm Repository
# ------------------------------------------------------------

echo "Configuring Prometheus Helm repository..."

helm repo add prometheus-community \
    https://prometheus-community.github.io/helm-charts \
    --force-update

REPO_READY=false

for attempt in $(seq 1 3); do

    echo "Updating Helm repository ($attempt/3)..."

    if helm repo update prometheus-community --timeout 10m; then

        REPO_READY=true
        echo "Helm repository updated successfully."
        break

    fi

    if [ "$attempt" -lt 3 ]; then
        echo "Repository update failed. Retrying in 30 seconds..."
        sleep 30
    fi

done

if [ "$REPO_READY" != "true" ]; then
    echo "ERROR: Unable to update Prometheus Helm repository."
    exit 1
fi

# ------------------------------------------------------------
# 06. Install Monitoring Stack
# ------------------------------------------------------------

echo "Installing Prometheus, Grafana and Alertmanager..."

helm upgrade --install "$RELEASE_NAME" \
    prometheus-community/kube-prometheus-stack \
    --namespace "$NAMESPACE" \
    --version "$MONITORING_CHART_VERSION" \
    -f "$SCRIPT_DIR/values/monitoring-values.yaml" \
    --wait \
    --timeout 15m

# ------------------------------------------------------------
# 07. Verify Prometheus Operator CRDs
# ------------------------------------------------------------

echo "Verifying Prometheus CRDs..."

kubectl wait \
    --for=condition=Established \
    crd/prometheuses.monitoring.coreos.com \
    crd/prometheusrules.monitoring.coreos.com \
    crd/alertmanagers.monitoring.coreos.com \
    crd/servicemonitors.monitoring.coreos.com \
    --timeout=300s

# ------------------------------------------------------------
# 08. Apply NexCart Alert Rules
# ------------------------------------------------------------

echo "Applying NexCart custom alert rules..."

kubectl apply -f "$SCRIPT_DIR/alerts/alert-rules.yaml"

# ------------------------------------------------------------
# 09. Verify Monitoring Components
# ------------------------------------------------------------

echo "Verifying monitoring components..."

kubectl rollout status deployment \
    -n "$NAMESPACE" \
    -l "app.kubernetes.io/instance=$RELEASE_NAME" \
    --timeout=600s

kubectl wait \
    --for=condition=Ready \
    pod \
    -n "$NAMESPACE" \
    -l app.kubernetes.io/name=prometheus \
    --timeout=600s

kubectl wait \
    --for=condition=Ready \
    pod \
    -n "$NAMESPACE" \
    -l app.kubernetes.io/name=alertmanager \
    --timeout=600s

kubectl rollout status \
    deployment/monitoring-grafana \
    -n "$NAMESPACE" \
    --timeout=600s

# ------------------------------------------------------------
# 10. Display Monitoring Resources
# ------------------------------------------------------------

helm list -n "$NAMESPACE"

kubectl get pods -n "$NAMESPACE" -o wide

kubectl get deployments -n "$NAMESPACE"

kubectl get statefulsets -n "$NAMESPACE"

kubectl get daemonsets -n "$NAMESPACE"

kubectl get svc -n "$NAMESPACE"

kubectl get pvc -n "$NAMESPACE"

kubectl get prometheus -n "$NAMESPACE"

kubectl get alertmanager -n "$NAMESPACE"

kubectl get prometheusrules -n "$NAMESPACE"

kubectl get servicemonitors -n "$NAMESPACE"

# ------------------------------------------------------------
# 11. Installation Summary
# ------------------------------------------------------------

echo "=================================================="
echo "NexCart Monitoring Installation Completed"
echo "=================================================="
echo "Namespace     : $NAMESPACE"
echo "Helm Release  : $RELEASE_NAME"
echo "Chart Version : $MONITORING_CHART_VERSION"
echo "Prometheus    : Enabled"
echo "Grafana       : Enabled"
echo "Alertmanager  : Enabled"
echo "Node Exporter : Enabled"
echo "State Metrics : Enabled"
echo "Loki          : Skipped"
echo "Alloy         : Skipped"
echo "=================================================="