## Next: ACR–AKS Integration using `AcrPull`

AKS ko Azure Container Registry se Docker images pull karne ki permission dene ke liye hum **Azure RBAC** use karenge.

### Step 1: Update `modules/aks/variables.tf`

Open:

```text
terraform/azure/nexc​art-infra/modules/aks/variables.tf
```

File ke end mein ye variable add karein:

```hcl
variable "acr_id" {
  description = "Azure Container Registry resource ID"
  type        = string
}
```

### Step 2: Update Root `main.tf`

Open:

```text
terraform/azure/nexc​art-infra/main.tf
```

Existing `module "aks"` block mein ye line add karein:

```hcl
acr_id = module.acr.acr_id
```

Aapka AKS module block is tarah dikhega:

```hcl
module "aks" {
  source = "./modules/aks"

  environment         = var.environment
  location            = var.location
  resource_group_name = module.network.resource_group_name
  aks_subnet_id       = module.network.aks_subnet_id
  acr_id              = module.acr.acr_id

  cluster_name       = "nexcart-${var.environment}-aks"
  kubernetes_version = null
  node_count         = 2
  vm_size            = "Standard_D4s_v5"

  tags = var.tags
}
```

### Step 3: Update `modules/aks/main.tf`

Open:

```text
terraform/azure/nexcart-infra/modules/aks/main.tf
```

File ke end mein ye resource add karein:

```hcl
resource "azurerm_role_assignment" "acr_pull" {
  scope                = var.acr_id
  role_definition_name = "AcrPull"
  principal_id         = azurerm_kubernetes_cluster.main.kubelet_identity[0].object_id

  skip_service_principal_aad_check = true
}
```

### Step 4: Validate

Root Terraform folder se run karein:

```bash
terraform fmt
terraform validate
```

Expected output:

```text
Success! The configuration is valid.
```

**Result:** AKS ke kubelet identity ko ACR par `AcrPull` permission milegi, jisse AKS ACR se container images pull kar sakega.

> Note: Actual permission assignment `terraform apply` ke time hoga.
