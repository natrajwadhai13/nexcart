Step 1 — Nexus image pull karo

```bash
docker pull sonatype/nexus3:latest
```

Perfect ✅ Nexus image successfully pull ho gayi.

### Step 3 — Nexus data ke liye Docker volume create karo

Nexus ka repository data container ke andar permanently nahi rakhna chahiye. Isliye pehle named volume banayenge:

```bash
docker volume create nexus-data
```

Phir output bhejo.
=========================

Bilkul. 👍 Ab hum **Nexus Repository ko NexCart ke GitLab project ke saath proper end-to-end integrate** karenge.

Hum ek-ek step karenge, aur har step ke baad verification karenge. **Aapke existing Gitleaks, SonarQube, Dependency-Check, Trivy aur ZAP jobs ko disturb nahi karenge.**

## Nexus ka final flow

```text
GitLab
   ↓
GitLab Runner (jenkins-node)
   ↓
Docker Build
   ↓
Trivy Scan
   ↓
Nexus Repository
   ↓
Docker Image stored in Nexus
```

Hum pehle **Docker Hosted Repository** banayenge.

---

# Step 1 — Nexus container start karo

Aapne already ye kar diya:

```bash
docker volume create nexus-data
```

Ab **sirf ye command** run karo:

```bash
docker run -d \
  --name nexus \
  --restart unless-stopped \
  -p 8081:8081 \
  -v nexus-data:/nexus-data \
  sonatype/nexus3:latest
```

Check:

```bash
docker ps
```

Expected:

```text
CONTAINER ID   IMAGE                    STATUS
xxxxx          sonatype/nexus3:latest   Up ...
```

### Important

Nexus first startup mein **2–5 minutes** le sakta hai.

Logs dekhne ke liye:

```bash
docker logs -f nexus
```

Jab ye message dikhe:

```text
Started Sonatype Nexus Repository
```

to `Ctrl+C` press karo.

**Abhi GitLab mein kuch change mat karo.**

Pehle ye container start karke `docker ps` ka output bhejo. Uske baad **Step 2: Nexus Web UI + admin password** karenge.
===================

Next Step — Nexus UI verify karo

jenkins-node ka IP 192.168.16.130 hai, so apne Windows browser mein open karo:

http://192.168.16.130:8081

Username: admin

password - Rakesh@3
docker exec nexus-1 cat /nexus-data/admin.password
=================

Excellent ✅ **Nexus login successful.**

### Step 5 — Create Docker Hosted Repository

Nexus UI mein:

1. **⚙️ Administration** open karo.
2. Left side **Repositories** par click karo.
3. **Create repository** click karo.
4. Repository type select karo:
   **docker (hosted)**
5. Name:

   ```text
   nexcart-docker
   ```
6. **Online** → enabled rehne do.
7. **Deployment policy**:

   ```text
   Allow redeploy
   ```

   Practice project ke liye convenient hai.
8. **HTTP** section mein:

   * HTTP enabled karo
   * Port:

   ```text
   8082
   ```

   ⚠️ Nexus UI already `8081` use kar raha hai, isliye Docker registry ke liye `8082` use karenge.
9. Baaki settings default rehne do.
10. **Create repository** click karo.

Final structure:

```text
Nexus
├── maven-central
├── nuget.org-proxy
└── nexcart-docker    ← our repository
```

**Abhi sirf repository create karo.** Create hone ke baad screenshot ya batao `nexc​art-docker` repository successfully create ho gayi.
=============

Good catch 👍 **Port 8082 host par exposed nahi hai.**

Current:

```text
0.0.0.0:8081->8081/tcp
```

Repository Nexus UI mein create ho gayi hai, but Docker clients ko `192.168.16.130:8082` se access karne ke liye container start time par `8082:8082` mapping chahiye.

### Step 7 — Nexus ko 8082 ke saath recreate karo

**Data safe hai**, because `nexus-data` named volume use ho raha hai.

Pehle stop/remove:

```bash
docker stop nexus-1
docker rm nexus-1
```

Phir:

```bash
docker run -d \
  --name nexus-1 \
  --restart unless-stopped \
  -p 8081:8081 \
  -p 8082:8082 \
  -v nexus-data:/nexus-data \
  sonatype/nexus3:latest
```

Phir verify:

```bash
docker ps --filter name=nexus-1
```

