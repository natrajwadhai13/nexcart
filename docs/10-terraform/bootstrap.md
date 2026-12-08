## Step 1: Create Terraform Backend Bootstrap Folder

Backend resources must be created **before** using the Azure Remote Backend.

Create this folder:

```text
terraform/azure/bootstrap/
```

Create this file inside it:

```text
terraform/azure/bootstrap/main.tf
```

Add:

```hcl
resource "azurerm_resource_group" "tfstate" {
  name     = "rg-nexcart-tfstate"
  location = var.location

  tags = {
    Project   = "NexCart"
    Purpose   = "Terraform State"
    ManagedBy = "Terraform"
  }
}

resource "azurerm_storage_account" "tfstate" {
  name                     = var.storage_account_name
  resource_group_name      = azurerm_resource_group.tfstate.name
  location                 = azurerm_resource_group.tfstate.location
  account_tier             = "Standard"
  account_replication_type = "LRS"

  min_tls_version                 = "TLS1_2"
  allow_nested_items_to_be_public = false
  shared_access_key_enabled       = true

  tags = {
    Project   = "NexCart"
    Purpose   = "Terraform State"
    ManagedBy = "Terraform"
  }
}

resource "azurerm_storage_container" "tfstate" {
  name                  = "tfstate"
  storage_account_id    = azurerm_storage_account.tfstate.id
  container_access_type = "private"
}
```

### Important

* Ye code abhi sirf likhna hai.
* Azure Subscription ID ke bina `apply` nahi karna hai.
* Bootstrap ke liye abhi `backend "azurerm"` configure nahi karna hai.
* Bootstrap resources ka state initially local rahega.

File create karne ke baad batayein. Next hum `bootstrap/variables.tf` banayenge.

======================

## Next Step: Create `bootstrap/variables.tf`

Create/open this file:

```text
terraform/azure/bootstrap/variables.tf
```

Add the following code:

```hcl
variable "location" {
  description = "Azure region for Terraform state resources"
  type        = string
  default     = "centralindia"
}

variable "storage_account_name" {
  description = "Globally unique Azure Storage Account name"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]{3,24}$", var.storage_account_name))
    error_message = "Storage account name must contain only lowercase letters and numbers, with 3 to 24 characters."
  }
}
```

### Save and continue

Next, we will create:

```text
terraform/azure/bootstrap/provider.tf
```

This will configure the Azure provider for the bootstrap resources.
=====================

## Next Step: Create `bootstrap/provider.tf`

Create/open:

```text
terraform/azure/bootstrap/provider.tf
```

Add:

```hcl
terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}
}
```

### Validate Bootstrap Configuration

Run these commands from the bootstrap folder:

```bash
cd terraform/azure/bootstrap

terraform init
terraform fmt
terraform validate
```

Expected output:

```text
Success! The configuration is valid.
```

**Next:** We will create `bootstrap/outputs.tf` to display the Resource Group and Storage Account details.

==========================

## Next Step: Create `bootstrap/outputs.tf`

Create/open:

```text
terraform/azure/bootstrap/outputs.tf
```

Add this code:

```hcl
output "resource_group_name" {
  description = "Terraform state Resource Group name"
  value       = azurerm_resource_group.tfstate.name
}

output "storage_account_name" {
  description = "Terraform state Storage Account name"
  value       = azurerm_storage_account.tfstate.name
}

output "storage_container_name" {
  description = "Terraform state Storage Container name"
  value       = azurerm_storage_container.tfstate.name
}
```

### Validate

From the bootstrap folder, run:

```bash
terraform fmt
terraform validate
```

Expected result:

```text
Success! The configuration is valid.
```

Next, we will create **`bootstrap/terraform.tfvars`** with a placeholder Storage Account name.
=======================

## Next Step: Create `bootstrap/terraform.tfvars`

Create/open this file:

```text
terraform/azure/bootstrap/terraform.tfvars
```

Add:

```hcl
location = "centralindia"

storage_account_name = "stnexcarttfstate001"
```

### Important

Azure Storage Account name must be:

* Globally unique
* Lowercase only
* 3–24 characters
* Without hyphens or special characters

`stnexcarttfstate001` may already be taken. Later, we can change it to a unique name.

### Validate the complete Bootstrap code

From the bootstrap folder, run:

```bash
terraform fmt
terraform validate
```

Do **not** run `terraform apply` yet because you do not have the Azure Subscription ID.

Next, we will create **`bootstrap/versions.tf`** to keep Terraform version configuration separate and clean.
==========================

