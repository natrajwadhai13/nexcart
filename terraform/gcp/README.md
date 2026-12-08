# NexCart GCP Terraform

Reusable Terraform foundation for NexCart.

## Components

- VPC
- GKE subnet
- Secondary ranges for Pods and Services
- Cloud Router
- Cloud NAT
- IAM/service account
- Artifact Registry
- Private GKE nodes
- Workload Identity
- GKE autoscaling
- Dev/Staging/Prod tfvars
- GCS remote state bootstrap

## Directory

```text
terraform/gcp/
├── bootstrap/
└── nexcart-infra/
    ├── backend.tf
    ├── provider.tf
    ├── variables.tf
    ├── versions.tf
    ├── main.tf
    ├── outputs.tf
    ├── environments/
    │   ├── dev.tfvars
    │   ├── staging.tfvars
    │   └── prod.tfvars
    └── modules/
        ├── network/
        ├── security/
        ├── artifact-registry/
        └── gke/
```

## What to change

### 1. Bootstrap

Copy:

```text
terraform.tfvars.example
```

to:

```text
terraform.tfvars
```

Set:

```hcl
project_id        = "YOUR-GCP-PROJECT-ID"
state_bucket_name = "YOUR-GLOBALLY-UNIQUE-BUCKET-NAME"
```

Do not commit `terraform.tfvars`.

### 2. Environment files

Update `project_id` in:

```text
environments/dev.tfvars
environments/staging.tfvars
environments/prod.tfvars
```

Review CIDRs and machine sizes before apply.

### 3. Remote backend

After bootstrap creates the GCS bucket, configure `nexcart-infra/backend.tf`:

```hcl
terraform {
  backend "gcs" {
    bucket = "YOUR-REAL-STATE-BUCKET"
    prefix = "nexcart/dev"
  }
}
```

Use separate prefixes for staging and prod.

## Authentication

For local development:

```bash
gcloud auth login
gcloud auth application-default login
gcloud config set project YOUR-GCP-PROJECT-ID
gcloud auth application-default set-quota-project YOUR-GCP-PROJECT-ID
```

Verify:

```bash
gcloud config get-value project
gcloud auth application-default print-access-token
```

## Bootstrap commands

```bash
cd terraform/gcp/bootstrap
terraform init
terraform fmt
terraform validate
terraform plan
terraform apply
```

## Main infrastructure commands

```bash
cd terraform/gcp/nexcart-infra

terraform init
terraform fmt -recursive
terraform validate
```

Dev:

```bash
terraform plan -var-file="environments/dev.tfvars"
terraform apply -var-file="environments/dev.tfvars"
```

Staging:

```bash
terraform plan -var-file="environments/staging.tfvars"
terraform apply -var-file="environments/staging.tfvars"
```

Prod:

```bash
terraform plan -var-file="environments/prod.tfvars"
terraform apply -var-file="environments/prod.tfvars"
```

## GKE access

After apply:

```bash
gcloud container clusters get-credentials nexcart-dev-gke \
  --region asia-south1 \
  --project YOUR-GCP-PROJECT-ID
```

Verify:

```bash
kubectl get nodes
kubectl get pods -A
```

## State

Do not commit:

```text
.terraform/
*.tfstate
*.tfstate.*
terraform.tfvars
```

Commit:

```text
*.tf
terraform.tfvars.example
README.md
```

## Production review

Before a real production deployment, review:

- GKE private endpoint strategy
- Master authorized networks
- Cloud KMS
- Secret Manager
- VPC Service Controls where applicable
- Cloud Armor
- Cloud Logging and Monitoring
- Backup/DR
- IAM least privilege
- Artifact Registry access
- GKE release channel/version
- Node sizing and autoscaling
- NAT and egress cost
- Organization policies

This repository is a reusable production-oriented foundation; production approval should be based on the actual organization's security, networking, and compliance requirements.
