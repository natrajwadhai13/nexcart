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
