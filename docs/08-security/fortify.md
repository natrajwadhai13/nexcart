Bilkul. Ab **Fortify SAST ko NexCart ke GitLab CI/CD mein proper enterprise-style integrate** karte hain.

Fortify SCA ka normal process **Translate → Scan → FPR** hota hai; `sourceanalyzer` build ID ke through translation aur scan ko connect karta hai. ([OpenText][1])

Aapke setup mein hum pehle **local Fortify SCA scan on `jenkins-node`** successful karenge, phir GitLab CI, aur finally agar company ka **Fortify SSC** available hai to FPR ko SSC mein upload karenge.

## Final Fortify architecture

```text
GitLab
   ↓
GitLab Runner
   ↓
jenkins-node
   ↓
Fortify SCA
   ├── Translate
   ├── Scan
   └── .fpr
        ↓
   Fortify SSC
        ↓
   Security findings
```

GitLab pipeline:

```text
validate
   ↓
test
   ↓
build
   ↓
security
   ├── Gitleaks
   ├── SonarQube
   ├── Dependency-Check
   ├── Trivy
   ├── ZAP
   └── Fortify SAST
   ↓
publish
   └── Nexus
```

---

# Phase 1 — Check Fortify availability

### Step 1

`jenkins-node` par ye commands run karo:

```bash
sourceanalyzer -version
```

and:

```bash
fortifyclient -version
```

Agar `command not found` aaye to tension nahi—iska matlab Fortify SCA abhi install nahi hai.

### Expected

Agar installed hai:

```text
Fortify Static Code Analyzer x.x.x
```

Agar:

```text
sourceanalyzer: command not found
```

to next step **Fortify SCA installation** hoga.

---

# Phase 2 — Fortify installation

Fortify commercial software hai, isliye installation ke liye **company-provided Fortify SCA installer/license** use karna best hai.

Agar company ne Linux installer diya hai, example:

```text
Fortify_SCA_<version>_linux_x64.run
```

to `jenkins-node` par copy karo.

Example location:

```bash
/opt/fortify
```

Directory:

```bash
sudo mkdir -p /opt/fortify
```

Installer ko executable:

```bash
sudo chmod +x Fortify_SCA_*.run
```

Installation:

```bash
sudo ./Fortify_SCA_*.run
```

**Important:** exact installer/version aur license ke bina main fake download URL ya license procedure invent nahi karunga.

---

# Phase 3 — Environment variables

Installation ke baad verify:

```bash
which sourceanalyzer
```

Example:

```text
/opt/fortify/Fortify_SCA_24.4.0/bin/sourceanalyzer
```

Then:

```bash
sourceanalyzer -version
```

Agar PATH set nahi hai:

```bash
export PATH=$PATH:/opt/fortify/Fortify_SCA_24.4.0/bin
```

Permanent:

```bash
sudo nano /etc/profile.d/fortify.sh
```

Add:

```bash
export FORTIFY_HOME=/opt/fortify/Fortify_SCA_24.4.0
export PATH=$PATH:$FORTIFY_HOME/bin
```

Then:

```bash
source /etc/profile.d/fortify.sh
```

Verify:

```bash
sourceanalyzer -version
```

---

# Phase 4 — Fortify license

Fortify SCA ko valid license chahiye.

Company ke setup ke according generally license file / license server configured hota hai.

Verify installation/license:

```bash
sourceanalyzer -version
```

Agar license problem aati hai, output usually clearly license-related error dega.

**License file/password/token yahan paste mat karna.**

---

# Phase 5 — First local Fortify scan

Pehle GitLab mein integrate nahi karenge.

Local scan successful karna important hai.

Project:

```text
nexcart/
└── application/
    ├── user-service
    ├── order-service
    ├── product-service
    ├── api-gateway
    ├── frontend
    ├── payment-service
    └── notification-service
```

Fortify ka standard flow:

```text
Clean
  ↓
Translate
  ↓
Scan
  ↓
FPR
```

Fortify documentation bhi isi `sourceanalyzer -b ...` → `-scan -f ...fpr` workflow ko use karti hai. ([OpenText][1])

---

# Phase 6 — Create Fortify working directory

Project root:

```bash
cd /home/gitlab-runner/builds/2OJO93Okd/0/natrajwadhai13/nexcart
```

Create:

```bash
mkdir -p fortify-reports
```

---

# Phase 7 — Clean previous Fortify build

```bash
sourceanalyzer -b NexCart -clean
```

`NexCart` yahan Fortify build ID hai.

---

# Phase 8 — Java translation

NexCart mein:

```text
user-service → Java/Spring Boot
order-service → Java/Spring Boot
```

Fortify Maven build integration use kar sakta hai. Official Fortify documentation Maven build ko `sourceanalyzer` ke through invoke karne ka example deti hai. ([OpenText][2])

Run:

```bash
cd application/user-service
sourceanalyzer -b NexCart mvn clean package -DskipTests
```

Then:

```bash
cd ../../order-service
sourceanalyzer -b NexCart mvn clean package -DskipTests
```

This allows Fortify to capture the Java build/compile information.

---

# Phase 9 — Java translation warnings check

Project root:

```bash
cd ../..
```

Actually from `application/order-service`, use:

```bash
cd ../..
```

You should be back at:

```text
nexcart/
```

Then:

```bash
sourceanalyzer -b NexCart -show-build-warnings
```

Also:

```bash
sourceanalyzer -b NexCart -show-files
```

These commands are useful for verifying what Fortify translated and whether translation warnings occurred. ([OpenText][1])

---

# Phase 10 — JavaScript + Python

NexCart is polyglot:

```text
Java
Node.js
Python
```

Fortify documentation specifically notes that for dynamic languages such as **JavaScript/TypeScript and Python**, all source files should be supplied together in one translation invocation. ([OpenText][1])

So don't do:

```text
Python service 1
Python service 2
Python service 3
```

as separate translation calls with the same build ID.

Instead, translate the dynamic source together.

Example:

```bash
sourceanalyzer -b NexCart \
  application/api-gateway \
  application/product-service \
  application/frontend \
  application/payment-service \
  application/notification-service
```

But we must exclude things such as:

```text
node_modules
dist
.venv
__pycache__
```

because these aren't our application source.

---

# Phase 11 — Scan

Once translation is successful:

```bash
sourceanalyzer \
  -b NexCart \
  -scan \
  -f fortify-reports/NexCart.fpr
```

This is the actual SAST analysis.

Expected:

```text
Analysis completed
```

and:

```text
fortify-reports/NexCart.fpr
```

will exist.

Check:

```bash
ls -lh fortify-reports/
```

Expected:

```text
NexCart.fpr
```

---

# Phase 12 — FPR file

`.fpr` means **Fortify Project Results**.

Think:

```text
Source Code
    ↓
Fortify SCA
    ↓
NexCart.fpr
    ↓
Fortify SSC / Audit Workbench
```

The FPR is the main Fortify scan result file. Official Fortify examples use `-scan -f <results>.fpr`. ([GitHub][3])

---

# Phase 13 — Optional local report

If your Fortify installation includes reporting utilities, you can generate an HTML/PDF report from the FPR.

But **don't spend time on this initially**.

Our first goal:

```text
sourceanalyzer
       ↓
NexCart.fpr
       ↓
SUCCESS
```

---

# Phase 14 — GitLab CI integration

Once local scan works, add a new job to `.gitlab-ci.yml`.

Your current stages already have:

```yaml
stages:
  - validate
  - test
  - build
  - security
  - publish
```

Add:

```yaml
# =========================
# Fortify SAST
# =========================

fortify-sast:
  stage: security
  tags:
    - nexcart-runner

  script:
    - sourceanalyzer -version

    - sourceanalyzer -b NexCart -clean

    - cd application/user-service
    - sourceanalyzer -b NexCart mvn clean package -DskipTests

    - cd ../order-service
    - sourceanalyzer -b NexCart mvn clean package -DskipTests

    - cd ../..

    - sourceanalyzer -b NexCart
      application/api-gateway
      application/product-service
      application/frontend
      application/payment-service
      application/notification-service

    - mkdir -p fortify-reports

    - sourceanalyzer
      -b NexCart
      -scan
      -f fortify-reports/NexCart.fpr

  artifacts:
    when: always
    paths:
      - fortify-reports/
    expire_in: 7 days
```

### Important

**Ye CI job tabhi add/run karna jab local Fortify scan successful ho.**

Otherwise pipeline mein unnecessary failure create hoga.

---

# Phase 15 — Why we don't put Fortify in Docker immediately

Aapka GitLab Runner:

```text
Shell Executor
```

hai.

So easiest architecture:

```text
GitLab Runner
      ↓
jenkins-node
      ↓
Fortify SCA installed locally
```

No need to create a Fortify Docker image.

This is also consistent with the general GitLab/Fortify integration approach where Fortify can be installed on the machine accessible to the runner. ([GitLab Forum][4])

---

# Phase 16 — Fortify artifacts

GitLab job ke baad:

```text
fortify-reports/
└── NexCart.fpr
```

GitLab:

```text
Pipeline
  ↓
fortify-sast
  ↓
Job
  ↓
Artifacts
  ↓
NexCart.fpr
```

So even without SSC, you have the scan result stored as a GitLab artifact.

---

# Phase 17 — Fortify SSC integration

Agar company ka **Fortify Software Security Center (SSC)** available hai, then next enterprise flow:

```text
GitLab
   ↓
Fortify SCA
   ↓
NexCart.fpr
   ↓
FortifyClient
   ↓
Fortify SSC
   ↓
Application Version
   ↓
Security Findings
```

SSC integration ke liye usually humein ye information chahiye:

```text
SSC URL
Application name
Application version
SSC username/API token
FortifyClient
```

**Credentials GitLab CI/CD Variables mein rakhenge**, source code mein nahi.

For example:

```text
FORTIFY_SSC_URL
FORTIFY_SSC_TOKEN
FORTIFY_APP_NAME
FORTIFY_APP_VERSION
```

---

# Phase 18 — SSC upload

Company environment ke exact Fortify version/API ke according upload command vary kar sakta hai, so **SSC version confirm kiye bina command invent nahi karenge**.

Once available, the conceptual flow is:

```text
NexCart.fpr
    ↓
FortifyClient
    ↓
SSC
    ↓
NexCart Application
    ↓
Version 1.0
```

---

# Phase 19 — Fortify CI failure policy

Initially I recommend:

```yaml
fortify-sast:
  allow_failure: true
```

**only for the practice/integration phase**, just like SonarQube.

Why?

First verify:

```text
Fortify installation
        ↓
Translation
        ↓
Scan
        ↓
FPR
        ↓
GitLab artifact
```

After that we can decide whether Fortify findings should block the pipeline.

Production-style policy could eventually be:

```text
Critical/High finding
       ↓
Quality policy
       ↓
Pipeline FAILED
```

But don't enforce this before the integration itself is stable.

---

# Phase 20 — Final NexCart security architecture

After Fortify:

```text
                 GitLab
                    │
                    ▼
              GitLab CI/CD
                    │
        ┌───────────┴───────────┐
        ▼                       ▼
      Build                 Security
                                │
      ┌─────────────────────────┼─────────────────────┐
      │                         │                     │
      ▼                         ▼                     ▼
  SonarQube                  Gitleaks              Fortify
      │                         │                     │
      ▼                         ▼                     ▼
  Code Quality             Secrets Scan           SAST
                                                       
      ┌─────────────────────────┼─────────────────────┐
      ▼                         ▼                     ▼
   Trivy                  Dependency-Check          ZAP
 Container Scan             Dependency Scan         DAST
      │                         │                     │
      └─────────────────────────┴─────────────────────┘
                                │
                                ▼
                         Nexus Repository
                                │
                                ▼
                         Docker Images
```

## Fortify completion checklist

```text
[ ] Fortify SCA installed on jenkins-node
[ ] sourceanalyzer available
[ ] Fortify license configured
[ ] Local Java translation
[ ] Local Node.js translation
[ ] Local Python translation
[ ] Fortify scan successful
[ ] NexCart.fpr generated
[ ] GitLab artifact uploaded
[ ] GitLab fortify-sast job successful
[ ] Fortify SSC configured (if company SSC available)
[ ] FPR uploaded to SSC
[ ] Fortify findings visible in SSC
```

### **Start with Step 1 only**

`jenkins-node` par:

```bash
sourceanalyzer -version
```

and:

```bash
fortifyclient -version
```

**Dono ka output bhejo.** Uske basis par next installation/configuration step exact denge.

[1]: https://www.microfocus.com/documentation/fortify-static-code-analyzer-and-tools/2210/SCA_Help_22.1.0/Content/AnalysisOverview/TranslationPhase.htm?utm_source=chatgpt.com "Translation Phase"
[2]: https://www.microfocus.com/documentation/fortify-static-code-analyzer-and-tools/2210/SCA_Help_22.1.0/Content/BuildIntegration/BuildIntegration.htm?utm_source=chatgpt.com "Build Integration"
[3]: https://github.com/fortify/sample-eightball/blob/master/doc/Scan-Local.md?utm_source=chatgpt.com "sample-eightball/doc/Scan-Local.md at master · fortify/sample-eightball · GitHub"
[4]: https://forum.gitlab.com/t/integrating-fortify-with-gitlabci/34500?utm_source=chatgpt.com "Integrating Fortify with gitlabCI - How to Use GitLab - GitLab Forum"
