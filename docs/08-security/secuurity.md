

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
1. ✅ **Gitleaks** — Done
2. ✅ **SonarQube** — Done
3. ✅ **GitLab Runner + SonarQube CI integration** — Done
4. ✅ **Custom Quality Gate** — Done
5. ✅ **Dockerfile generic hotspots** — Safe/Done
6. ⏳ **Remaining SonarQube Security Hotspots** — agar koi actual application/security issue hai to dekhna
7. ⏳ **OWASP Dependency-Check**
8. ⏳ **Trivy image scanning**
9. ⏳ **OWASP ZAP (DAST)**
10. ⏳ **Azure Key Vault** — later Azure phase mein
11. ⏳ **Fortify** — optional enterprise security tool
12. ⏳ **Nexus Repository** — artifact repository practice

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
=====================================================

Great. ✅ **Phase 7.1 — Gitleaks is complete.**

You have now demonstrated both sides:

```text
Local Development
      ↓
Gitleaks scan
      ↓
37 commits scanned
      ↓
No leaks
```

and:

```text
GitLab
   ↓
GitLab CI/CD
   ↓
Security stage
   ↓
Gitleaks
   ↓
PASSED ✅
```

### Phase 7 progress

| Security area              | Status     |
| -------------------------- | ---------- |
| Gitleaks — Secret Scanning | ✅ Complete |
| SonarQube — SAST           | ⏭️ Next    |
| OWASP Dependency-Check     | Pending    |
| Trivy — Container Scan     | Pending    |
| OWASP ZAP — DAST           | Pending    |
| Kubernetes Security        | Pending    |
| Azure Key Vault            | Later      |

## Next: 7.2 SonarQube

We'll integrate **SonarQube into GitLab CI/CD** and scan the NexCart source code for:

* Bugs
* Vulnerabilities
* Code smells
* Security hotspots
* Maintainability issues
* Code coverage where tests support it

The important DevOps flow will be:

```text
GitLab
   ↓
GitLab CI
   ↓
Test
   ↓
SonarQube
   ↓
Quality Gate
   ↓
Build
```

We'll first run SonarQube locally in your Ubuntu VM using Docker, then connect the GitLab pipeline to it.

**Next task: install/run SonarQube on the Ubuntu VM.**
==========================================
Phase 7 progress


| Security area              | Status     |
| -------------------------- | ---------- |
| Gitleaks — Secret Scanning | ✅ Complete |
| SonarQube — SAST           | ⏭️ Next    |
| OWASP Dependency-Check     | Pending    |
| Trivy — Container Scan     | Pending    |
| OWASP ZAP — DAST           | Pending    |
| Kubernetes Security        | Pending    |
| Azure Key Vault            | Later      |


==========================================

Your VM has **6.7 GiB RAM**, with about **2.4 GiB available** right now. That's workable for a short lab, but we should avoid running unnecessary containers while SonarQube is active.

Also, there is currently **no SonarQube container**.

We'll use Docker Compose with **SonarQube + PostgreSQL** and persistent volumes.

### Step 1 — Create SonarQube lab directory

Run on Ubuntu:

```bash
mkdir -p /home/devops/sonarqube
cd /home/devops/sonarqube
```

Create the Compose file from VS Code at:

```text
/home/devops/sonarqube/docker-compose.yml
```

Use this complete file:

```yaml
services:

  sonarqube-db:
    image: postgres:17
    container_name: sonarqube-db
    environment:
      POSTGRES_USER: sonar
      POSTGRES_PASSWORD: sonar123
      POSTGRES_DB: sonarqube
    volumes:
      - sonarqube_db_data:/var/lib/postgresql/data
    restart: unless-stopped

  sonarqube:
    image: sonarqube:lts-community
    container_name: sonarqube
    depends_on:
      - sonarqube-db
    environment:
      SONAR_JDBC_URL: jdbc:postgresql://sonarqube-db:5432/sonarqube
      SONAR_JDBC_USERNAME: sonar
      SONAR_JDBC_PASSWORD: sonar123
    ports:
      - "9000:9000"
    volumes:
      - sonarqube_data:/opt/sonarqube/data
      - sonarqube_extensions:/opt/sonarqube/extensions
      - sonarqube_logs:/opt/sonarqube/logs
    restart: unless-stopped

volumes:
  sonarqube_db_data:
  sonarqube_data:
  sonarqube_extensions:
  sonarqube_logs:
```

### Step 2 — Start SonarQube

From Ubuntu:

```bash
cd /home/devops/sonarqube
docker compose up -d
```

