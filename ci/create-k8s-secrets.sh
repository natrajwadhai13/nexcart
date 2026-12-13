#!/bin/bash

set -euo pipefail

: "${K8S_NAMESPACE:?K8S_NAMESPACE is required}"

: "${POSTGRES_USERNAME:?POSTGRES_USERNAME is required}"
: "${POSTGRES_PASSWORD:?POSTGRES_PASSWORD is required}"

: "${MYSQL_USERNAME:?MYSQL_USERNAME is required}"
: "${MYSQL_PASSWORD:?MYSQL_PASSWORD is required}"

: "${MONGODB_USERNAME:?MONGODB_USERNAME is required}"
: "${MONGODB_PASSWORD:?MONGODB_PASSWORD is required}"

echo "Creating application namespace..."

kubectl create namespace "$K8S_NAMESPACE" \
    --dry-run=client \
    -o yaml | kubectl apply -f -

echo "Checking database secret..."

if kubectl get secret nexcart-secrets \
    -n "$K8S_NAMESPACE" >/dev/null 2>&1
then
    echo "Existing database secret retained."
    exit 0
fi

echo "Creating database secret..."

kubectl create secret generic nexcart-secrets \
    --namespace "$K8S_NAMESPACE" \
    --from-literal=POSTGRES_USERNAME="$POSTGRES_USERNAME" \
    --from-literal=POSTGRES_PASSWORD="$POSTGRES_PASSWORD" \
    --from-literal=MYSQL_USERNAME="$MYSQL_USERNAME" \
    --from-literal=MYSQL_PASSWORD="$MYSQL_PASSWORD" \
    --from-literal=MONGODB_USERNAME="$MONGODB_USERNAME" \
    --from-literal=MONGODB_PASSWORD="$MONGODB_PASSWORD"

echo "Database secret created successfully."