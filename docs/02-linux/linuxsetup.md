Bilkul 👍 **Phase 3.1 ko fast rakhenge.** VMware already hai aur **RHEL + Ubuntu bhi installed hain**, to VM installation dobara nahi karenge.

### Phase 3.1 — VMware Linux Lab Setup

Humara goal sirf itna hai ki dono VMs **proper DevOps lab ke liye ready** hain:

| VM         | Primary Use                                                               |
| ---------- | ------------------------------------------------------------------------- |
| **RHEL**   | Enterprise Linux, Nginx/Apache, systemd, users, security, troubleshooting |
| **Ubuntu** | Docker, Kubernetes, Ansible, DevOps tooling                               |

### Step 1 — Bas ye check karo

**RHEL VM start karo** aur terminal me:

```bash
cat /etc/os-release
hostname
ip addr
free -h
nproc
df -h /
```

Phir **Ubuntu VM** me same commands:

```bash
cat /etc/os-release
hostname
ip addr
free -h
nproc
df -h /
```

================================


Perfect. **Phase 3.1 almost done.** Existing VMs sufficient hain, new VM banane ki zarurat nahi.

### Current Lab Status

| VM      | OS               | CPU |    RAM |  Disk | IP                    | Status |
| ------- | ---------------- | --: | -----: | ----: | --------------------- | ------ |
| Linux-1 | CentOS Stream 10 |   4 | 2.6 GB | 70 GB | 192.168.16.128        | ✅      |
| Linux-2 | Ubuntu 24.04 LTS |  12 | 3.8 GB | 98 GB | 192.168.16.131 / .133 | ✅      |

**Important:** Tumne RHEL bola tha, lekin jo first VM output hai woh **CentOS Stream 10** hai. Ye actually hamare planned Phase 3 ke liye useful hai, kyunki CentOS ko hum **legacy/enterprise-style troubleshooting + WildFly/JBoss** ke liye use kar sakte hain.

Ubuntu already `k8s-master` naam se configured hai, aur Docker bhi installed hai.

### Ek cheez notice hui

Ubuntu ke `ens33` par **2 IPs** hain:

```text
192.168.16.131
192.168.16.133
```

Abhi isko change nahi karte. Pehle connectivity verify karte hain.

### Step 3.1 — Connectivity Test

**CentOS** par:

```bash
ping -c 3 192.168.16.131
```

**Ubuntu** par:

```bash
ping -c 3 192.168.16.128
```

Agar dono mein `0% packet loss` aaye, to **Phase 3.1 complete** maanenge.

Uske baad seedha **Phase 3.2 — Linux Administration** start karenge:

```text
Users & Groups
      ↓
Permissions
      ↓
sudo
      ↓
SSH
      ↓
Packages
      ↓
systemd
      ↓
Logs
```

**Bas ping ka output bhejo.** Uske baad unnecessary VMware setup mein time nahi lagayenge.


===================================



Perfect ✅ **Phase 3.1 — VMware Linux Lab Setup COMPLETE.**

Ab VMware setup par time nahi lagayenge.

## Phase 3.2 — Linux Administration

Hum practical तरीके से करेंगे, mainly **CentOS + Ubuntu dono par**.

### 3.2.1 Users & Groups — Step 1

CentOS par ye commands run karo:

```bash
whoami
id
getent passwd | tail
getent group | tail
```

Phir ek **lab user** banayenge:

```bash
useradd devops
passwd devops
```

Password kuch simple lab password rakh sakte ho.

Verify:

```bash
id devops
getent passwd devops
```

### Goal

Is step mein ye concepts practically cover honge:

```text
useradd
passwd
id
getent
/etc/passwd
/etc/shadow
/etc/group
```

========================================


Perfect ✅ **Users & Groups ka first step successfully complete.**

Tumhare output se:

```text
devops:x:1002:1002::/home/devops:/bin/bash
```

iska matlab:

* Username: `devops`
* UID: `1002`
* Primary GID: `1002`
* Home: `/home/devops`
* Shell: `/bin/bash`

Aur ek useful observation: tumhara `root` already `docker` aur `ollama` groups mein hai.

### Step 2 — Group Management

