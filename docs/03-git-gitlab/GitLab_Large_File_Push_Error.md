# GitLab – Large File Push Error & Git History Cleanup

## 1. Problem

GitLab repository me code push karte time push reject ho gaya because repository me ek **897 MiB** ki large file Git history me present thi.

### Push Command

```bash
git push origin develop:develop
```

### Error

```text
remote: GitLab: You are attempting to check in one or more blobs which exceed the 100.0MiB limit:

remote:
remote: - 531c59bafbb0917aae559b38f0a60838e8f561ed (897 MiB)

remote: To resolve this error, you must either reduce the size of the above blobs, or utilize LFS.

! [remote rejected] develop -> develop (pre-receive hook declined)

error: failed to push some refs to 'https://gitlab.com/natrajwadhai13/nexcart.git'
```

---

# 2. Root Cause

GitLab has a **100 MiB per-file push limit**.

The problematic Git blob was:

```text
531c59bafbb0917aae559b38f0a60838e8f561ed
```

Size:

```text
897 MiB
```

First, the file path was identified using:

### PowerShell

```powershell
git rev-list --objects --all | Select-String "531c59bafbb0917aae559b38f0a60838e8f561ed"
```

Output:

```text
531c59bafbb0917aae559b38f0a60838e8f561ed nexcart-images.tar
```

So the problematic file was:

```text
nexcart-images.tar
```

---

# 3. Important Understanding

Simply deleting the file from the working directory is **not enough**.

For example:

```bash
rm nexcart-images.tar
git add .
git commit -m "Remove large file"
git push
```

may still fail.

### Why?

Because the large file can still exist inside **Git commit history**.

GitLab checks the objects being pushed, including historical blobs.

Therefore, the file must be removed from **Git history**, not only from the current working directory.

---

# 4. Solution

We used `git-filter-repo` to completely remove the large file from Git history.

## Step 1 – Check git-filter-repo

```powershell
git filter-repo --version
```

Example output:

```text
a40bce548d2c
```

If not installed:

```powershell
pip install git-filter-repo
```

---

# 5. Remove Large File From Git History

The problematic file was:

```text
nexcart-images.tar
```

Run:

```powershell
git filter-repo --path nexcart-images.tar --invert-paths --force
```

### Meaning

```text
--path nexcart-images.tar
```

Selects the problematic file.

```text
--invert-paths
```

Means remove that path instead of keeping it.

```text
--force
```

Allows history rewriting when the repository is not detected as a fresh clone.

### Result

```text
Parsed 19 commits
New history written
Repacking/cleaning...
Completely finished
```

This means the large file was removed from the Git history.

---

# 6. Verify Large File Was Removed

PowerShell:

```powershell
git rev-list --objects --all | Select-String "nexcart-images.tar"
```

Expected:

```text
No output
```

This confirms that the file is no longer referenced by the reachable Git history.

Also check:

```powershell
git status
```

Expected:

```text
On branch develop
nothing to commit, working tree clean
```

---

# 7. Important – git-filter-repo Removes `origin`

After running `git-filter-repo`, Git may remove the `origin` remote intentionally.

Check:

```powershell
git remote -v
```

If there is no output, add the GitLab repository again:

```powershell
git remote add origin https://gitlab.com/natrajwadhai13/nexcart.git
```

Verify:

```powershell
git remote -v
```

Expected:

```text
origin  https://gitlab.com/natrajwadhai13/nexcart.git (fetch)
origin  https://gitlab.com/natrajwadhai13/nexcart.git (push)
```

---

# 8. Push Rewritten History

Because Git history was rewritten, a normal push may not work.

First fetch the remote:

```powershell
git fetch origin
```

Then push using:

```powershell
git push origin develop --force-with-lease
```

### Why `--force-with-lease`?

History was rewritten locally, so Git needs a forced update.

`--force-with-lease` is safer than:

```bash
git push --force
```

because it provides protection against overwriting unexpected remote changes.

---

# 9. Prevent the File From Being Added Again

Since `nexcart-images.tar` is not required in Git, add it to `.gitignore`.

PowerShell:

```powershell
Add-Content .gitignore "`nnexcart-images.tar"
```

Then:

```powershell
git add .gitignore
git commit -m "Ignore large tar file"
```

Push normally:

```powershell
git push origin develop
```

---

# 10. Final Verification

Check:

```powershell
git status
```

Check remote:

```powershell
git remote -v
```

Check branch:

```powershell
git branch --show-current
```

Expected:

```text
develop
```

Check that the large file is gone:

```powershell
git rev-list --objects --all | Select-String "nexcart-images.tar"
```

Expected:

```text
No output
```

---

# 11. Complete Troubleshooting Commands

For future reference:

```powershell
# Identify large blob
git rev-list --objects --all | Select-String "BLOB_ID"

# Check git-filter-repo
git filter-repo --version

# Remove large file from Git history
git filter-repo --path nexcart-images.tar --invert-paths --force

# Verify removal
git rev-list --objects --all | Select-String "nexcart-images.tar"

# Check remote
git remote -v

# Add remote if removed
git remote add origin https://gitlab.com/natrajwadhai13/nexcart.git

# Get latest remote information
git fetch origin

# Push rewritten history safely
git push origin develop --force-with-lease

# Ignore the file in future
Add-Content .gitignore "`nnexcart-images.tar"

git add .gitignore
git commit -m "Ignore large tar file"
git push origin develop
```

---

# 12. Key Learning

### `git rm` vs `git-filter-repo`

```text
git rm file
     ↓
Removes file from current version
     ↓
Old file may still exist in Git history
```

Whereas:

```text
git filter-repo
     ↓
Rewrites Git history
     ↓
Removes the file from historical commits
     ↓
Large blob is no longer part of the rewritten history
```

### Remember

```text
Large file < 100 MiB
    → Normal Git push

Large file > 100 MiB
    → Remove it from Git history
      OR
    → Use Git LFS if the file is actually required
```

For build artifacts, VM images, large `.tar`, `.zip`, generated files, logs, etc., prefer **not committing them to the normal Git repository**.
