Bilkul. **Next: OWASP ZAP — DAST**.

Iska purpose Trivy se different hai:

```text
Trivy
→ Docker image ke andar vulnerabilities

OWASP ZAP
→ Running web application ko attack/simulate karke vulnerabilities
```

Tumhare NexCart mein ZAP ko **running application URL** ke against chalana hai.

### Recommended flow

```text
GitLab CI
   ↓
Build Docker Images
   ↓
Start NexCart application
   ↓
OWASP ZAP
   ↓
DAST scan
   ↓
HTML/JSON report
   ↓
GitLab Artifacts
```

### Important

Abhi `k8s-master` **OFF** hai, aur ZAP ko running web application chahiye. Isliye ZAP ke liye hum **jenkins-node par temporary NexCart application run** kar sakte hain.

Lekin pehle ye check karte hain ki ZAP install hai ya nahi.

### Step 1 — `jenkins-node` par

```bash
docker images | grep -i zap
```

Agar kuch nahi aata, Docker Hub se ZAP image use karenge — **host par ZAP install karne ki zarurat nahi**.

**Bas iska output bhejo.**

====================================

### Next — OWASP ZAP ko GitLab CI mein add karna

Ab manual ZAP scan successful ho gaya:

```text
FAIL: 0
WARN: 9
PASS: 58
```

Ab usko **GitLab pipeline mein automate** karenge.

Tumhare current setup mein ZAP ko `security` stage mein rakhna hai, lekin ek dependency hai: **NexCart frontend pehle running hona chahiye.**

Isliye security flow:

```text
Build
  ↓
Start NexCart frontend
  ↓
ZAP DAST
  ↓
Report → GitLab Artifact
```

### ZAP job

`.gitlab-ci.yml` mein `security` section ke andar ye add karo:

```yaml
# =========================
# OWASP ZAP - DAST
# =========================

zap-dast:
  stage: security
  tags:
    - nexcart-runner

  script:
    - docker rm -f nexcart-frontend-zap || true
    - docker run -d
      --name nexcart-frontend-zap
      -p 8080:80
      nexcart/frontend:1.0

    - sleep 10

    - mkdir -p zap-reports

    - docker run --rm
      -v "$(pwd)/zap-reports:/zap/wrk:rw"
      ghcr.io/zaproxy/zaproxy:stable
      zap-baseline.py
      -t http://172.17.0.1:8080
      -r zap-report.html

  artifacts:
    when: always
    paths:
      - zap-reports/
    expire_in: 7 days

  after_script:
    - docker rm -f nexcart-frontend-zap || true
```

### Important

Abhi **ZAP warnings se pipeline fail nahi karenge**. Hum report generate kar rahe hain, exactly Trivy ki tarah.

Flow:

```text
GitLab
 ↓
Build NexCart image
 ↓
Security
 ├── Gitleaks
 ├── SonarQube
 ├── Dependency-Check
 ├── Trivy
 └── ZAP
       ↓
   zap-report.html
       ↓
 GitLab Artifact
```

**Ek issue:** tumhara SonarQube server intentionally OFF hai, isliye Sonar job fail ho sakta hai. Baaki security jobs independently execute ho sakte hain depending on pipeline stage/job behavior.

Ab code add karke pipeline run karo. **ZAP job ka output bhejna.**

--