Then:

```bash
docker compose ps
```

Initially you may see SonarQube as `starting` or `health: starting`. That's normal.

Watch the logs:

```bash
docker logs -f sonarqube
```

Wait until SonarQube finishes startup. Exit the log view with:

```text
Ctrl+C
```

### Step 3 — Verify port 9000

```bash
curl -I http://localhost:9000
```

You should eventually get an HTTP response such as:

```text
HTTP/1.1 200 OK
```

or a redirect/normal SonarQube response.

### Step 4 — Access from your Windows laptop

Your Ubuntu VM is:

```text
192.168.16.131
```

So open in Windows browser:

```text
http://192.168.16.131:9000
```

Default SonarQube login is:

```text
Username: admin
Password: admin
```

SonarQube should then ask you to change the password.

### ⚠️ One important consideration

Your Ubuntu VM is already running the NexCart kind cluster, so memory usage is already significant:

```text
6.7 GiB total
4.3 GiB used
2.4 GiB available
```

If SonarQube causes memory pressure, **don't increase the VM immediately**. We can temporarily stop unnecessary NexCart containers/workloads while doing the SonarQube exercise.

After SonarQube is confirmed working, we'll do:

```text
NexCart GitLab
      ↓
GitLab CI
      ↓
SonarQube Scanner
      ↓
SonarQube Server
      ↓
Quality Gate
```

**Run Steps 1–3 first and paste the output of:**

```bash
docker compose ps
```

and, if it doesn't become healthy:

```bash
docker logs sonarqube --tail=50
```
================================================

Perfect. ✅ **SonarQube Server is successfully installed and accessible from your Windows laptop.**

You have completed the infrastructure part of **Phase 7.2**:

```text
Ubuntu VM
   │
   ├── Docker
   │
   ├── PostgreSQL
   │       └── SonarQube DB
   │
   └── SonarQube
           │
           └── :9000
                ↓
        Windows Browser
```

And you've also changed the default `admin` password, which is the correct first-login step.

## Next: Connect NexCart to SonarQube

Now we'll make SonarQube actually scan your project.

Target:

```text
GitLab
   ↓
GitLab CI/CD
   ↓
SonarQube Scanner
   ↓
SonarQube Server
   ↓
Quality Gate
```

We'll do this in **two steps**:

### 7.2.1 — Run the first SonarQube scan manually

This lets us confirm that:

* SonarQube can analyze NexCart
* Java code is analyzed
* Node.js code is analyzed
* Python code is analyzed
* results appear in the SonarQube dashboard

### 7.2.2 — Integrate SonarQube into GitLab CI

Then every GitLab push will automatically run:

```text
Tests
  ↓
SonarQube
  ↓
Quality Gate
  ↓
Build
```

### Before that: create a NexCart project in SonarQube

Open your SonarQube UI:

```text
http://192.168.16.131:9000
```

Go to:

**Projects → Create Project**

Choose **Manually**.

Use:

```text
Project display name:
NexCart

Project key:
nexcart
```

For the main branch, use:

```text
develop
```

Then create the project.

When SonarQube asks **"How do you want to analyze your project?"**, select:

**Locally**

It will show you commands involving a **project token**.

### ⚠️ Don't paste the token here

Create/copy the token in SonarQube, but keep it private.

Once you've created the **NexCart** project and reached the page showing the local analysis instructions, tell me **"project created"**.

Then I'll give you the exact NexCart configuration and scanner commands.

=====================================

Correct. `sonar-scanner` is not installed yet. Since you're using **VS Code for editing and Ubuntu VM for execution**, let's install the scanner on Ubuntu.

Because SonarQube is already running in Docker at `192.168.16.131:9000`, the scanner will run directly on the Ubuntu VM and connect to that server.

## Step 1 — Install SonarScanner

First check Java:

```bash
java -version
```

You already have Java 21 available, so that's fine.

Install the scanner package:

```bash
apt update
apt install -y unzip wget
```

Then download the current SonarScanner CLI from the official SonarSource distribution. Because the exact current package version can change, let's query the official download page rather than hard-coding an old version.

