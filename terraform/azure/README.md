## Next Step: Azure Terraform Documentation

Create:

```text
terraform/azure/README.md
```

Add this:

````markdown
# NexCart Azure Infrastructure

This Terraform configuration provisions the Azure infrastructure required for the NexCart application.

## Structure

```text
azure/
├── bootstrap/
│   ├── main.tf
│   ├── provider.tf
│   ├── variables.tf
│   ├── outputs.tf
│   ├── terraform.tfvars
│   └── terraform.tfvars.example
│
└── nexcart-infra/
    ├── backend.tf
    ├── provider.tf
    ├── variables.tf
    ├── versions.tf
    ├── main.tf
    ├── environments/
    │   ├── dev.tfvars
    │   ├── staging.tfvars
    │   └── prod.tfvars
    │
    └── modules/
        ├── network/
        ├── security/
        ├── acr/
        └── aks/
````

## Terraform Modules

### Network

Creates:

* Resource Group
* Virtual Network
* AKS subnet
* Private Endpoint subnet

### Security

Creates:

* Network Security Group

### ACR

Creates:

* Azure Container Registry

### AKS

Creates:

* Azure Kubernetes Service
* System node pool
* Managed Identity
* Azure CNI networking
* Kubernetes RBAC

### ACR and AKS Integration

AKS kubelet identity receives:

```text
AcrPull
```

permission on the Azure Container Registry.

## Environments

Environment-specific values are maintained through:

```text
environments/dev.tfvars
environments/staging.tfvars
environments/prod.tfvars
```

Example:

```bash
terraform plan -var-file="environments/dev.tfvars"
```

## Remote State

Terraform state will be stored in:

```text
Azure Storage Account
        ↓
Blob Container
        ↓
Terraform State File
```

The backend resources are created separately using the `bootstrap` configuration.

## Deployment Flow

```text
Bootstrap
    ↓
Azure Storage Account
    ↓
Remote Terraform State
    ↓
Terraform Infrastructure
    ↓
Network
    ↓
Security
    ↓
ACR
    ↓
AKS
    ↓
ACR → AKS AcrPull
```

> Azure Subscription ID and authentication are required before applying the infrastructure.

````

Save the file.

### Current Azure Terraform status

```text
Network              ✅
Security             ✅
ACR                  ✅
AKS                  ✅
ACR → AKS AcrPull    ✅
Bootstrap            ✅ Code
Remote Backend       ⏳ Apply later
````
