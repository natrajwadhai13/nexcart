## Next Step: Create `dev.tfvars` for All Clouds

These files will contain environment-specific values for the **development environment**.

> ⚠️ Do not add real passwords, access keys, or secrets to Git.

---

### 1. Azure — `dev.tfvars`

Create this file:

```text
terraform/azure/nexcart-infra/environments/dev/dev.tfvars
```

```hcl
subscription_id = "YOUR-AZURE-SUBSCRIPTION-ID"
environment     = "dev"
```

---

### 2. AWS — `dev.tfvars`

Create:

```text
terraform/aws/nexcart-infra/environments/dev/dev.tfvars
```

```hcl
aws_region  = "ap-south-1"
environment = "dev"
```

---

### 3. GCP — `dev.tfvars`

Create:

```text
terraform/gcp/nexcart-infra/environments/dev/dev.tfvars
```

```hcl
project_id = "YOUR-GCP-PROJECT-ID"
region     = "asia-south1"
zone       = "asia-south1-a"
```

---

### Validate Using the Variable Files

From each cloud's root directory, run:

#### Azure

```powershell
terraform plan -var-file="environments/dev/dev.tfvars"
```

#### AWS

```powershell
terraform plan -var-file="environments/dev/dev.tfvars"
```

#### GCP

```powershell
terraform plan -var-file="environments/dev/dev.tfvars"
```

### Expected Result

Terraform may show:

```text
No changes. Infrastructure is up-to-date.
```

Or:

```text
No changes. Your configuration matches the existing resources.
```

Since we have not created any infrastructure resources yet, Terraform may show that **0 resources will be added, changed, or destroyed**.

**Do not run `terraform apply` yet.** Next, we will create the cloud-specific **network modules** for Azure, AWS, and GCP.

=============================

# Next Step: Create the Azure Environment Configuration

Now we will connect the **Azure network module** to the `dev` environment.

## 1. Environment Structure

Create these files:

```text
terraform/azure/nexcart-infra/environments/dev/
├── main.tf
├── variables.tf
└── outputs.tf
```

### Why are these files required?

The `modules/network` folder contains reusable infrastructure code.

The `environments/dev` folder provides the actual values for the development environment and calls the network module.

```text
environments/dev/main.tf
        │
        ▼
modules/network/main.tf
        │
        ▼
Azure VNet + Subnets
```

---

## 2. `environments/dev/main.tf`

File:

```text
terraform/azure/nexcart-infra/environments/dev/main.tf
```

```hcl
module "network" {
  source = "../../modules/network"

  environment                  = var.environment
  location                     = var.location
  vnet_address_space           = var.vnet_address_space
  aks_subnet_prefix            = var.aks_subnet_prefix
  private_endpoint_subnet_prefix = var.private_endpoint_subnet_prefix

  tags = var.tags
}
```

### Explanation

| Block                            | Purpose                                   |
| -------------------------------- | ----------------------------------------- |
| `module "network"`               | Calls the reusable network module         |
| `source`                         | Points to the network module location     |
| `environment`                    | Specifies `dev`, `staging`, or `prod`     |
| `location`                       | Defines the Azure region                  |
| `vnet_address_space`             | Defines the VNet CIDR range               |
| `aks_subnet_prefix`              | Defines the AKS subnet range              |
| `private_endpoint_subnet_prefix` | Defines the Private Endpoint subnet range |
| `tags`                           | Adds common resource tags                 |

---

## 3. `environments/dev/variables.tf`

File:

```text
terraform/azure/nexcart-infra/environments/dev/variables.tf
```

```hcl
variable "environment" {
  description = "Environment name"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "vnet_address_space" {
  description = "VNet CIDR range"
  type        = string
}

variable "aks_subnet_prefix" {
  description = "AKS subnet CIDR range"
  type        = string
}

variable "private_endpoint_subnet_prefix" {
  description = "Private Endpoint subnet CIDR range"
  type        = string
}

variable "tags" {
  description = "Common resource tags"
  type        = map(string)
  default     = {}
}
```

---

## 4. `environments/dev/outputs.tf`

File:

```text
terraform/azure/nexcart-infra/environments/dev/outputs.tf
```

```hcl
output "resource_group_name" {
  description = "Azure Resource Group name"
  value       = module.network.resource_group_name
}

output "vnet_name" {
  description = "Azure VNet name"
  value       = module.network.vnet_name
}

output "aks_subnet_id" {
  description = "AKS subnet ID"
  value       = module.network.aks_subnet_id
}

output "private_endpoint_subnet_id" {
  description = "Private Endpoint subnet ID"
  value       = module.network.private_endpoint_subnet_id
}
```

### Why are outputs needed?

These outputs show the values returned by the network module.

Later, the **AKS module** can use:

```hcl
module.network.aks_subnet_id
```

to deploy AKS into the correct subnet.

---

## 5. Update `dev.tfvars`

Open:

```text
terraform/azure/nexcart-infra/environments/dev/dev.tfvars
```

Replace its contents with:

```hcl
subscription_id = "YOUR-AZURE-SUBSCRIPTION-ID"

environment = "dev"

location = "centralindia"

vnet_address_space            = "10.10.0.0/16"
aks_subnet_prefix             = "10.10.1.0/24"
private_endpoint_subnet_prefix = "10.10.2.0/24"

tags = {
  Project     = "NexCart"
  Environment = "dev"
  ManagedBy   = "Terraform"
}
```

> Keep your real Azure subscription ID private. Do not commit it if your repository is public.

---

## 6. Validate the Environment

From the Azure root directory:

```powershell
cd terraform/azure/nexcart-infra

terraform init
terraform fmt -recursive
terraform validate
```

Then run:

```powershell
terraform plan -chdir=environments/dev -var-file="dev.tfvars"
```

### Expected result

Terraform should show a plan to create:

* 1 Resource Group
* 1 Virtual Network
* 2 Subnets
* 1 Internet Gateway equivalent is **not required in Azure**

⚠️ **Do not run `terraform apply` yet.**

We will first complete the environment configuration for AWS and GCP and then review the network design before creating cloud resources.

=================================

