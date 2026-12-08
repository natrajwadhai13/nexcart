Haan, issue simple hai: **`/home/devops` directory ki ownership/permission galat hai**. `devops` user apne home ke andar `.ssh` directory create nahi kar paa raha.

Tum root se `devops` user create kiye the, isliye pehle ownership check karte hain.

### 1. Root par switch karo

```bash
su -
```

### 2. Home directory ki ownership check karo

```bash
ls -ld /home/devops
```

Agar owner `root root` dikhega, wahi problem hai.

### 3. Ownership `devops` ko do

```bash
chown -R devops:devops /home/devops
```

Permissions bhi set karo:

```bash
chmod 755 /home/devops
```

### 4. DevOps user par wapas jao

```bash
su - devops
```

Check:

```bash
whoami
echo $HOME
```

Expected:

```text
devops
/home/devops
```

### 5. Ab SSH key create karo

```bash
ssh-keygen -t ed25519 -C "natrajwadhai13"
```

Is baar:

```text
Enter file in which to save the key (/home/devops/.ssh/id_ed25519):
```

par **Enter**.

Passphrase ke liye bhi agar VM lab ke liye simple rakhna hai to **Enter → Enter**.

### 6. Verify

```bash
ls -la ~/.ssh
```

Tumhe milna chahiye:

```text
id_ed25519
id_ed25519.pub
```

Public key:

```bash
cat ~/.ssh/id_ed25519.pub
```

Isko GitLab me **SSH Keys** me add karna hai.
GitLab me Preferences → SSH Keys → Add new key me paste karo.

### 7. Phir remote HTTPS → SSH

```bash
cd ~/nexcart
git remote set-url origin git@gitlab.com:natrajwadhai13/nexcart.git
```

Check:

```bash
git remote -v
```

Then:

```bash
ssh -T git@gitlab.com
```

Aur finally:

```bash
git pull origin develop
```

**Sabse pehle `su -` ke baad `ls -ld /home/devops` ka output bhejo.** Agar ownership already correct hai, to hum permission issue ka exact reason check karenge.
