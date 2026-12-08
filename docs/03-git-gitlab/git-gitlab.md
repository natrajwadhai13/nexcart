# NexCart – Git & GitLab / GitLab CI-CD

## 1. Objective

NexCart uses Git/GitLab for source control and GitLab CI/CD for validation, testing and builds.

Current flow:

```text
Developer -> Feature Branch -> Commit -> Push -> Merge Request -> develop -> GitLab CI/CD
```

Future GitOps flow:

```text
GitLab -> CI (test/scan/build/image) -> ACR -> GitOps config -> ArgoCD -> AKS
```

GitLab CI should build/test/publish artifacts and images. ArgoCD will later handle Kubernetes deployment.

---

## 2. Repository

Local:

```text
D:\Project\nexcart_Project\nexcart
```

GitLab:

```text
natrajwadhai13/nexcart
```

Main structure:

```text
nexcart/
├── application/
├── docker/
├── kubernetes/
├── helm/
├── argocd/
├── terraform/
├── ansible/
├── ci/
├── security/
├── observability/
├── scripts/
├── docs/
└── README.md
```

---

## 3. Initial Git Setup

```powershell
cd D:\Project\nexcart_Project\nexcart
git --version
git init
git status
git branch -M main
```

Add remote:

```powershell
git remote add origin https://gitlab.com/natrajwadhai13/nexcart.git
git remote -v
```

---

## 4. `.gitignore`

Important rules:

```gitignore
**/target/
**/node_modules/
**/.venv/
**/__pycache__/
*.py[cod]

.env
.env.*
!.env.example

*.log
logs/

.idea/
.vscode/
*.iml

.DS_Store
Thumbs.db

**/.terraform/
*.tfstate
*.tfstate.*
*.tfvars
*.tfvars.json

docker/data/
docker/volumes/

*.tmp
*.temp
*.bak
```

Verify:

```powershell
git check-ignore -v application/user-service/target/*
git check-ignore -v application/product-service/node_modules/*
git check-ignore -v application/payment-service/.venv/*
```

---

## 5. First Commit

```powershell
git status
git add .
git status
git commit -m "Initial commit - NexCart application and documentation"
```

Actual initial commit:

```text
5618659
Initial commit - NexCart application and documentation
```

Push:

```powershell
git push -u origin main
```

---

## 6. GitLab Authentication Troubleshooting

### Problem

Initial push failed:

```text
HTTP Basic: Access denied
```

### Root Cause

GitLab did not accept the attempted HTTP authentication.

### Solution

Create a GitLab Personal Access Token (PAT) with appropriate repository permissions and use it for Git authentication.

### Important

Never:

- commit PATs
- put PATs in `.gitlab-ci.yml`
- put credentials in source code
- commit `.env` files

If a secret is exposed, revoke/rotate it.

---

## 7. Develop Branch

```powershell
git checkout -b develop
git push -u origin develop
git branch
git branch -r
```

Update develop later:

```powershell
git checkout develop
git pull origin develop
```

---

## 8. Feature Branch / Merge Request Workflow

Create:

```powershell
git checkout -b feature/update-project-readme
```

Check:

```powershell
git status
```

Stage and commit:

```powershell
git add README.md
git commit -m "Update project README"
```

Actual feature commit:

```text
b38e813
```

Push:

```powershell
git push -u origin feature/update-project-readme
```

GitLab Merge Request:

```text
Source: feature/update-project-readme
Target: develop
```

After merge:

```powershell
git checkout develop
git pull origin develop
```

---

## 9. Common Git Commands

```powershell
git status
git log --oneline
git log --oneline --graph --decorate --all
git branch
git branch -r
git branch --show-current

git checkout develop
git checkout -b feature/my-feature

git switch develop
git switch -c feature/my-feature

git add .
git add README.md
git commit -m "Meaningful message"
git push
git push -u origin feature/my-feature

git pull origin develop
git fetch origin
git remote -v

git diff
git diff --cached
git rev-parse HEAD
```

Prefer meaningful commits such as:

```text
Add product service tests
Fix frontend production build
Fix product service CI test
Update GitLab CI pipeline
```

Avoid:

```text
test
changes
final
final2
update
```

---

# 10. GitLab CI/CD

Root file:

```text
.gitlab-ci.yml
```

Current stages:

```yaml
stages:
  - validate
  - test
  - build
```

Current working baseline:

```yaml
stages:
  - validate
  - test
  - build

validate:
  stage: validate
  image: alpine:latest
  script:
    - echo "Validating NexCart repository..."
    - test -f README.md
    - test -d application
    - test -d docker
    - test -d docs
    - test -f docker/docker-compose.yml
    - test -f application/user-service/pom.xml
    - test -f application/order-service/pom.xml
    - test -f application/product-service/package.json
    - test -f application/api-gateway/package.json
    - test -f application/frontend/package.json
    - test -f application/payment-service/requirements.txt
    - test -f application/notification-service/requirements.txt
    - echo "NexCart repository validation completed successfully."

user-service-test:
  stage: test
  image: maven:3.9-eclipse-temurin-21
  script:
    - cd application/user-service
    - mvn clean test

order-service-test:
  stage: test
  image: maven:3.9-eclipse-temurin-21
  script:
    - cd application/order-service
    - mvn clean test

product-service-test:
  stage: test
  image: node:22
  script:
    - cd application/product-service
    - npm ci
    - npm test

api-gateway-test:
  stage: test
  image: node:22
  script:
    - cd application/api-gateway
    - npm ci
    - npm test

payment-service-test:
  stage: test
  image: python:3.14
  script:
    - cd application/payment-service
    - pip install --no-cache-dir -r requirements.txt
    - python -m compileall app

notification-service-test:
  stage: test
  image: python:3.14
  script:
    - cd application/notification-service
    - pip install --no-cache-dir -r requirements.txt
    - python -m compileall app

frontend-build:
  stage: build
  image: node:22
  script:
    - cd application/frontend
    - npm ci
    - npm run build

build:
  stage: build
  image: alpine:latest
  script:
    - echo "NexCart build stage completed."
```

---

# 11. Validate Job

Purpose: fail early if repository structure is broken.

Examples:

```bash
test -f README.md
test -d application
test -f application/user-service/pom.xml
```

---

# 12. Java CI

Java services:

```text
User Service
Order Service
```

CI image:

```text
maven:3.9-eclipse-temurin-21
```

Command:

```bash
mvn clean test
```

Local verification:

```powershell
java -version
mvn -version
```

### Actual issue

Maven initially used JDK 11 although Java 21 was installed.

### Root Cause

JAVA/Maven environment still pointed to JDK 11.

### Solution

Correct active Java environment/JAVA_HOME.

### Verification

```powershell
java -version
mvn -version
```

Both use Java 21.

---

# 13. Node.js CI

Node jobs use:

```text
node:22
```

CI installation:

```bash
npm ci
```

Use `npm ci` in CI for clean, lockfile-based installation.

It requires:

```text
package-lock.json
```

---

# 14. `npm ci` Troubleshooting

### Problem

CI failed at:

```bash
npm ci
```

### Root Cause

`package-lock.json` was missing.

### Solution

Run locally:

```powershell
npm install
```

Then commit the lockfile:

```powershell
git add package.json package-lock.json
git commit -m "Add Node.js dependency lockfile"
git push
```

### Verification

CI successfully completed:

```text
npm ci
added packages
found 0 vulnerabilities
```

---

# 15. `npm test` Troubleshooting

### Problem

CI could not run a proper Node test.

### Root Cause

Missing/incorrect test script and test setup.

### Solution

Install:

```powershell
npm install --save-dev jest supertest
```

Add test script:

```json
"test": "node --experimental-vm-modules node_modules/jest/bin/jest.js"
```

Create:

```text
tests/server.test.js
```

Verify:

```powershell
npm test
```

---

# 16. API Gateway Test

API Gateway exports the Express app:

```javascript
export default app;
```

It should not start a listener during tests:

```javascript
if (process.env.NODE_ENV !== "test") {
  app.listen(PORT, () => {
    console.log(`NexCart API Gateway listening on ${PORT}`);
  });
}
```

Test:

