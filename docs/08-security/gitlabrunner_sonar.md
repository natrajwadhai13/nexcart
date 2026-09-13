This output tells us two things:

1. Docker bridge network is normal:

```text
172.17.0.0/16
```

2. **There is no GitLab Runner container on this Ubuntu VM.**

That's important because your GitLab CI jobs are currently running on a **GitLab Runner somewhere else**, not inside this VM.

Therefore, the GitLab CI job cannot automatically use:

```text
http://localhost:9000
```

because `localhost` inside the CI job means the Runner's machine/container.

### We need to expose SonarQube to the network

Your SonarQube Docker container has:

```text
9000:9000
```

So first verify that Ubuntu's IP can reach it.

Run:

```bash
curl -I http://192.168.16.131:9000
```

Expected something like:

```text
HTTP/1.1 200
```

or another valid HTTP response from SonarQube.

Then check:

```bash
ss -lntp | grep :9000
```

We want:

```text
0.0.0.0:9000
```

or:

```text
:::9000
```

### Important architecture decision

For your **current GitLab.com CI Runner**, the pipeline would need to reach your private VMware VM:

```text
GitLab.com Runner
       │
       │ Internet
       ▼
192.168.16.131:9000
       │
       ▼
SonarQube
```

Your `192.168.16.x` address is a private LAN address, so a GitLab.com shared runner normally **cannot reach it directly**.

We have two good options:

### Option A — Recommended for our project

Install a **GitLab Runner on your Ubuntu VM**:

```text
GitLab
   ↓
GitLab CI
   ↓
Your Ubuntu VM
   ↓
GitLab Runner
   ↓
SonarQube :9000
```

This is actually very useful for your DevOps project because you'll learn:

- GitLab Runner
- Runner registration
- Executor
- Docker executor
- CI job execution
- Private infrastructure CI

### Option B

Expose SonarQube through a secure external endpoint/tunnel.

For this lab, I **don't recommend exposing SonarQube publicly** just to make CI work.

## So I recommend Option A

We'll install **GitLab Runner on the Ubuntu VM**, preferably using the Docker executor. Then your GitLab pipeline can run SonarQube against the local VM.

Before installing it, run:

```bash
curl -I http://192.168.16.131:9000
```

and:

```bash
ss -lntp | grep :9000
```

Paste those two outputs. Then we'll install and register the GitLab Runner.

==================================================

Perfect. VM looks good.

### Step 1 result

| Item          | Result             |
| ------------- | ------------------ |
| OS            | Ubuntu 24.04.4 LTS |
| Hostname      | `jenkins-node`     |
| IP            | `192.168.16.130`   |
| RAM           | 2.8 GiB            |
| Available RAM | 2.4 GiB            |
| CPU           | 8                  |
| Swap          | 3.8 GiB            |

**2.8 GB RAM is enough for GitLab Runner + SonarScanner.** We should avoid running another heavy Kubernetes stack on this VM.

## Step 2 — Update VM and install prerequisites

Run only this:

```bash
apt update && apt upgrade -y
```

Then:

```bash
apt install -y curl wget git ca-certificates unzip
```

Finally verify:

```bash
git --version
curl --version | head -1
```

# Send me the output. Then I'll give you **Step 3 only**.

Perfect. **Step 2 complete.** ✅

## Step 3 — Install GitLab Runner

On **`jenkins-node`**, run:

```bash id="q3q7m8"
curl -L "https://packages.gitlab.com/install/repositories/runner/gitlab-runner/script.deb.sh" | bash
```

Then:

```bash id="p2k1vn"
apt install -y gitlab-runner
```

Verify:

```bash id="r8m4tx"
gitlab-runner --version
systemctl status gitlab-runner --no-pager
```

**Don't register the runner yet.**

Send me the output of these commands, especially the last two. Then I'll give you **Step 4 only**.

=======================

Perfect. **Step 3 complete.** ✅

GitLab Runner `19.3.2` is installed and the service is **active (running)**.

## Step 4 — Get GitLab Runner registration details

Now we need to connect this runner to your **NexCart GitLab project**.

Open your GitLab project:

**NexCart → Settings → CI/CD → Runners**

Look for **New project runner** / **Create project runner**.

Create a runner with:

- **Platform:** Linux
- **Architecture:** `amd64`
- **Tag:** `nexcart-runner`
- **Run untagged jobs:** ON

GitLab will then show you a **runner authentication token**, typically beginning with:

```text
glrt-
```

⚠️ **Do not send the token to me.**

Once you have created the runner, **stop there** and tell me:

> Runner created, token available.

Then I'll give you **Step 5 — register `jenkins-node` with GitLab**.

================================

7.1 Gitleaks ✅
7.2 SonarQube Local Analysis ✅
7.3 GitLab Runner ✅
7.4 SonarQube from GitLab Runner ✅
7.5 SonarQube GitLab CI ✅
7.6 Security Hotspot Review ✅
7.7 Custom Quality Gate ✅
7.8 Quality Gate verified ✅

==========================================

Abhi **Phase 7 — Security** mein ye major items bache hain:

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
