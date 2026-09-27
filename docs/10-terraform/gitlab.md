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


==========================

Yes. Your current `terraform_validate` is already correct and **we should not change it**.

Now replace only the current `terraform_plan` section and add `terraform_apply`.

### Updated `ci/terraform.yml`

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

  rules:
    - when: manual
      allow_failure: true


terraform_apply:
  stage: deploy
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
    - terraform apply -auto-approve tfplan

  rules:
    - when: manual
      allow_failure: false
```

### What changed

Your old Plan:

```yaml
- echo "Terraform plan will be enabled..."
```

is replaced with the real:

```bash
terraform init
terraform plan -var-file="environments/${TF_ENV}.tfvars" -out=tfplan
```

The generated `tfplan` is saved as an artifact:

```yaml
artifacts:
  paths:
    - terraform/${TF_CLOUD}/nexcart-infra/tfplan
```

Then Apply is added:

```text
terraform_plan
      ↓
    tfplan
      ↓
terraform_apply
```

### One important limitation right now

**Don't click Plan or Apply yet.**

Your validation pipeline works because it uses:

```bash
terraform init -backend=false
```

The new Plan/Apply uses:

```bash
terraform init
```

which requires the actual remote backend and cloud authentication.

So the next phase after this YAML change will be:

```text
Terraform Validate       ✅
       ↓
Terraform Plan           ⏳
       ↓
Remote Backend           ← configure
       ↓
Cloud Authentication    ← configure
       ↓
Terraform Apply         ⏳
```

Also, because `terraform_apply` uses the `tfplan` artifact, we will need to make the Plan → Apply artifact flow explicit when we make this production-ready; the current parallel matrix creates separate plan files per cloud/environment.

**For now, update `ci/terraform.yml` exactly as above. Then run locally:**

```bash
git diff -- ci/terraform.yml .gitlab-ci.yml
```

Don't push yet. Show me that diff and we'll check the CI structure before the next step.


=================

Yes, this `ci/terraform.yml` is structurally correct for the **Plan → Apply** stage. ✅

Your flow is now:

```text
validate
   ├── Azure ✅
   ├── AWS   ✅
   └── GCP   ✅
        ↓
plan
   ├── Azure → manual
   ├── AWS   → manual
   └── GCP   → manual
        ↓
deploy
   ├── Azure → manual
   ├── AWS   → manual
   └── GCP   → manual
```

### One important issue before pushing

Your `terraform_apply` job currently does:

```bash
terraform apply -auto-approve tfplan
```

but the `tfplan` is produced by `terraform_plan` and stored as an artifact. **Apply needs to download the correct plan artifact from its corresponding Plan job.**

With your `parallel: matrix`, we should make that Plan → Apply relationship explicit rather than relying on job ordering.

Also, `terraform init` in Plan/Apply will currently require:

* Remote backend
* Cloud credentials

which you haven't configured yet.

### So don't push this version yet.

The next change should be to make the pipeline:

```text
terraform_plan
      │
      │ artifacts: tfplan
      ↓
terraform_apply
      │
      └── uses exactly the same plan
```

And after that we'll configure:

```text
GitLab CI
   ↓
Cloud authentication
   ├── Azure
   ├── AWS
   └── GCP
   ↓
Remote Terraform State
```

**For now, your `terraform_validate` section is unchanged and correct.** Keep it exactly as it is.

The next step is to fix the **Plan → Apply artifact flow** before we push this CI change.
