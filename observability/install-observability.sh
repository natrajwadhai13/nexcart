#!/bin/bash

set -euo pipefail

# ============================================================
# NexCart Observability Installation
# Prometheus | Grafana | Alertmanager
# ============================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

NAMESPACE="monitoring"
RELEASE_NAME="monitoring"

CHART_URL="oci://ghcr.io/prometheus-community/charts/kube-prometheus-stack"

VALUES_FILE="$SCRIPT_DIR/values/monitoring-values.yaml"
ALERT_RULES_FILE="$SCRIPT_DIR/alerts/alert-rules.yaml"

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
# 02. Verify Configuration Files
# ------------------------------------------------------------

echo "Verifying configuration files..."

for FILE in "$VALUES_FILE" "$ALERT_RULES_FILE"
do
    if [ ! -f "$FILE" ]; then
        echo "ERROR: Required file not found: $FILE"
        exit 1
    fi
done

# ------------------------------------------------------------
# 03. Verify Kubernetes Cluster
# ------------------------------------------------------------

echo "Verifying Kubernetes cluster..."

kubectl config current-context

kubectl get nodes

kubectl get storageclass managed-csi

kubectl get namespace nexcart-dev

# ------------------------------------------------------------
# 04. Create Monitoring Namespace
# ------------------------------------------------------------

echo "Creating monitoring namespace..."

kubectl create namespace "$NAMESPACE" \
    --dry-run=client \
    -o yaml | kubectl apply -f -

# ------------------------------------------------------------
# 05. Configure Grafana Credentials
# ------------------------------------------------------------

echo "Configuring Grafana credentials..."

kubectl create secret generic grafana-admin-secret \
    --namespace "$NAMESPACE" \
    --from-literal=admin-user="$GRAFANA_ADMIN_USER" \
    --from-literal=admin-password="$GRAFANA_ADMIN_PASSWORD" \
    --dry-run=client \
    -o yaml | kubectl apply -f -

# ------------------------------------------------------------
# 06. Download Helm Chart from OCI Registry
# ------------------------------------------------------------

echo "Downloading monitoring Helm chart..."
echo "Chart version: $MONITORING_CHART_VERSION"

CHART_DIR="$(mktemp -d)"

trap 'rm -rf "$CHART_DIR"' EXIT

CHART_READY=false

for attempt in $(seq 1 3)
do
    echo "Downloading Helm chart ($attempt/3)..."

    if helm pull "$CHART_URL" \
        --version "$MONITORING_CHART_VERSION" \
        --destination "$CHART_DIR"; then

        CHART_READY=true
        echo "Helm chart downloaded successfully."
        break

    fi

    if [ "$attempt" -lt 3 ]; then
        echo "Chart download failed. Retrying in 30 seconds..."
        sleep 30
    fi
done

if [ "$CHART_READY" != "true" ]; then
    echo "ERROR: Unable to download monitoring Helm chart."
    exit 1
fi

CHART_FILE="$CHART_DIR/kube-prometheus-stack-${MONITORING_CHART_VERSION}.tgz"

if [ ! -f "$CHART_FILE" ]; then
    echo "ERROR: Helm chart package not found."
    exit 1
fi

# ------------------------------------------------------------
# 07. Install or Upgrade Monitoring Stack
# ------------------------------------------------------------

echo "Installing Prometheus, Grafana and Alertmanager..."

if ! helm upgrade --install "$RELEASE_NAME" \
    "$CHART_FILE" \
    --namespace "$NAMESPACE" \
    --create-namespace \
    -f "$VALUES_FILE" \
    --server-side=false \
    --wait \
    --timeout 20m; then

    echo "ERROR: Monitoring Helm deployment failed."

    helm list -n "$NAMESPACE" --all || true

    kubectl get pods -n "$NAMESPACE" -o wide || true

    kubectl get pvc -n "$NAMESPACE" || true

    kubectl get events -n "$NAMESPACE" \
        --sort-by=.lastTimestamp || true

    exit 1
fi

# ------------------------------------------------------------
# 08. Verify Prometheus Operator CRDs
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
# 09. Apply NexCart Alert Rules
# ------------------------------------------------------------

echo "Applying NexCart custom alert rules..."

kubectl apply -f "$ALERT_RULES_FILE"

# ------------------------------------------------------------
# 10. Verify Monitoring Components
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
# 11. Display Monitoring Resources
# ------------------------------------------------------------

echo "Displaying monitoring resources..."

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
# 12. Installation Summary
# ------------------------------------------------------------

echo "=================================================="
echo "NexCart Monitoring Installation Completed"
echo "=================================================="
echo "Namespace     : $NAMESPACE"
echo "Helm Release  : $RELEASE_NAME"
echo "Chart Version : $MONITORING_CHART_VERSION"
echo "Chart Source  : OCI Registry (GHCR)"
echo "Prometheus    : Enabled"
echo "Grafana       : Enabled"
echo "Alertmanager  : Enabled"
echo "Node Exporter : Enabled"
echo "State Metrics : Enabled"
echo "Loki          : Skipped"
echo "Alloy         : Skipped"
echo "=================================================="