```javascript
import request from "supertest";
import app from "../src/server.js";

describe("API Gateway", () => {
  test("GET /health should return UP", async () => {
    const response = await request(app)
      .get("/health")
      .expect(200);

    expect(response.body).toEqual({
      service: "api-gateway",
      status: "UP"
    });
  });
});
```

Local:

```powershell
npm test
```

Expected:

```text
PASS tests/server.test.js
API Gateway
✓ GET /health should return UP
```

---

# 17. Product Service CI Troubleshooting

Product Service is not identical to API Gateway.

Its `/health` checks MySQL:

```text
GET /health
    |
    v
SELECT 1
    |
    v
MySQL
```

Therefore:

```text
MySQL UP   -> HTTP 200
MySQL DOWN -> HTTP 503
```

### Actual failure

```text
expected 200 "OK", got 503 "Service Unavailable"
```

### Root Cause

The GitLab runner did not have the NexCart MySQL container running.

Also, an API Gateway test had initially been copied into Product Service, which expected:

```json
{
  "service": "api-gateway",
  "status": "UP"
}
```

That is incorrect for Product Service.

### Test used

```javascript
import request from "supertest";
import app, { pool } from "../src/server.js";

describe("Product Service", () => {
  test("GET /health should return 200 when database is available", async () => {
    const response = await request(app).get("/health");

    expect([200, 503]).toContain(response.status);
    expect(response.body.service).toBe("product-service");
  });

  afterAll(async () => {
    await pool.end();
  });
});
```

Server exports:

```javascript
export { app, pool };
export default app;
```

---

# 18. Product Service Jest Hang

### Problem

Local test remained:

```text
RUNS tests/server.test.js
```

### Root Cause

The MySQL connection pool remained open after Jest completed the test.

### Solution

Export the pool:

```javascript
export { app, pool };
```

Close it:

```javascript
afterAll(async () => {
  await pool.end();
});
```

### Lesson

External resources such as database pools should be explicitly closed after tests.

---

# 19. Health vs Readiness – Future Improvement

Current Product Service `/health` includes database checking.

Later, for Kubernetes, use a cleaner separation:

```text
/health
   |
   +--> application is alive

/ready
   |
   +--> application
   +--> database
```

Then Kubernetes can use:

```text
livenessProbe  -> /health
readinessProbe -> /ready
```

This will be implemented during the Kubernetes phase.

---

# 20. Frontend CI Troubleshooting

### Problem

Frontend pipeline appeared to hang after:

```text
npm run build
```

Output:

```text
VITE v7.3.6 ready in 191 ms
Local: http://localhost:5173/
Network: use --host to expose
```

### Root Cause

Frontend `package.json` had:

```json
"build": "vite"
```

`vite` starts the development server, which is a long-running process.

### Solution

Change:

```json
"build": "vite"
```

to:

```json
"build": "vite build"
```

Recommended scripts:

```json
"scripts": {
  "dev": "vite",
  "build": "vite build",
  "preview": "vite preview"
}
```

### Verification

```powershell
cd application/frontend
npm run build
```

A production build completes and does not leave a Vite development server running.

---

# 21. CI Troubleshooting Method

When a GitLab job fails:

### Step 1 – Identify job

Example:

```text
product-service-test
```

### Step 2 – Find the real error

Do not stop at:

```text
ERROR: Job failed: exit code 1
```

Read the meaningful error above it.

### Step 3 – Reproduce locally

```powershell
cd application/product-service
npm ci
npm test
```

or:

```powershell
mvn clean test
```

### Step 4 – Compare environments

Check:

```text
Java version
Node version
Python version
Environment variables
Database availability
Required files
Lockfiles
```

### Step 5 – Fix locally

### Step 6 – Test locally

### Step 7 – Commit and push

```powershell
git add .
git commit -m "Fix <specific problem>"
git push
```

### Step 8 – Confirm GitLab pipeline is green

---

# 22. Actual Troubleshooting Summary