Ab `devops` ke liye ek proper DevOps group banate hain:

```bash
groupadd devops-team
```

Verify:

```bash
getent group devops-team
```

Ab `devops` user ko group mein add karo:

```bash
usermod -aG devops-team devops
```

Verify:

```bash
id devops
```

Expected mein kuch aisa aana chahiye:

```text
groups=1002(devops),1003(devops-team)
```

### Step 3 — Sudo Access

Pehle check:

```bash
getent group wheel
```

CentOS/RHEL mein normally `wheel` sudo/admin group hota hai.

`devops` ko wheel mein add karo:

```bash
usermod -aG wheel devops
```

Verify:

```bash
id devops
```

Phir user switch:

```bash
su - devops
```

Aur:

```bash
sudo whoami
```

Password `devops` ka dena.

Expected:

```text
root
```

**Ye successful ho gaya to Users & Groups ka practical portion strong ho jayega.** Phir directly **File Permissions (`chmod`, `chown`, `umask`)** par jayenge.


========================================


## Phase 3.2 — File Permissions

Ab practical Linux permission exercise karte hain. **CentOS par** karo.

### Step 1 — Lab directory

```bash
mkdir -p /opt/nexcart-lab
cd /opt/nexcart-lab

touch app.log
echo "NexCart application log" > app.log

ls -l app.log
```

Expected:

```text
-rw-r--r-- ... app.log
```

### Step 2 — Ownership

```bash
chown devops:devops-team app.log
ls -l app.log
```

Ab owner/group hona chahiye:

```text
devops devops-team app.log
```

### Step 3 — Permissions

Ab owner ko read/write, group ko read-only aur others ko no access:

```bash
chmod 640 app.log
ls -l app.log
```

Expected:

```text
-rw-r----- ... app.log
```

Meaning:

```text
6 = rw-   owner
4 = r--   group
0 = ---   others
```

### Step 4 — Directory permission

```bash
mkdir config
chown devops:devops-team config
chmod 750 config

ls -ld config
```

Expected:

```text
drwxr-x--- ... devops devops-team config
```

### Step 5 — `umask`

```bash
umask
```

Phir:

```bash
touch test.txt
mkdir testdir

ls -ld test.txt testdir
```

Yahan hum dekhenge ki **default permissions `umask` se kaise control hoti hain**.

---

Ye complete karne ke baad output sirf ye bhej dena:

```bash
ls -l /opt/nexcart-lab/app.log
ls -ld /opt/nexcart-lab/config
umask
ls -ld /opt/nexcart-lab/test.txt /opt/nexcart-lab/testdir
```

Phir next **SSH + sudo practical** karenge.

========================================

Perfect ✅ **Permissions exactly expected hain.**

Tumhare output se:

```text
app.log    → -rw-r-----  devops devops-team
config/    → drwxr-x---  devops devops-team
umask      → 0022
test.txt   → -rw-r--r--
testdir/   → drwxr-xr-x
```

### Quick understanding

`640`:

```text
Owner  = rw-
Group  = r--
Others = ---
```

`750`:

```text
Owner  = rwx
Group  = r-x
Others = ---
```

`umask 0022` ki wajah se root se create hua:

```text
file      → 644
directory → 755
```

✅ **File Permissions complete.**

---

# Next: SSH Administration

Ab real DevOps environment jaisa setup karte hain.

### Step 1 — SSH service check

CentOS par:

```bash
systemctl status sshd --no-pager
```

Phir:

```bash
ss -tlnp | grep :22
```

### Step 2 — SSH package/version

```bash
rpm -q openssh-server
ssh -V
```

### Step 3 — Ubuntu se CentOS SSH

**Ubuntu VM** par run karo:

```bash
ssh devops@192.168.16.128
```

Password enter karo.

Agar login successful hua to:

```bash
whoami
hostname
id
```

Expected:

```text
devops
localhost.localdomain
uid=1002(devops) ...
```

> Agar SSH connection fail hota hai, **koi configuration change mat karna**. Exact error paste karna—usi ko troubleshoot karenge.

**Pehle CentOS par `systemctl status sshd` aur `ss -tlnp | grep :22` chalao.**
===================================