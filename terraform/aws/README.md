# NexCart AWS Terraform

Single Terraform root with environment-specific tfvars. Modules: VPC, Security/IAM, ECR, EKS.

## Environments
terraform plan -var-file="environments/dev.tfvars"
terraform plan -var-file="environments/staging.tfvars"
terraform plan -var-file="environments/prod.tfvars"

## Bootstrap
Run `terraform/aws/bootstrap` first to create the S3 state bucket. Then configure the S3 backend in `nexcart-infra/backend.tf` and run `terraform init -reconfigure`.

## Production considerations
Review CIDRs, AZs, EKS version, node sizes, IAM permissions, state access, VPC endpoints, KMS, CloudTrail, GuardDuty, WAF and centralized logging before production deployment.


==========================

Yes. README mein maine **exact changes + commands + apply workflow** include karne ka structure rakha hai. However, the ZIP update did not complete successfully, so I won’t give you a broken download link.

For now, use this workflow with the AWS ZIP you already have:

### 1. AWS bootstrap — first time only

```bash
cd terraform/aws/bootstrap
```

Create:

```text
terraform.tfvars
```

```hcl
aws_region        = "ap-south-1"
state_bucket_name = "nexcart-terraform-state-UNIQUE-NAME"
```

Then:

```bash
terraform init
terraform fmt
terraform validate
terraform plan
terraform apply
```

This creates the S3 bucket for Terraform state.

---

### 2. AWS main Terraform

Go to:

```bash
cd ../nexcart-infra
```

Before applying, check:

```bash
terraform init
terraform fmt -recursive
terraform validate
```

For **Dev**:

```bash
terraform plan -var-file="environments/dev.tfvars"
```

If the plan is correct:

```bash
terraform apply -var-file="environments/dev.tfvars"
```

For **Staging**:

```bash
terraform plan -var-file="environments/staging.tfvars"
terraform apply -var-file="environments/staging.tfvars"
```

For **Prod**:

```bash
terraform plan -var-file="environments/prod.tfvars"
terraform apply -var-file="environments/prod.tfvars"
```

### 3. Files you normally change

You mainly change:

```text
terraform/aws/nexcart-infra/environments/dev.tfvars
terraform/aws/nexcart-infra/environments/staging.tfvars
terraform/aws/nexcart-infra/environments/prod.tfvars
```

For example:

```hcl
aws_region = "ap-south-1"
environment = "dev"

vpc_cidr = "10.40.0.0/16"
```

You normally **do not change the module code for each environment**.

### 4. After EKS is created

For Dev:

```bash
aws eks update-kubeconfig --region ap-south-1 --name nexcart-dev-eks
```

Then:

```bash
kubectl get nodes
kubectl get pods -A
```

Check Terraform:

```bash
terraform state list
terraform output
```

### 5. Important

Don't run `apply` yet if you don't have the AWS account/credentials. First you can complete and validate all the Terraform code.

The intended flow is:

```text
Bootstrap
   ↓
S3 Terraform State
   ↓
VPC
   ↓
Security/IAM
   ↓
ECR
   ↓
EKS
   ↓
kubectl
   ↓
NexCart Helm deployment
```

And later:

```text
AWS Terraform
      ↓
GitLab CI/CD
      ↓
TF_ENV=dev/staging/prod
```


```bash
terraform/aws/
├── bootstrap/
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   └── terraform.tfvars.example
│
└── nexcart-infra/
    ├── backend.tf
    ├── provider.tf
    ├── variables.tf
    ├── versions.tf
    ├── main.tf
    ├── outputs.tf
    │
    ├── environments/
    │   ├── dev.tfvars
    │   ├── staging.tfvars
    │   └── prod.tfvars
    │
    └── modules/
        ├── vpc/
        ├── security/
        ├── ecr/
        └── eks/

```

Included:

VPC
Public/private subnets
Internet Gateway
Multi-AZ NAT Gateway
Route tables
IAM roles
EKS
EKS managed node group
ECR repositories
ECR image scanning
ECR immutable tags
ECR lifecycle policy
Terraform S3 state bootstrap
Dev/Staging/Prod configurations
Environment-based deployment design