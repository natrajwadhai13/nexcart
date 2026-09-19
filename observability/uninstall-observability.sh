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