Expected:

```text
0.0.0.0:8081->8081/tcp
0.0.0.0:8082->8082/tcp
```

**Abhi bas ye step karo aur `docker ps` output bhejo.**


=========================
Exactly 👍 Error ka reason clear hai:

```text
http: server gave HTTP response to HTTPS client
```

Nexus ka Docker repository humne **HTTP** par configure kiya hai (`8082`), lekin Docker by default registry ko **HTTPS** maan raha hai.

Practice environment mein hum `192.168.16.130:8082` ko Docker ke **insecure registry** ke roop mein configure karenge.

### Step 10 — Docker daemon mein insecure registry add karo

`jenkins-node` par:

```bash id="n5x4z8"
sudo mkdir -p /etc/docker
sudo nano /etc/docker/daemon.json
```

File mein ye rakho:

```json
{
  "insecure-registries": [
    "192.168.16.130:8082"
  ]
}
```

Save:

```text
Ctrl+O
Enter
Ctrl+X
```

Phir **abhi Docker restart mat karo**. Pehle mujhe `cat` ka output bhejo:

```bash id="v9v7k3"
cat /etc/docker/daemon.json
```

Main next step mein Docker restart + verify karwaunga.
============================

Perfect ✅ `daemon.json` bilkul correct hai.

### Step 11 — Docker restart karo

Ab sirf ye run karo:

```bash
sudo systemctl restart docker
```

Phir verify:

```bash
sudo systemctl status docker --no-pager
```

Agar `active (running)` dikhe, **status ka output bhejo**. Uske baad `docker login` retry karenge.
=================

Perfect ✅ Docker restart successful hai:

```text
Active: active (running)
```

Nexus ke `8081` aur `8082` ports bhi correctly running hain.

### Step 12 — Docker login retry karo

Ab ye command run karo:

```bash
docker login 192.168.16.130:8082
```

Enter:

```text
Username: admin
Password: <Nexus admin password>
```

Expected:

```text
Login Succeeded
```

**Password yahan mat bhejna.** Sirf login ka result bhejo.
========================

Perfect 👍 Images available hain. Hum **`product-service:1.0`** se pehle complete manual Nexus push test karenge.

### Step 14 — Image ko Nexus ke liye tag karo

Nexus Docker Hosted Repository ka path:

```text
192.168.16.130:8082
```

Run:

```bash id="6zqk9v"
docker tag nexcart/product-service:1.0 \
  192.168.16.130:8082/nexcart/product-service:1.0
```

Phir verify:

```bash id="2o6f1k"
docker images | grep 192.168.16.130
```

Expected:

```text
192.168.16.130:8082/nexcart/product-service   1.0
```

**Abhi push mat karna.** Pehle tag ka output bhejo. Uske baad next step mein Nexus mein push karenge.


=========================
Perfect ✅ Tagging successfully ho gayi.

Ab image Nexus ke format mein ready hai:

```text
192.168.16.130:8082/nexcart/product-service:1.0
```

### Step 15 — Image Nexus mein push karo

Run:

```bash id="r5zq1k"
docker push 192.168.16.130:8082/nexcart/product-service:1.0
```

Expected output mein kuch aisa aayega:

```text
The push refers to repository [192.168.16.130:8082/nexcart/product-service]
...
1.0: digest: sha256:...
```

**Ye step complete hone ke baad output bhejo.** Phir hum Nexus UI mein verify karenge ki image actually repository mein store hui hai.
=====================

Excellent! 🎯 **Nexus Docker push successfully completed.**

Ye important proof hai:

```text id="y8f4gq"
The push refers to repository
[192.168.16.130:8082/nexcart/product-service]

1.0: digest: sha256:56e2c4...
```

Matlab complete flow working:

```text
NexCart Docker Image
        ↓
Docker Tag
        ↓
Nexus Docker Hosted Repository
        ↓
docker push
        ↓
Image stored in Nexus ✅
```

### Step 16 — Nexus UI mein verify karo

Browser mein:

```text
http://192.168.16.130:8081
```

Then:

**Repositories → nexcart-docker**

Wahan `product-service` ke andar `1.0` component/image dikhna chahiye.

**Abhi sirf UI mein verify karo aur batao `product-service:1.0` visible hai ya nahi.**

Uske baad next step sabse important hoga:

**GitLab CI → Docker Build → Trivy → Nexus Push**

Yani manual `docker push` ko automatically `.gitlab-ci.yml` mein integrate karenge.

=======================

Perfect. Ab **manual Nexus push successful** hai, so ab actual DevOps integration karte hain:

```text
GitLab
   ↓
GitLab Runner (jenkins-node)
   ↓
Docker Build
   ↓
Trivy Scan
   ↓
Nexus Docker Registry
   ↓
Docker Push
```

Aapke existing pipeline mein Docker build aur Trivy already hai. Ab hum **Nexus Push job** add karenge.

## Step 17 — GitLab CI mein Nexus credentials create karo

GitLab project open karo:

**NexCart → Settings → CI/CD → Variables**

**Add variable**:

### Variable 1

```text
Key: NEXUS_USERNAME
Value: admin
```

Options:

```text
☑ Mask variable
```

### Variable 2

```text
Key: NEXUS_PASSWORD
Value: <your Nexus admin password>
```

Options:

```text
☑ Mask variable
```

⚠️ Password mujhe mat bhejna.

### Variable 3

```text
Key: NEXUS_REGISTRY
Value: 192.168.16.130:8082
```

Isko mask karne ki zarurat nahi hai.

---

## Step 18 — `.gitlab-ci.yml` mein Nexus job add karo

Aapke existing stages:

```yaml
stages:
  - validate
  - test
  - build
  - security
```

**Nexus push ko `security` ke baad ek separate `publish` stage mein rakhna better hai.**

Change:

```yaml
stages:
  - validate
  - test
  - build
  - security
  - publish
```

Phir existing jobs ke **neeche** ye job add karo:

```yaml
nexus-push:
  stage: publish
  tags:
    - nexcart-runner
  script:
    - echo "$NEXUS_PASSWORD" | docker login "$NEXUS_REGISTRY" -u "$NEXUS_USERNAME" --password-stdin

    - docker tag nexcart/product-service:1.0 "$NEXUS_REGISTRY/nexcart/product-service:1.0"

    - docker push "$NEXUS_REGISTRY/nexcart/product-service:1.0"

    - docker logout "$NEXUS_REGISTRY"
```

### Is job mein kya ho raha hai?

```text
NEXUS_PASSWORD
      ↓
docker login
      ↓
product-service:1.0
      ↓
docker tag
      ↓
192.168.16.130:8082/nexcart/product-service:1.0
      ↓
docker push
      ↓
Nexus
```

---

## Step 19 — Git commit + push

Local NexCart project mein:

```bash
git status
```

Then:

```bash
git add .gitlab-ci.yml
```

```bash
git commit -m "Add Nexus Docker image publishing"
```

Then:

```bash
git push origin develop
```

Pipeline automatically trigger hogi.

---

## Expected GitLab pipeline

Aapko stages kuch aise dikhengi:

```text
validate
   ✅

test
   ✅

build
   ✅

security
   ├── Gitleaks       ✅
   ├── SonarQube      ✅/depends on server
   ├── Dependency     ✅
   ├── Trivy          ✅
   └── ZAP            ✅

publish
   └── Nexus Push     ✅
```

Aur Nexus mein:

```text
nexc​art-docker
└── nexcart
    └── product-service
        └── 1.0
```

### Important

Abhi **sirf `product-service` publish kar rahe hain** intentionally. Pehle GitLab CI integration verify karenge. Successful hone ke baad same job ko **all 7 NexCart images** ke liye extend karenge.

**Ab Step 17 mein GitLab Variables create karo.** Password ko chat mein paste nahi karna. Uske baad mujhe bas `variables created` bolo; phir `.gitlab-ci.yml` update karenge.
======================

Bilkul. 👍 Ab **Nexus Repository integration ko complete** karte hain — manual push se lekar **all 7 NexCart Docker images → Nexus via GitLab CI/CD** tak.

Aapke current setup ko preserve karenge. **SonarQube ko touch nahi karenge.**

---

# Nexus Repository — Complete Integration

## Final flow

```text
GitLab
   ↓
Validate
   ↓
Test
   ↓
Docker Build
   ↓
Security
 ├── Gitleaks
 ├── SonarQube
 ├── Dependency-Check
 ├── Trivy
 └── OWASP ZAP
   ↓
Publish
   ↓
Nexus Repository
   ↓
7 Docker Images
```

