#!/bin/bash

set -euo pipefail

# ============================================================
# NexCart Observability Cleanup
# ============================================================

NAMESPACE="monitoring"
RELEASE_NAME="monitoring"

echo "Current Kubernetes context:"

kubectl config current-context

echo "Target namespace: $NAMESPACE"

# ------------------------------------------------------------
# 01. Verify Namespace
# ------------------------------------------------------------

if ! kubectl get namespace "$NAMESPACE" >/dev/null 2>&1; then
    echo "Monitoring namespace does not exist or is inaccessible."
    exit 1
fi

# ------------------------------------------------------------
# 02. Confirm Cleanup
# ------------------------------------------------------------

echo "WARNING: This will remove the NexCart monitoring stack."
echo "Persistent volumes will be retained by default."

read -rp "Type DELETE to continue: " CONFIRM

if [[ "$CONFIRM" != "DELETE" ]]; then
    echo "Cleanup cancelled."
    exit 0
fi

# ------------------------------------------------------------
# 03. Remove Custom Alert Rules
# ------------------------------------------------------------

if kubectl api-resources \
    --api-group=monitoring.coreos.com \
    -o name | grep -qx 'prometheusrules.monitoring.coreos.com'
then
    kubectl delete prometheusrule nexcart-alert-rules \
        -n "$NAMESPACE" \
        --ignore-not-found=true
fi

# ------------------------------------------------------------
# 04. Uninstall Alloy
# ------------------------------------------------------------

if helm status alloy -n "$NAMESPACE" >/dev/null 2>&1; then
    helm uninstall alloy \
        -n "$NAMESPACE" \
        --wait \
        --timeout 5m
fi

# ------------------------------------------------------------
# 05. Uninstall Loki
# ------------------------------------------------------------

if helm status loki -n "$NAMESPACE" >/dev/null 2>&1; then
    helm uninstall loki \
        -n "$NAMESPACE" \
        --wait \
        --timeout 5m
fi

# ------------------------------------------------------------
# 06. Uninstall Monitoring Stack
# ------------------------------------------------------------

if helm status "$RELEASE_NAME" \
    -n "$NAMESPACE" >/dev/null 2>&1
then
    helm uninstall "$RELEASE_NAME" \
        -n "$NAMESPACE" \
        --wait \
        --timeout 5m
fi

# ------------------------------------------------------------
# 07. Optional Persistent Data Cleanup
# ------------------------------------------------------------

echo "Remaining monitoring resources:"

kubectl get all -n "$NAMESPACE"

kubectl get pvc -n "$NAMESPACE"

echo "WARNING: Namespace deletion removes remaining monitoring data."

read -rp "Type PURGE to delete namespace and remaining data: " PURGE

if [[ "$PURGE" == "PURGE" ]]; then

    kubectl delete namespace "$NAMESPACE" \
        --ignore-not-found=true \
        --timeout=300s

    echo "Monitoring namespace deleted."

else

    echo "Monitoring namespace retained."

fi

# ------------------------------------------------------------
# 08. Cleanup Summary
# ------------------------------------------------------------

kubectl get namespaces

kubectl get pv

echo "=================================================="
echo "NexCart Observability Cleanup Completed"
echo "=================================================="