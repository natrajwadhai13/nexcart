# **Automated Infrastructure Cleanup**

Create a Bash script to automatically remove NexCart application deployments, monitoring components, Kubernetes resources and Azure infrastructure after practice.

**File:** `cleanup.sh`

```
#!/bin/bash

set -euo pipefail

# --------------------------------------------------
# Configuration
# --------------------------------------------------

RESOURCE_GROUP="rg-nexcart-dev"
AKS_NAME="nexcart-dev-aks"
ACR_NAME="nexcartdevacr"
NAMESPACE="nexcart-dev"
RELEASE_NAME="nexcart"

TF_DIR="$HOME/nexcart/terraform/azure/nexcart-infra"

# --------------------------------------------------
# Confirmation
# --------------------------------------------------

echo "WARNING: This will destroy NexCart DEV infrastructure."
read -rp "Type DELETE to continue: " CONFIRM

if [[ "$CONFIRM" != "DELETE" ]]; then
    echo "Cleanup cancelled."
    exit 0
fi

# --------------------------------------------------
# Verify Azure and Terraform
# --------------------------------------------------

az account show -o table

cd "$TF_DIR"

terraform init
terraform validate

# --------------------------------------------------
# Connect to AKS
# --------------------------------------------------

az aks get-credentials --resource-group "$RESOURCE_GROUP" --name "$AKS_NAME" --overwrite-existing

# --------------------------------------------------
# Remove Monitoring Stack
# --------------------------------------------------

echo "Removing monitoring components..."

if helm status monitoring -n monitoring >/dev/null 2>&1; then
    helm uninstall monitoring -n monitoring --wait
fi

kubectl delete namespace monitoring --ignore-not-found=true --timeout=300s

# --------------------------------------------------
# Remove NexCart Application
# --------------------------------------------------

echo "Removing NexCart application..."

if helm status "$RELEASE_NAME" -n "$NAMESPACE" >/dev/null 2>&1; then
    helm uninstall "$RELEASE_NAME" -n "$NAMESPACE" --wait
fi

kubectl delete namespace "$NAMESPACE" --ignore-not-found=true --timeout=300s

# --------------------------------------------------
# Remove Certificate Management
# --------------------------------------------------

echo "Removing certificate management..."

kubectl delete clusterissuer letsencrypt-staging letsencrypt-prod --ignore-not-found=true

if helm status cert-manager -n cert-manager >/dev/null 2>&1; then
    helm uninstall cert-manager -n cert-manager --wait
fi

kubectl delete namespace cert-manager --ignore-not-found=true --timeout=300s

# --------------------------------------------------
# Destroy Azure Infrastructure
# --------------------------------------------------

echo "Generating Terraform destroy plan..."

terraform plan -destroy -var-file=environments/dev.tfvars -out=destroy.tfplan

echo "Review the destroy plan before proceeding."

read -rp "Type DESTROY to apply the plan: " DESTROY_CONFIRM

if [[ "$DESTROY_CONFIRM" != "DESTROY" ]]; then
    echo "Infrastructure destruction cancelled."
    exit 0
fi

terraform apply destroy.tfplan

# --------------------------------------------------
# Verify Cleanup
# --------------------------------------------------

echo "Verifying Terraform state..."

terraform state list

echo "Verifying Azure resource groups..."

az group list -o table

echo "Verifying remaining managed disks..."

az disk list -o table

echo "Verifying remaining public IP addresses..."

az network public-ip list -o table

# --------------------------------------------------
# Remove Local Plan Files
# --------------------------------------------------

rm -f dev.tfplan destroy.tfplan

echo "=========================================="
echo "NexCart Infrastructure Cleanup Completed"
echo "=========================================="
```

## **1. Update Terraform directory path**

Modify `TF_DIR` according to your actual project location.

```
TF_DIR="$HOME/nexcart/terraform/azure/nexcart-infra"
```

## **2. Provide execution permission**

```
chmod +x cleanup.sh
```

## **3. Execute cleanup script**

```
./cleanup.sh
```

## **4. Cleanup sequence**

1. Verify Azure authentication and Terraform
2. Remove Prometheus, Grafana and Alertmanager
3. Uninstall NexCart Helm deployment
4. Delete application namespaces and PVCs
5. Remove Gateway API application resources and certificates
6. Generate Terraform destroy plan
7. Destroy AKS, ACR, VNet, NSG and managed infrastructure
8. Verify remaining Azure resources

## **5. Resources retained**

| Resource                         | Action  |
| -------------------------------- | ------- |
| `rg-nexcart-dev`                 | Destroy |
| `nexcart-dev-aks`                | Destroy |
| `nexcartdevacr`                  | Destroy |
| `vnet-nexcart-dev`               | Destroy |
| `nsg-nexcart-dev-aks`            | Destroy |
| `rg-nexcart-tfstate`             | Retain  |
| `stnexcarttfstate`               | Retain  |
| Terraform remote state container | Retain  |
| External DNS zone                | Retain  |
| `NetworkWatcherRG`               | Retain  |

## **6. Recommended script location**

```
nexcart/
├── terraform/
├── helm/
├── monitoring/
└── scripts/
    └── cleanup.sh
```

**Important notes:**

- This script is intended for a dedicated DEV practice cluster, not a shared or production cluster.
- Deleting ACR also deletes its stored Docker images.
- Namespace deletion removes PVCs; verify whether underlying Azure disks remain.
- Terraform backend storage is intentionally retained for future deployments.
- Separately created DNS resources and orphaned Azure resources require manual verification.
- The script has not been executed against your environment. Review the directory path, Azure subscription and Terraform destroy plan before proceeding.