[SonarScanner CLI downloads](https://docs.sonarsource.com/sonarqube-server/latest/analyzing-source-code/scanners/sonarscanner/?utm_source=chatgpt.com)

If you prefer the Ubuntu package route, first check:

```bash
apt-cache policy sonar-scanner
```

If it shows an available package, we can use that.

### Recommended for your lab

Let's avoid mixing package repositories and manually installed versions. Run these two commands first:

```bash
apt-cache policy sonar-scanner
```

and:

```bash
java -version
```

Paste the output.

Then I'll give you the exact installation commands for your Ubuntu VM and we'll run the **first NexCart scan**.

===================================

Java 21 is perfect for the scanner. ✅

Let's use the **official SonarScanner CLI** installation rather than relying on Ubuntu's package repository.

[SonarScanner CLI documentation](https://docs.sonarsource.com/sonarqube-server/latest/analyzing-source-code/scanners/sonarscanner/?utm_source=chatgpt.com)

### Step 1 — Download SonarScanner CLI

On Ubuntu:

```bash
cd /tmp
wget https://binaries.sonarsource.com/Distribution/sonar-scanner-cli/sonar-scanner-cli-7.2.0.5079-linux-x64.zip
```

Then:

```bash
unzip sonar-scanner-cli-7.2.0.5079-linux-x64.zip
```

Move it:

```bash
sudo mv sonar-scanner-7.2.0.5079-linux-x64 /opt/sonar-scanner
```

### Step 2 — Add it to PATH

```bash
echo 'export SONAR_SCANNER_HOME=/opt/sonar-scanner' >> /etc/profile.d/sonar-scanner.sh
echo 'export PATH=$SONAR_SCANNER_HOME/bin:$PATH' >> /etc/profile.d/sonar-scanner.sh
```

Load it:

```bash
source /etc/profile.d/sonar-scanner.sh
```

### Step 3 — Verify

```bash
sonar-scanner --version
```

You should get something similar to:

```text
SonarScanner CLI 7.2.x
Java 21.x
Linux
```

### Step 4 — Verify your project configuration

Your file should be:

```text
/home/devops/nexcart/sonar-project.properties
```

with:

```properties
sonar.projectKey=nexcart
sonar.projectName=NexCart
sonar.projectVersion=1.0

sonar.sources=application

sonar.exclusions=**/node_modules/**,**/target/**,**/.venv/**,**/__pycache__/**,**/dist/**

sonar.sourceEncoding=UTF-8
```

**Do not put your SonarQube token in this file.**

After installation, run:

```bash
sonar-scanner --version
```

and paste the output. Then we'll run the first scan against your SonarQube server.
==========================

Perfect! 🎉 **SonarQube local analysis is now successful.**

The key result is:

```text
INFO  EXECUTION SUCCESS
```

So the complete flow is working:

```text
NexCart Source Code
        ↓
SonarScanner 7.2
        ↓
SonarQube :9000
        ↓
Analysis Report
        ↓
EXECUTION SUCCESS ✅
```

### Verify the dashboard

Open:

```text
http://192.168.16.131:9000
```

Go to:

**Projects → NexCart**

You should now see the analysis results such as:

* Reliability
* Security
* Maintainability
* Security Hotspots
* Duplications
* Lines of Code

The earlier authentication and project-key problems are resolved.

---

# Next: Integrate SonarQube with GitLab CI

This is the **important DevOps part**.

Currently:

```text
Developer
   ↓
Run sonar-scanner manually
   ↓
SonarQube
```

We want:

```text
Developer
   ↓
GitLab
   ↓
GitLab CI
   ↓
Tests
   ↓
SonarQube
   ↓
Quality Gate
   ↓
Build
```

We'll add a `sonarqube` job to your existing `.gitlab-ci.yml`.

One thing we need to handle carefully: **your SonarQube is running inside your Ubuntu VM**, while the GitLab Runner/container executing the CI job needs network access to `192.168.16.131:9000`.

So before modifying the pipeline, let's verify the network path.

On Ubuntu VM run:

```bash
curl -I http://192.168.16.131:9000
```

Then run:

```bash
docker network inspect bridge | grep -A5 Subnet
```

And check whether you have a GitLab Runner locally:

```bash
docker ps --format 'table {{.Names}}\t{{.Image}}' | grep -i runner
```

Paste those outputs.

**Don't change `.gitlab-ci.yml` yet.** Once we confirm how your GitLab Runner reaches the VM, I'll give you the complete SonarQube CI job configuration.
====================================

Security
│
├── CI/CD Security
│   ├── Gitleaks
│   ├── Dependency-Check
│   ├── Trivy
│   └── ZAP
│
├── Code Quality
│   └── SonarQube
│
├── Kubernetes Security
│   ├── RBAC
│   ├── ServiceAccount
│   ├── SecurityContext
│   └── NetworkPolicy
│
├── Secrets
│   └── Key Vault
│
└── Network/TLS
    ├── NSG
    ├── Firewall
    └── TLS/SSL