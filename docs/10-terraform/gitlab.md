Yes. Ab **GitLab CI/CD for Terraform** implement karte hain, same reusable design ke saath.

## Step 1 — Terraform GitLab Pipeline

Aapke project root mein already `.gitlab-ci.yml` hai, isliye usko overwrite nahi karenge. Terraform ke jobs usi existing pipeline mein add karenge.

First create a separate file:

```text
.gitlab/ci/terraform.yml
```

Add:

```yaml
terraform_validate:
  stage: validate
  image:
    name: hashicorp/terraform:1.13
    entrypoint: [""]
  parallel:
    matrix:
      - TF_CLOUD: "azure"
        TF_ENV: "dev"
      - TF_CLOUD: "aws"
        TF_ENV: "dev"
      - TF_CLOUD: "gcp"
        TF_ENV: "dev"
  script:
    - cd terraform/${TF_CLOUD}/nexcart-infra
    - terraform init -backend=false
    - terraform fmt -check -recursive
    - terraform validate

terraform_plan:
  stage: plan
  image:
    name: hashicorp/terraform:1.13
    entrypoint: [""]
  parallel:
    matrix:
      - TF_CLOUD: "azure"
        TF_ENV: "dev"
      - TF_CLOUD: "aws"
        TF_ENV: "dev"
      - TF_CLOUD: "gcp"
        TF_ENV: "dev"
  script:
    - cd terraform/${TF_CLOUD}/nexcart-infra
    - terraform init
    - terraform plan -var-file="environments/${TF_ENV}.tfvars" -out=tfplan
  artifacts:
    paths:
      - terraform/${TF_CLOUD}/nexcart-infra/tfplan
    expire_in: 1 day
```

### But ek important point

Aapke current Terraform backend configurations **actual Azure/AWS/GCP credentials/state backend ke bina apply ke liye ready nahi hain**.

Isliye abhi hum pipeline ko:

```text
validate
   ↓
plan
```

tak build karenge.

**Apply job abhi add nahi karenge.**

---

## Step 2 — Existing `.gitlab-ci.yml`

Aapke root:

```text
.gitlab-ci.yml
```

mein `include` add karna hoga:

```yaml
include:
  - local: ".gitlab/ci/terraform.yml"
```

Agar aapke existing `.gitlab-ci.yml` mein already `include:` section hai, to usi section mein ye line add karni hai.

### Result

```text
.gitlab-ci.yml
        |
        +---- existing application pipeline
        |
        +---- .gitlab/ci/terraform.yml
                    |
                    +---- Terraform Validate
                    |
                    +---- Terraform Plan
```

---

## Step 3 — GitLab Pipeline Environment Selection

Later hum isko manually selectable banayenge:

```text
TF_CLOUD = azure / aws / gcp
TF_ENV   = dev / staging / prod
```

Example:

```bash
TF_CLOUD=azure
TF_ENV=dev
```

Pipeline automatically:

```text
terraform/azure/nexcart-infra/
        +
environments/dev.tfvars
```

use karegi.

Similarly:

```text
TF_CLOUD=aws
TF_ENV=staging
```

will use:

```text
terraform/aws/nexcart-infra/environments/staging.tfvars
```

This is exactly the reusable architecture we wanted.

### Next step

Pehle `.gitlab/ci/terraform.yml` create karke ye code paste karein. Uske baad hum **root `.gitlab-ci.yml` mein include** add karenge, phir GitLab CI YAML validation karenge.
