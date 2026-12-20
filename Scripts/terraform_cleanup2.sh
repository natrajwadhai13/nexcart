#!/bin/bash

set -euo pipefail

# ============================================================
# NexCart Azure AKS Infrastructure Cleanup
# ============================================================

# ------------------------------------------------------------
# 01. Configuration
# ------------------------------------------------------------

RESOURCE_GROUP="rg-nexcart-dev"
AKS_NAME="nexcart-dev-aks"
ACR_NAME="nexcartdevacr"

NAMESPACE="nexcart-dev"
RELEASE_NAME="nexcart"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TF_DIR="${TF_DIR:-$SCRIPT_DIR/../terraform/azure/nexcart-infra}"

# ------------------------------------------------------------
# 02. Confirmation
# ------------------------------------------------------------

echo "=================================================="
echo "WARNING: NexCart DEV Infrastructure Cleanup"
echo "=================================================="
echo "Resource Group : $RESOURCE_GROUP"
echo "AKS Cluster    : $AKS_NAME"
echo "ACR Registry   : $ACR_NAME"
echo "Namespace      : $NAMESPACE"
echo ""
echo "Application, databases and infrastructure will be deleted."
echo "Terraform remote backend will be retained."
echo "=================================================="

read -rp "Type DELETE to continue: " CONFIRM

if [[ "$CONFIRM" != "DELETE" ]]; then
    echo "Cleanup cancelled."
    exit 0
fi

# ------------------------------------------------------------
# 03. Verify Required Tools
# ------------------------------------------------------------

echo "Verifying required tools..."

for TOOL in az terraform kubectl helm
do
    if ! command -v "$TOOL" >/dev/null 2>&1; then
        echo "ERROR: $TOOL is not installed."
        exit 1
    fi
done

# ------------------------------------------------------------
# 04. Verify Azure Subscription
# ------------------------------------------------------------

echo "Verifying Azure subscription..."

az account show -o table

read -rp "Is this the correct subscription? (yes/no): " ACCOUNT_CONFIRM

if [[ "$ACCOUNT_CONFIRM" != "yes" ]]; then
    echo "Cleanup cancelled."
    exit 0
fi

# ------------------------------------------------------------
# 05. Initialize Terraform
# ------------------------------------------------------------

echo "Initializing Terraform..."

cd "$TF_DIR"
trap 'rm -f "$TF_DIR/destroy.tfplan"' EXIT

if [[ "$(terraform workspace show)" != "default" ]]; then
    echo "ERROR: Expected default Terraform workspace."
    exit 1
fi

terraform init -input=false

terraform validate

echo "Current Terraform workspace:"

terraform workspace show

echo "Current Terraform resources:"

terraform state list

# ------------------------------------------------------------
# 06. Generate Terraform Destroy Plan
# ------------------------------------------------------------

echo "Generating Terraform destroy plan..."

terraform plan -input=false -lock-timeout=5m \
    -destroy \
    -var-file=environments/dev.tfvars \
    -out=destroy.tfplan

echo "Review the destroy plan before proceeding."

read -rp "Type DESTROY to delete application and infrastructure: " DESTROY_CONFIRM

if [[ "$DESTROY_CONFIRM" != "DESTROY" ]]; then
    rm -f destroy.tfplan
    echo "Infrastructure destruction cancelled."
    exit 0
fi

# ------------------------------------------------------------
# 07. Check AKS Cluster Availability
# ------------------------------------------------------------

echo "Checking AKS cluster availability..."

if az aks show \
    --resource-group "$RESOURCE_GROUP" \
    --name "$AKS_NAME" \
    --output none
