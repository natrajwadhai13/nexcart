Bilkul. **OWASP Dependency-Check ko ek hi flow mein complete karte hain**, aur unnecessary application-code changes nahi karenge.

### Goal

```text
GitLab
   ↓
GitLab Runner
   ↓
OWASP Dependency-Check
   ↓
Dependency vulnerability scan
   ↓
HTML report
```

For NexCart, hum **Java + Node.js + Python dependencies** scan karenge.

---

## 1. Install OWASP Dependency-Check on `jenkins-node`

SSH into `jenkins-node`:

```bash
cd /opt
sudo wget https://github.com/jeremylong/DependencyCheck/releases/download/v12.1.0/dependency-check-12.1.0-release.zip
sudo apt-get update
sudo apt-get install -y unzip
sudo unzip dependency-check-12.1.0-release.zip
sudo ln -s /opt/dependency-check/bin/dependency-check.sh /usr/local/bin/dependency-check
```

Verify:

```bash
dependency-check --version
```

Expected:

```text
12.1.0
```

---

## 2. First database update

Dependency-Check needs the **NVD vulnerability database**.

Run:

```bash
sudo dependency-check --updateonly
```

⚠️ First update can take some time because the vulnerability database is large.

After completion:

```bash
ls -lah /opt/dependency-check/data
```

---

# 3. Test scan locally

Go to NexCart repository:

```bash
cd /path/to/nexcart
```

For example:

```bash
cd ~/nexcart
```

Run:

```bash
dependency-check \
  --project "NexCart" \
  --scan . \
  --format HTML \
  --format JSON \
  --out dependency-check-report \
  --disableYarnAudit \
  --disableNodeAudit
```

This creates:

```text
dependency-check-report/
├── dependency-check-report.html
└── dependency-check-report.json
```

### Why disable Node/Yarn audit?

Because Dependency-Check itself is scanning dependencies. We don't want the job to unnecessarily depend on npm/Yarn audit services.

---

# 4. Important: exclude unnecessary directories

NexCart contains things like:

```text
node_modules/
target/
.venv/
dist/
.git/
```

These should **not** be scanned.

Use:

```bash
dependency-check \
  --project "NexCart" \
  --scan . \
  --format HTML \
  --format JSON \
  --out dependency-check-report \
  --exclude "**/node_modules/**" \
  --exclude "**/target/**" \
  --exclude "**/.venv/**" \
  --exclude "**/__pycache__/**" \
  --exclude "**/dist/**" \
  --exclude "**/.git/**" \
  --disableYarnAudit \
  --disableNodeAudit
```

---

# 5. Add report directory to `.gitignore`

Add:

```gitignore
# OWASP Dependency-Check reports
dependency-check-report/
```

Don't commit generated reports into Git.

---

# 6. Add Dependency-Check to GitLab CI

Your current stages are:

```yaml
stages:
  - validate
  - test
  - security
  - build
```

Add this under your existing `security` jobs:

```yaml
dependency-check:
  stage: security
  tags:
    - nexcart-runner
  script:
    - mkdir -p dependency-check-report
    - dependency-check
      --project "NexCart"
      --scan .
      --format HTML
      --format JSON
      --out dependency-check-report
      --exclude "**/node_modules/**"
      --exclude "**/target/**"
      --exclude "**/.venv/**"
      --exclude "**/__pycache__/**"
      --exclude "**/dist/**"
      --exclude "**/.git/**"
      --disableYarnAudit
      --disableNodeAudit
  artifacts:
    when: always
    paths:
      - dependency-check-report/
    expire_in: 7 days
```

So your security section becomes approximately:

```yaml
# =========================
# security
# =========================

gitleaks:
  stage: security
  image:
    name: zricethezav/gitleaks:latest
    entrypoint: [""]
  script:
    - gitleaks detect --source . --verbose --redact

sonarqube:
  stage: security
  tags:
    - nexcart-runner
  script:
    - /opt/sonar-scanner/bin/sonar-scanner
      -Dsonar.host.url=http://192.168.16.131:9000
      -Dsonar.login="$SONAR_TOKEN"

dependency-check:
  stage: security
  tags:
    - nexcart-runner
  script:
    - dependency-check
      --project "NexCart"
      --scan .
      --format HTML
      --format JSON
      --out dependency-check-report
      --exclude "**/node_modules/**"
      --exclude "**/target/**"
      --exclude "**/.venv/**"
      --exclude "**/__pycache__/**"
      --exclude "**/dist/**"
      --exclude "**/.git/**"
      --disableYarnAudit
      --disableNodeAudit
  artifacts:
    when: always
    paths:
      - dependency-check-report/
    expire_in: 7 days
```