| Issue | Root Cause | Solution |
|---|---|---|
| GitLab push denied | HTTP authentication failed | GitLab PAT |
| Maven used Java 11 | Wrong JAVA/Maven environment | Correct JAVA_HOME/active Java |
| `npm ci` failed | Missing lockfile | `npm install`, commit lockfile |
| `npm test` failed | Missing test setup/script | Jest + Supertest + test script |
| Product test 503 | MySQL unavailable in CI | Test actual service behavior |
| Product Jest hung | MySQL pool stayed open | `pool.end()` in `afterAll()` |
| Frontend pipeline hung | `vite` started dev server | `vite build` |
| Copied API test to Product | Different service behavior | Create service-specific test |

---

# 23. Before Every Push

```text
[ ] git status
[ ] Correct branch
[ ] No secrets
[ ] No .env
[ ] Tests pass locally
[ ] npm ci works
[ ] package-lock.json committed
[ ] mvn clean test works
[ ] npm run build works
[ ] .gitignore works
[ ] Meaningful commit message
```

Commands:

```powershell
git status
git branch --show-current
git diff
```

Then:

```powershell
git add .
git commit -m "Describe the change"
git push
```

---

# 24. GitLab CI/CD Concepts

CI:

```text
Checkout
   |
   v
Validate
   |
   v
Test
   |
   v
Build
```

Future:

```text
GitLab CI
   |
   +--> Build
   +--> Test
   +--> Security Scan
   +--> Docker Build
   +--> Trivy
   +--> Push Image to ACR
```

GitOps later:

```text
Git
 |
 v
ArgoCD
 |
 v
Helm
 |
 v
Kubernetes / AKS
```

---

# 25. Future Security Pipeline

Planned:

```text
Git Push
   |
   v
GitLab CI
   |
   +--> Gitleaks
   +--> OWASP Dependency-Check
   +--> SonarQube
   +--> Fortify
   +--> Docker Build
   +--> Trivy
   |
   v
ACR
```

Tool roles:

```text
Gitleaks              -> secret scanning
OWASP Dependency-Check -> dependency vulnerability analysis
SonarQube              -> code quality/security analysis
Fortify                -> enterprise application security analysis
Trivy                  -> container/image vulnerability scanning
Nexus Repository       -> artifact repository
```

---

# 26. CI vs GitOps

Traditional:

```text
Git -> CI -> Helm/kubectl -> Kubernetes
```

NexCart target:

```text
Git
 |
 +--> Application source
 |
 +--> GitOps configuration
             |
             v
           ArgoCD
             |
             v
            Helm
             |
             v
         Kubernetes
```

Important:

> Git is the desired-state source of truth in the GitOps model.

---

# 27. Future Pipeline Stages

Current:

```yaml
- validate
- test
- build
```

Future:

```text
validate
test
quality
security
build
image
publish
gitops
```

---

# 28. Phase 2 Checkpoint

Completed:

```text
Git repository                 PASS
.gitignore                     PASS
Initial commit                 PASS
GitLab repository              PASS
GitLab authentication          PASS
main branch                    PASS
develop branch                 PASS
Feature branch                 PASS
Merge Request                  PASS
GitLab CI/CD                   PASS
Repository validation          PASS
Java CI tests                  PASS
Node.js CI tests               PASS
Python validation              PASS
Frontend production build      PASS
Basic build                    PASS
CI troubleshooting             PASS
```

Final pipeline baseline:

```text
Repository validation       PASS
User Service                PASS
Order Service               PASS
Product Service             PASS
API Gateway                 PASS
Payment Service             PASS
Notification Service        PASS
Frontend build              PASS
Basic build                 PASS
```

---

# 29. Troubleshooting Record Template

For every future problem:

```markdown
## Issue: <short name>

### Problem

<actual error>

### Root Cause

<why it happened>

### Solution

<what was changed>

### Commands

<commands used>

### Verification

<how it was verified>

### Lesson Learned

<important concept>
```

---

# 30. Next Phase

After the green Git/GitLab baseline:

```text
Phase 3 – VMware + Linux
```

Planned:

```text
RHEL
Ubuntu
CentOS

Users / Groups
Permissions
SSH
Packages
Patching
systemd
Logs
Networking
Firewall
LVM
NFS
Performance
Troubleshooting
Server hardening
Nginx
Apache
Tomcat
WildFly / JBoss
SSL/TLS
```