then

    # --------------------------------------------------------
    # Configure Temporary Kubernetes Credentials
    # --------------------------------------------------------

    TEMP_DIR=$(mktemp -d)

    export KUBECONFIG="$TEMP_DIR/kubeconfig"

    trap 'rm -rf "$TEMP_DIR"; rm -f "$TF_DIR/destroy.tfplan"' EXIT

    az aks get-credentials \
        --resource-group "$RESOURCE_GROUP" \
        --name "$AKS_NAME" \
        --overwrite-existing

    echo "Current Kubernetes context:"

    kubectl config current-context

    kubectl get nodes

    # --------------------------------------------------------
    # 08. Remove Monitoring Stack
    # --------------------------------------------------------

    echo "Removing monitoring components..."

    for release in alloy loki monitoring; do
        if helm status "$release" -n monitoring >/dev/null 2>&1; then
            helm uninstall "$release" -n monitoring --wait --timeout 5m
        fi
    done

    kubectl delete namespace monitoring \
        --ignore-not-found=true \
        --timeout=300s

    # --------------------------------------------------------
    # 09. Remove Gateway and HTTPRoute
    # --------------------------------------------------------

    echo "Removing certificates before Gateway resources..."
    if kubectl api-resources --api-group=cert-manager.io -o name | grep -qx certificates.cert-manager.io; then
        kubectl delete certificate --all -n "$NAMESPACE" --ignore-not-found=true --timeout=300s
    fi

    echo "Removing Gateway resources..."

    if kubectl api-resources \
        --api-group=gateway.networking.k8s.io \
        -o name | grep -qx 'httproutes.gateway.networking.k8s.io'
    then
        kubectl delete httproute nexcart-route nexcart-https-redirect \
            -n "$NAMESPACE" \
            --ignore-not-found=true \
            --timeout=300s
    fi

    if kubectl api-resources \
        --api-group=gateway.networking.k8s.io \
        -o name | grep -qx 'gateways.gateway.networking.k8s.io'
    then
        kubectl delete gateway nexcart-gateway \
            -n "$NAMESPACE" \
            --ignore-not-found=true \
            --timeout=300s
    fi

    # --------------------------------------------------------
    # 10. Remove NexCart Application
    # --------------------------------------------------------

    echo "Removing NexCart application..."

    if helm status "$RELEASE_NAME" \
        -n "$NAMESPACE" >/dev/null 2>&1
    then
        helm uninstall "$RELEASE_NAME" \
            -n "$NAMESPACE" \
            --wait \
            --timeout 5m
    fi

    # --------------------------------------------------------
    # 11. Remove Persistent Volume Claims
    # --------------------------------------------------------

    echo "Removing NexCart persistent storage..."

    if kubectl get namespace "$NAMESPACE" >/dev/null 2>&1; then
        kubectl delete pvc --all \
            -n "$NAMESPACE" \
            --ignore-not-found=true \
            --timeout=300s
    fi

    kubectl delete namespace "$NAMESPACE" \
        --ignore-not-found=true \
        --timeout=300s

    # --------------------------------------------------------
    # 12. Remove Certificate Management
    # --------------------------------------------------------

    echo "Removing certificate management..."

    if kubectl api-resources \
        --api-group=cert-manager.io \
        -o name | grep -qx 'clusterissuers.cert-manager.io'
    then
        kubectl delete clusterissuer \
            letsencrypt-staging \
            letsencrypt-prod \
            --ignore-not-found=true
    fi

    if helm status cert-manager \
        -n cert-manager >/dev/null 2>&1
    then
        helm uninstall cert-manager \
            -n cert-manager \
            --wait \
            --timeout 5m
    fi

    kubectl delete namespace cert-manager \
        --ignore-not-found=true \
        --timeout=300s

    # --------------------------------------------------------
    # 13. Verify Kubernetes Cleanup
    # --------------------------------------------------------

    echo "Verifying remaining namespaces..."

    kubectl get namespaces

    echo "Verifying remaining persistent volumes..."

    kubectl get pv

else

    echo "AKS cluster could not be accessed."
    echo "Verify whether the cluster is deleted or access has failed."

    read -rp "Continue with Terraform destroy? (yes/no): " CONTINUE

    if [[ "$CONTINUE" != "yes" ]]; then
        exit 1
    fi

fi

# ------------------------------------------------------------
# 14. Destroy Azure Infrastructure
# ------------------------------------------------------------

echo "Destroying Azure infrastructure..."

terraform apply -input=false -lock-timeout=5m destroy.tfplan

# ------------------------------------------------------------
# 15. Verify Terraform State
# ------------------------------------------------------------

echo "Verifying Terraform state..."

REMAINING_RESOURCES=$(terraform state list)

if [[ -z "$REMAINING_RESOURCES" ]]; then
    echo "Terraform state is empty."
else
    echo "WARNING: Terraform resources still exist:"
    echo "$REMAINING_RESOURCES"
    exit 1
fi

# ------------------------------------------------------------
# 16. Verify Azure Resources
# ------------------------------------------------------------

echo "Verifying Azure resource groups..."

az group list -o table

echo "Verifying remaining Azure resources..."

az resource list -o table

echo "Verifying remaining managed disks..."

az resource list \
    --resource-type Microsoft.Compute/disks \
    -o table

echo "Verifying remaining public IP addresses..."

az network public-ip list -o table

echo "Verifying remaining AKS clusters..."

az aks list -o table

echo "Verifying remaining container registries..."

az acr list -o table

echo "Checking NexCart DEV resource group..."

if [[ "$(az group exists --name "$RESOURCE_GROUP")" == "true" ]]; then
    echo "WARNING: DEV resource group still exists. Review before deleting manually."
    exit 1
fi

# ------------------------------------------------------------
# 17. Remove Local Terraform Plan Files
# ------------------------------------------------------------

rm -f dev.tfplan destroy.tfplan

# ------------------------------------------------------------
# 18. Optional Local Docker Cleanup
# ------------------------------------------------------------

if command -v docker >/dev/null 2>&1; then
    read -rp "Remove local NexCart image tags? (yes/no): " REMOVE_IMAGES
    if [[ "$REMOVE_IMAGES" == "yes" ]]; then
        docker image ls --format '{{.Repository}}:{{.Tag}}' | \
            awk -v acr="$ACR_NAME.azurecr.io/nexcart/" '($0 ~ /^nexcart\// || index($0, acr)==1) && $0 !~ /:<none>$/' | \
            while IFS= read -r image; do docker image rm "$image"; done
    fi
fi

# ------------------------------------------------------------
# 19. Cleanup Summary
# ------------------------------------------------------------

echo "=================================================="
echo "NexCart Infrastructure Cleanup Completed"
echo "=================================================="
echo "Review the remaining Azure resources listed above."
echo ""
echo "Retained resources:"
echo "  - Terraform backend (if previously configured)"
echo "  - Local Git repository"
echo "  - Local Docker images (unless optional cleanup selected)"
echo "  - GitLab Runner"
echo "  - SonarQube"
echo "=================================================="