Images:

```text
api-gateway
frontend
notification-service
order-service
payment-service
product-service
user-service
```

---

# Step 1 — Nexus container verify

`jenkins-node` par:

```bash
docker ps --filter name=nexus-1
```

Expected:

```text
0.0.0.0:8081-8082->8081-8082/tcp
```

Aapke case mein already correct hai. ✅

---

# Step 2 — Nexus Repository verify

Browser:

```text
http://192.168.16.130:8081
```

Go to:

```text
Repositories
    ↓
nexcart-docker
```

Repository type:

```text
docker (hosted)
```

HTTP port:

```text
8082
```

Already completed. ✅

---

# Step 3 — Docker insecure registry

`jenkins-node`:

```bash
cat /etc/docker/daemon.json
```

Expected:

```json
{
  "insecure-registries": [
    "192.168.16.130:8082"
  ]
}
```

Already completed. ✅

---

# Step 4 — Nexus credentials in GitLab

GitLab:

```text
Project
 → Settings
 → CI/CD
 → Variables
```

These variables hone chahiye:

| Variable         | Value                 |
| ---------------- | --------------------- |
| `NEXUS_USERNAME` | `admin`               |
| `NEXUS_PASSWORD` | Nexus password        |
| `NEXUS_REGISTRY` | `192.168.16.130:8082` |

For your current `develop` practice branch:

```text
Protected = OFF
```

For password:

```text
Masked = ON
```

For registry:

```text
Masked = OFF
```

Aap already ye update kar chuke ho. ✅

---

# Step 5 — Existing Docker images verify

`jenkins-node`:

```bash
docker images | grep nexcart
```

Expected:

```text
nexcart/api-gateway:1.0
nexcart/frontend:1.0
nexcart/notification-service:1.0
nexcart/order-service:1.0
nexcart/payment-service:1.0
nexcart/product-service:1.0
nexcart/user-service:1.0
```

Already available. ✅

---

# Step 6 — Replace `nexus-push` job

Current job:

```yaml
nexus-push:
  stage: publish
  tags:
    - nexcart-runner
  script:
    - echo "$NEXUS_PASSWORD" | docker login "$NEXUS_REGISTRY" -u "$NEXUS_USERNAME" --password-stdin

    - docker tag nexcart/product-service:1.0 "$NEXUS_REGISTRY/nexcart/product-service:1.0"

    - docker push "$NEXUS_REGISTRY/nexcart/product-service:1.0"

    - docker logout "$NEXUS_REGISTRY"
```

Isko **completely replace** karo with:

```yaml
# =========================
# Nexus Repository
# =========================

nexus-push:
  stage: publish
  tags:
    - nexcart-runner

  script:
    - echo "$NEXUS_PASSWORD" | docker login "$NEXUS_REGISTRY" -u "$NEXUS_USERNAME" --password-stdin

    - |
      for image in \
        api-gateway \
        frontend \
        notification-service \
        order-service \
        payment-service \
        product-service \
        user-service
      do
        echo "Publishing $image:1.0 to Nexus..."

        docker tag \
          "nexcart/$image:1.0" \
          "$NEXUS_REGISTRY/nexcart/$image:1.0"

        docker push \
          "$NEXUS_REGISTRY/nexcart/$image:1.0"
      done

    - docker logout "$NEXUS_REGISTRY"
```

### Isme kya ho raha hai?

Ye loop automatically 7 images process karega:

```text
api-gateway
     ↓
frontend
     ↓
notification-service
     ↓
order-service
     ↓
payment-service
     ↓
product-service
     ↓
user-service
```

Har image:

```text
nexcart/image:1.0
       ↓
docker tag
       ↓
192.168.16.130:8082/nexcart/image:1.0
       ↓
docker push
       ↓
Nexus
```

---

# Step 7 — Git commit

Project root mein:

```bash
git status
```

Then:

```bash
git add .gitlab-ci.yml
```

Commit:

```bash
git commit -m "Publish all NexCart images to Nexus"
```

Push:

```bash
git push origin develop
```

---

# Step 8 — GitLab Pipeline

Pipeline automatically start hogi.

Expected:

```text
validate
   ├── runner-test             ✅
   └── validate                ✅

test
   ├── api-gateway-test        ✅
   ├── notification-test       ✅
   ├── order-service-test      ✅
   ├── payment-service-test    ✅
   ├── product-service-test    ✅
   └── user-service-test       ✅

build
   ├── build                   ✅
   ├── build-images            ✅
   └── frontend-build          ✅

security
   ├── gitleaks                ✅
   ├── sonarqube               ⚠️ allowed failure
   ├── dependency-check        ✅
   ├── trivy                   ✅
   └── zap-dast                ✅

publish
   └── nexus-push              ✅
```

---

# Step 9 — `nexus-push` logs verify

GitLab mein:

```text
Pipeline
  ↓
nexus-push
  ↓
Job log
```

Aapko approximately ye dikhega:

```text
Publishing api-gateway:1.0 to Nexus...
...
Publishing frontend:1.0 to Nexus...
...
Publishing notification-service:1.0 to Nexus...
...
Publishing order-service:1.0 to Nexus...
...
Publishing payment-service:1.0 to Nexus...
...
Publishing product-service:1.0 to Nexus...
...
Publishing user-service:1.0 to Nexus...
```

Har image ke end mein:

```text
1.0: digest: sha256:...
```

aur final:

```text
Job succeeded
```

---

# Step 10 — Nexus UI verify

Nexus:

```text
http://192.168.16.130:8081
```

Go:

```text
Repositories
    ↓
nexcart-docker
```

Ab 7 images available honi chahiye:

```text
nexcart/
├── api-gateway
│   └── 1.0
├── frontend
│   └── 1.0
├── notification-service
│   └── 1.0
├── order-service
│   └── 1.0
├── payment-service
│   └── 1.0
├── product-service
│   └── 1.0
└── user-service
    └── 1.0
```

---

# Step 11 — Docker pull test

Ye important verification hai.

`jenkins-node` par pehle login:

```bash
docker login 192.168.16.130:8082
```

Then ek image remove karo:

```bash
docker rmi 192.168.16.130:8082/nexcart/product-service:1.0
```

Ab Nexus se pull:

```bash
docker pull 192.168.16.130:8082/nexcart/product-service:1.0
```

Expected:

```text
Status: Downloaded newer image for ...
```

Ye prove karega:

```text
Nexus
  ↓
Docker Registry
  ↓
Image Storage
  ↓
Docker Pull
```

---

# Step 12 — Important DevOps concept

Interview mein aap isko aise explain kar sakte ho:

> **"In my NexCart project, I integrated Nexus Repository as a private artifact and Docker image repository. During the GitLab CI/CD pipeline, Docker images are built on the GitLab Runner and scanned using Trivy. After successful security scanning, the images are tagged with the Nexus registry URL and pushed to a Docker Hosted Repository in Nexus. This allows us to maintain versioned and centrally managed Docker images instead of relying directly on a public registry."**

Short flow:

```text
GitLab
 ↓
Build
 ↓
Trivy
 ↓
Nexus
 ↓
Versioned Docker Image
```

---

# Step 13 — Nexus + Trivy distinction

Interview ke liye ye difference yaad rakho:

| Tool                 | Purpose                           |
| -------------------- | --------------------------------- |
| **Nexus Repository** | Artifact/Image storage            |
| **Trivy**            | Container vulnerability scanning  |
| **Gitleaks**         | Secret scanning                   |
| **SonarQube**        | Code quality/SAST                 |
| **Dependency-Check** | Dependency vulnerability scanning |
| **OWASP ZAP**        | DAST                              |

So:

> **Nexus security scanner nahi hai. Nexus repository manager hai.**

---

# Step 14 — Current Security Phase final status

Aapka Phase 8-type Security/Repository setup ab:

```text
Gitleaks
   ✅

SonarQube
   ✅ Integrated
   ⚠️ allow_failure

OWASP Dependency-Check
   ✅

Trivy
   ✅

OWASP ZAP
   ✅

Nexus Repository
   ✅
```

And Nexus:

```text
Manual Docker Push
        ✅

GitLab CI Product Image Push
        ✅

GitLab CI All 7 Images
        🔄 After this change
```

### One important point

**Fortify ab next hai.** Nexus ko aur complicated karne ki zarurat nahi hai. Once the 7-image pipeline runs successfully, Nexus portion is complete and we'll move directly to **Fortify SAST integration**.
