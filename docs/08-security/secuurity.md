

**Next major phase: Phase 7 — Security**

We'll move into:

```text
NexCart
  │
  ├── SonarQube / SAST
  ├── OWASP Dependency-Check
  ├── Gitleaks
  ├── Trivy
  ├── OWASP ZAP
  ├── Nexus Repository
  └── Fortify (enterprise/optional)
```

==========================

Absolutely. **Phase 7 — Security** is where we start making NexCart look like a real enterprise DevOps project.

Since your priority is **DevOps/CI-CD rather than application development**, we will focus on integrating security tools into the pipeline and Kubernetes workflow.

# Phase 7 — Security

## 7.1 Security architecture

Our target pipeline will become:

```text
Developer
   │
   ▼
GitLab
   │
   ▼
GitLab CI/CD
   │
   ├── 1. Secret Scan
   │       └── Gitleaks
   │
   ├── 2. Code Quality / SAST
   │       └── SonarQube
   │
   ├── 3. Dependency Scan
   │       └── OWASP Dependency-Check
   │
   ├── 4. Build
   │       └── Docker
   │
   ├── 5. Container Scan
   │       └── Trivy
   │
   ├── 6. Push
   │       └── ACR
   │
   └── 7. DAST
           └── OWASP ZAP
                 │
                 ▼
              Argo CD
                 │
                 ▼
                AKS
```

We'll also have:

```text
Kubernetes
    │
    ├── Secrets
    ├── ServiceAccounts
    ├── RBAC
    ├── SecurityContext
    ├── NetworkPolicy
    └── Azure Key Vault
```

---

# 7.2 Security tools we'll use

| Tool                       | Purpose                              | Where     |
| -------------------------- | ------------------------------------ | --------- |
| **Gitleaks**               | Secret detection                     | Git/CI    |
| **SonarQube**              | Code quality + SAST                  | CI        |
| **OWASP Dependency-Check** | Dependency vulnerabilities           | CI        |
| **Trivy**                  | Container/image scanning             | CI        |
| **OWASP ZAP**              | Dynamic application security testing | CI        |
| **Nexus Repository**       | Artifact repository                  | CI        |
| **Fortify**                | Enterprise SAST                      | Optional  |
| **Azure Key Vault**        | Secret management                    | Azure/AKS |

### Important distinction

**Nexus is not a security scanner.**

It is primarily an **artifact/package repository**.

For example:

```text
Maven artifacts
npm packages
Docker images
```

can be stored in Nexus Repository.

---

# 7.3 First security task — Gitleaks

We'll start with **Gitleaks** because it is simple, useful and directly relevant to your GitLab project.

It detects accidentally committed secrets such as:

```text
passwords
API keys
tokens
cloud credentials
private keys
connection strings
```

For NexCart, this is particularly important because we currently have lab credentials such as:

```text
nexc art123
```

inside some Kubernetes configuration.

These are **dummy lab credentials**, but we should use this opportunity to fix the architecture properly.

---

# 7.4 First change — protect Kubernetes secrets

Currently you have:

```text
kubernetes/secrets.yaml
```

containing credentials.

For the lab, Kubernetes Secret itself works, but storing actual secret values in Git is not a good production practice.

Eventually our architecture will become:

```text
GitLab
   │
   │ no real secrets
   ▼
Helm
   │
   ▼
AKS
   │
   ▼
Azure Key Vault
   │
   ▼
Application
```

For now, **don't remove `secrets.yaml` yet**. We'll first demonstrate Gitleaks and then progressively replace this with Key Vault in Phase 11.

---

# 7.5 Install Gitleaks on Ubuntu

On your `k8s-master` VM:

```bash
gitleaks version
```

If it is already installed, you'll get the version.

If not, check:

```bash
which gitleaks
```

We don't need to install it immediately if we're going to run it through GitLab CI, but having it locally is useful for development.

---

# 7.6 Add Gitleaks to GitLab CI

Open:

```text
/home/devops/nexcart/.gitlab-ci.yml
```

We'll add a security stage.

Change:

```yaml
stages:
  - validate
  - test
  - build
```

to:

```yaml
stages:
  - validate
  - test
  - security
  - build
```

Then add:

```yaml
gitleaks:
  stage: security
  image:
    name: zricethezav/gitleaks:latest
    entrypoint: [""]
  script:
    - gitleaks detect --source . --verbose --redact
```

So the flow becomes:

```text
validate
   ↓
test
   ↓
security
   └── Gitleaks
   ↓
build
```

---

# 7.7 What Gitleaks does

The command:

```bash
gitleaks detect --source . --verbose --redact
```

means:

```text
--source .
    scan current repository

--verbose
    detailed output

--redact
    don't expose detected secret values in logs
```

If no secrets are detected:

```text
exit code 0
```

and the GitLab job passes.

If a real secret is detected:

```text
exit code != 0
```

and the pipeline fails.

That's exactly what we want.

---

# 7.8 But there's an issue in NexCart

Because your repository contains:

```text
kubernetes/secrets.yaml
```

with:

```yaml
POSTGRES_PASSWORD: "nexc art123"
MYSQL_PASSWORD: "nexc art123"
MONGODB_PASSWORD: "nexc art123"
```

Gitleaks **may or may not classify these particular dummy values as secrets** depending on its detectors.

We should not rely on that.

The production principle is:

> **Real secrets should never be committed to Git.**

So later we'll change this to something like:

```text
GitLab
   │
   ├── Code
   ├── Helm
   └── Kubernetes manifests
          │
          │ no passwords
          ▼
       AKS
          │
          ▼
    Azure Key Vault
```

---

# 7.9 Security phase roadmap

We'll do Phase 7 in this order:

### 7.1 Gitleaks

```text
Git repository
      ↓
Secret scanning
```

### 7.2 SonarQube

```text
Source code
     ↓
SAST
     ↓
bugs
vulnerabilities
code smells
security hotspots
```

### 7.3 OWASP Dependency-Check

Scan:

```text
pom.xml
package.json
Python dependencies
```

for vulnerable dependencies.

### 7.4 Trivy

After Docker build:

```text
Docker Image
      ↓
    Trivy
      ↓
OS vulnerabilities
Library vulnerabilities
Misconfigurations
Secrets
```

### 7.5 OWASP ZAP

After deployment:

```text
Running NexCart
      ↓
    OWASP ZAP
      ↓
   DAST
```

### 7.6 Kubernetes security

We'll implement:

```text
ServiceAccount
RBAC
SecurityContext
NetworkPolicy
Pod security
```

### 7.7 Secret management

Finally:

```text
Azure Key Vault
       ↓
AKS Workload Identity
       ↓
Secrets Store CSI Driver
       ↓
NexCart
```

---

# Today's target

Don't install everything at once.

We'll build it progressively:

```text
Phase 7
   │
   ├── 7.1 Gitleaks       ← START
   ├── 7.2 SonarQube
   ├── 7.3 Dependency Check
   ├── 7.4 Trivy
   ├── 7.5 OWASP ZAP
   ├── 7.6 Kubernetes Security
   └── 7.7 Key Vault
```

### Start with this

On Ubuntu run:

```bash
cd /home/devops/nexcart

gitleaks version
```

If you get **command not found**, just paste that output. We'll install it and then add the **Gitleaks GitLab CI job**.

==========================

That's fine — Gitleaks is **not installed yet**.

Since Ubuntu itself is offering the package, let's use the simplest approach.

### Step 1 — Install Gitleaks

Run:

```bash
apt update
apt install -y gitleaks
```

Then verify:

```bash
gitleaks version
```

You should get a version number, for example:

```text
gitleaks version 8.x.x
```

### Step 2 — Scan NexCart locally

After installation:

```bash
cd /home/devops/nexcart

gitleaks detect --source . --verbose --redact
```

This will scan the **entire NexCart Git repository** for accidentally committed secrets.

⚠️ **Don't modify or delete anything based on the scan yet.**

Paste the complete output of:

```bash
gitleaks detect --source . --verbose --redact
```

Then we'll analyze what Gitleaks finds and integrate it properly into **GitLab CI/CD**.


====================================

Good — Gitleaks itself is installed and running. The problem is **Git's dubious ownership protection**, not Gitleaks.

You are running as `root`, but the repository was cloned/created under the `devops` user. Git therefore refuses to inspect the repository.

### Step 1 — Mark the repository as safe

Run:

```bash
git config --global --add safe.directory /home/devops/nexcart
```

Verify:

```bash
git status
```

You should no longer get:

```text
detected dubious ownership
```

### Step 2 — Run Gitleaks again

```bash
gitleaks detect --source . --verbose --redact
```

This time we want Gitleaks to actually scan the Git history.

Possible outcomes:

**No secrets:**

```text
no leaks found
```

or a successful scan with no findings.

**Secrets found:**

You'll see findings containing things such as:

```text
Secret
File
Commit
RuleID
```

Don't delete or change anything yet.

### One important point

Your previous result:

```text
0 commits scanned
no leaks found in partial scan
```

does **not** mean NexCart is clean. Gitleaks couldn't scan the Git history because of the ownership error.

So run these two commands now:

```bash
git config --global --add safe.directory /home/devops/nexcart
git status
```

then:

```bash
gitleaks detect --source . --verbose --redact
```
==============================================================

Yes, exactly. 👍 You are editing in **VS Code on Windows** and running the commands inside the **Ubuntu VM**. That's a perfectly good workflow.

Your `git diff` shows only:

```diff
stages:
  - validate
  - test
+  - security
```

So it looks like you have **added the security stage**, but the actual **Gitleaks job is not yet present in the diff**.

Also, this warning is harmless:

```text
CRLF will be replaced by LF
```

It's just Windows VS Code line endings being normalized by Git. For YAML/GitLab CI, LF is preferable.

### Now update `.gitlab-ci.yml`

Keep your existing jobs unchanged and add this job after your existing test jobs (before/after `build` is fine):

```yaml
gitleaks:
  stage: security
  image:
    name: zricethezav/gitleaks:latest
    entrypoint: [""]
  script:
    - gitleaks detect --source . --verbose --redact
```

Your top should now be:

```yaml
stages:
  - validate
  - test
  - security
  - build
```

And the new section should be:

```yaml
gitleaks:
  stage: security
  image:
    name: zricethezav/gitleaks:latest
    entrypoint: [""]
  script:
    - gitleaks detect --source . --verbose --redact
```

### Then check from your Windows Git Bash/PowerShell

```powershell
git diff -- .gitlab-ci.yml
```

You should see both:

```diff
+  - security
```

and:

```diff
+gitleaks:
+  stage: security
+  image:
+    name: zricethezav/gitleaks:latest
+    entrypoint: [""]
+  script:
+    - gitleaks detect --source . --verbose --redact
```