---

# 7. Commit and push

```bash
git status
```

Then:

```bash
git add .gitlab-ci.yml .gitignore
git commit -m "Add OWASP Dependency-Check security scan"
git push origin develop
```

GitLab pipeline automatically start hoga.

---

# 8. GitLab mein kya check karna hai?

Pipeline:

```text
validate
   ↓
test
   ↓
security
   ├── gitleaks
   ├── sonarqube
   └── dependency-check
   ↓
build
```

Dependency-Check job open karo.

Expected:

```text
Job succeeded
```

Aur **Artifacts** mein:

```text
dependency-check-report/
    dependency-check-report.html
    dependency-check-report.json
```

HTML report open karke vulnerabilities dekh sakte ho.

---

## 9. Very important — vulnerability aayi to immediately fix mat karna

Tumhare project ka objective **DevOps practice** hai.

Agar report mein:

```text
Critical: 0
High: 2
Medium: 5
Low: 3
```

aisa kuch aaye, **application dependencies immediately upgrade mat karna**.

Pehle report dekhenge:

```text
Dependency
   ↓
CVE
   ↓
Severity
   ↓
Affected version
   ↓
Fix available?
```

Phir decide karenge **fix required hai ya practice ke liye documented finding enough hai**.

### Interview mein explain kar sakte ho:

> "I integrated OWASP Dependency-Check into the GitLab CI security stage to identify known vulnerabilities in third-party application dependencies. The scan generates HTML and JSON reports, which are retained as GitLab CI artifacts."

---

### One correction for your environment

Tumhara Runner **Shell executor** use kar raha hai. Isliye:

```yaml
image:
```

ki zarurat **nahi** hai.

Runner ke `jenkins-node` VM par `dependency-check` installed hona enough hai.

---

**Ab fast execution ke liye pehla command run karo:**

```bash
dependency-check --version
```

Agar version aa gaya, directly next commands run kar sakte ho.

================================

Excellent. ✅ **OWASP Dependency-Check successfully complete ho gaya.**

### Current result

```text
Analysis Complete
HTML report generated
JSON report generated
Uploading artifacts... 201 Created
Job succeeded
```

So **Phase 7.2 — OWASP Dependency-Check = DONE**. 🎯

### Warnings ka kya?

**1. `node_modules` does not exist**

```text
node_modules directory does not exist
```

Ye expected hai because GitLab CI mein hum `node_modules` ko scan se exclude kar rahe hain, aur `npm ci` ke baad bhi Dependency-Check ko actual directory nahi mili/scan order ke context mein warning aayi.

**Pipeline fail nahi hua.** Isko abhi fix karne ki zarurat nahi.

**2. Java native-access / vector warnings**

```text
WARNING: java.lang.foreign.Linker...
WARNING: Java vector incubator...
```

Performance-related warnings hain, vulnerability nahi. **Ignore.**

**3. Package-URL identifiers**

```text
Unable to determine Package-URL identifiers for 10 dependencies
```

Dependency-Check kuch dependencies ko uniquely identify nahi kar paya. Scan nevertheless complete hua. **Abhi ignore.**

---

### Interview point

Tum confidently bol sakte ho:

> **"I integrated OWASP Dependency-Check into the GitLab CI security stage. It scans third-party dependencies against known CVEs and generates HTML and JSON reports, which are uploaded as GitLab CI artifacts."**

### Security phase status

| Security Tool          | Status      |
| ---------------------- | ----------- |
| Gitleaks               | ✅ Done     |
| SonarQube              | ✅ Done     |
| SonarQube Quality Gate | ✅ Passed   |
| OWASP Dependency-Check | ✅ Done     |
| Trivy                  | ⏳ Next     |
| OWASP ZAP              | ⏳ Later    |
| Fortify                | ⏳ Optional |
| Nexus                  | ⏳ Later    |

**Next major item: 👉 Trivy — Docker image vulnerability scanning.**
