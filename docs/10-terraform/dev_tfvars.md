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
