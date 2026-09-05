Bilkul. 👍 Aapke **NexCart DevOps project ke notes** ke liye Git + GitLab ka complete practical command reference bana dete hain — **repository create se lekar login/authentication, branch, commit, push, MR, merge, pull, conflict aur rollback** tak.

# Git + GitLab Workflow — Commands

## 1. Git Installation & Configuration

### Check Git version

```powershell
git --version
```

### Check Git configuration

```powershell
git config --list
```

### Configure username

```powershell
git config --global user.name "Your Name"
```

### Configure email

```powershell
git config --global user.email "your-email@example.com"
```

### Verify

```powershell
git config --global user.name
git config --global user.email
```

> **Note:** Git `user.name` GitLab login username nahi hai. Ye commit ke author ka naam hota hai.

---

# 2. Create Local Git Repository

Go to project directory:

```powershell
cd D:\Project\nexcart_Project\nexcart
```

Initialize Git:

```powershell
git init
```

Check status:

```powershell
git status
```

Check repository root:

```powershell
git rev-parse --show-toplevel
```

---

# 3. `.gitignore`

Create:

```text
.gitignore
```

Typical entries:

```gitignore
**/target/
**/node_modules/
**/.venv/
**/__pycache__/
.env
.env.*
*.log
.idea/
.vscode/
**/.terraform/
*.tfstate
*.tfstate.*
*.tfvars
```

Check ignored files:

```powershell
git check-ignore -v path/to/file
```

Example:

```powershell
git check-ignore -v application\frontend\node_modules\*
```

---

# 4. Check Files

See current changes:

```powershell
git status
```

See changed files:

```powershell
git status --short
```

See differences:

```powershell
git diff
```

---

# 5. Stage Files

Stage one file:

```powershell
git add README.md
```

Stage multiple:

```powershell
git add README.md docker\docker-compose.yml
```

Stage everything:

```powershell
git add .
```

Check staging:

```powershell
git status
```

### Unstage file

```powershell
git restore --staged README.md
```

---

# 6. Create Commit

```powershell
git commit -m "Initial commit"
```

Example:

```powershell
git commit -m "docs: update Git workflow in README"
```

View commits:

```powershell
git log
```

Short format:

```powershell
git log --oneline
```

Graph:

```powershell
git log --oneline --graph --all
```

---

# 7. Create GitLab Repository

GitLab UI:

```text
GitLab
  ↓
New project
  ↓
Create blank project
  ↓
Project name: nexcart
  ↓
Visibility: Private
```

### Important

If local repository already has:

```text
README.md
.gitignore
```

don't initialize the new GitLab repository with another README.

---

# 8. GitLab Authentication

For HTTPS Git operations, GitLab may require a **Personal Access Token (PAT)** rather than your normal account password.

When prompted:

```text
Username:
```

use your GitLab username.

```text
Password:
```

use your **Personal Access Token**.

Typical token scope required for pushing:

```text
write_repository
```

Never commit the token into:

```text
.git
.env
source code
README
```

---

# 9. Connect Local Repository to GitLab

Check existing remotes:

```powershell
git remote -v
```

Add GitLab remote:

```powershell
git remote add origin https://gitlab.com/USERNAME/PROJECT.git
```

For NexCart:

```powershell
git remote add origin https://gitlab.com/natrajwadhai13/nexcart.git
```

Verify:

```powershell
git remote -v
```

Expected:

```text
origin  https://gitlab.com/.../nexcart.git (fetch)
origin  https://gitlab.com/.../nexcart.git (push)
```

---

# 10. Push First Commit

```powershell
git push -u origin main
```

`-u` establishes upstream tracking.

After that, normally:

```powershell
git push
```

is enough.

---

# 11. Branches

List local branches:

```powershell
git branch
```

List all branches:

```powershell
git branch -a
```

Create branch:

```powershell
git branch develop
```

Create and switch:

```powershell
git checkout -b develop
```

Modern command:

```powershell
git switch -c develop
```

Switch branch:

```powershell
git checkout develop
```

or:

```powershell
git switch develop
```

Delete local branch:

```powershell
git branch -d branch-name
```

Force delete:

```powershell
git branch -D branch-name
```

---

# 12. NexCart Branch Strategy

For our project:

```text
main
 │
 └── develop
      │
      ├── feature/...
      ├── bugfix/...
      └── hotfix/...
```

Create develop:

```powershell
git checkout -b develop
```

Push:

```powershell
git push -u origin develop
```

Create feature:

```powershell
git checkout -b feature/my-feature
```

Example:

```powershell
git checkout -b feature/update-project-readme
```

---

# 13. Feature Branch Workflow

Typical workflow:

```powershell
git checkout develop
git pull origin develop
git checkout -b feature/new-feature
```

Make changes.

Check:

```powershell
git status
```

Review:

```powershell
git diff
```

Stage:

```powershell
git add .
```

Commit:

```powershell
git commit -m "feat: add new feature"
```

Push:

```powershell
git push -u origin feature/new-feature
```

---

# 14. GitLab Merge Request

GitLab:

```text
feature/new-feature
       ↓
   Merge Request
       ↓
    develop
```

Create MR:

```text
Source:
feature/new-feature

Target:
develop
```

After review:

```text
Merge
```

Then locally:

```powershell
git checkout develop
git pull origin develop
```

---

# 15. Pull Latest Changes

Fetch + merge:

```powershell
git pull
```

Explicit:

```powershell
git pull origin develop
```

Example:

```powershell
git checkout develop
git pull origin develop
```

---

# 16. Fetch Without Merging

```powershell
git fetch
```

All remotes:

```powershell
git fetch --all
```

Then inspect:

```powershell
git branch -a
```

---

# 17. Remote Branches

List:

```powershell
git branch -r
```

All:

```powershell
git branch -a
```

Push new branch:

```powershell
git push -u origin feature/my-feature
```

Delete remote branch:

```powershell
git push origin --delete feature/my-feature
```

---

# 18. Rename Branch

Rename current branch:

```powershell
git branch -m old-name new-name
```

Example:

```powershell
git branch -m master main
```

Push renamed branch:

```powershell
git push -u origin main
```

---

# 19. Undo Changes

### Discard unstaged changes

```powershell
git restore README.md
```

### Unstage

```powershell
git restore --staged README.md
```

### Amend last commit

```powershell
git commit --amend
```

Change commit message:

```powershell
git commit --amend -m "new message"
```

---

# 20. Revert a Commit

Safe for shared branches:

```powershell
git revert COMMIT_ID
```

Example:

```powershell
git revert b38e813
```

Then:

```powershell
git push
```

**For shared `main`/`develop`, prefer `git revert` rather than rewriting history.**

---

# 21. Reset

Soft reset:

```powershell
git reset --soft HEAD~1
```

Mixed reset:

```powershell
git reset HEAD~1
```

Hard reset:

```powershell
git reset --hard HEAD~1
```

⚠️ `--hard` can permanently discard local changes.

---

# 22. Compare Branches

Compare current changes:

```powershell
git diff
```

Compare two branches:

```powershell
git diff main..develop
```

Compare commits:

```powershell
git diff COMMIT1..COMMIT2
```

---

# 23. Show Commit Details

```powershell
git show COMMIT_ID
```

Example:

```powershell
git show b38e813
```

---

# 24. Find Previous Commits

```powershell
git log --oneline
```

Example:

```text
37b6fc1 docs: update Git workflow in README
5618659 Initial commit - NexCart application and documentation
```

---

# 25. Git Stash

Temporarily save uncommitted changes:

```powershell
git stash
```

View stash:

```powershell
git stash list
```

Restore:

```powershell
git stash pop
```

Apply without deleting stash:

```powershell
git stash apply
```

Delete stash:

```powershell
git stash drop
```

---

# 26. Merge Local Branch

Example:

```powershell
git checkout develop
git merge feature/my-feature
```

Then:

```powershell
git push origin develop
```

For our **GitLab workflow**, however, we'll normally use a **Merge Request** instead of directly merging locally.

---

# 27. Merge Conflict

If:

```text
CONFLICT
```

appears:

```powershell
git status
```

Open conflicted files and resolve:

```text
<<<<<<< HEAD
current code
=======
incoming code
>>>>>>> feature/my-feature
```

After resolving:

```powershell
git add .
git commit
```

Then:

```powershell
git push
```

---

# 28. Abort Merge

If you want to cancel the merge:

```powershell
git merge --abort
```

---

# 29. Useful Git Inspection Commands

Repository information:

```powershell
git remote -v
```

Current branch:

```powershell
git branch --show-current
```

Tracking branch:

```powershell
git status -sb
```

Git configuration:

```powershell
git config --list
```

Last commit:

```powershell
git log -1
```

All commits graph:

```powershell
git log --oneline --graph --decorate --all
```

---

# 30. Complete Daily DevOps Git Workflow

This is the **most important section for your notes**.

### Start work

```powershell
git checkout develop
git pull origin develop
```

### Create feature

```powershell
git checkout -b feature/my-feature
```

### Work

```powershell
git status
git diff
```

### Stage

```powershell
git add .
```

### Commit

```powershell
git commit -m "feat: description"
```

### Push

```powershell
git push -u origin feature/my-feature
```

### GitLab

```text
Create Merge Request

feature/my-feature
        ↓
     develop
```

### After MR merge

```powershell
git checkout develop
git pull origin develop
```

### Production release

Later:

```text
develop
   ↓
Merge Request
   ↓
main
   ↓
GitLab CI/CD
   ↓
Docker
   ↓
Kubernetes
   ↓
ArgoCD
```

---

# 31. NexCart Git Workflow

For **our actual NexCart project**, remember this:

```text
                    GitLab
                       │
                 ┌─────┴─────┐
                 │           │
               main       develop
                             │
                 ┌───────────┼───────────┐
                 │           │           │
              feature      feature      bugfix
                 │           │           │
                 └───────────┴───────────┘
                             │
                       Merge Request
                             │
                             ▼
                          develop
                             │
                       Merge Request
                             │
                             ▼
                            main
```

And the commands we've **actually verified in NexCart** are:

```powershell
git init
git status
git add .
git commit -m "Initial commit - NexCart application and documentation"
git remote add origin https://gitlab.com/natrajwadhai13/nexcart.git
git push -u origin main
git checkout -b develop
git push -u origin develop
git checkout -b feature/update-project-readme
git add README.md
git commit -m "docs: update Git workflow in README"
git push -u origin feature/update-project-readme
git checkout develop
git pull origin develop
```

So this isn't just theory—we've already completed the **local Git → GitLab → feature branch → Merge Request → develop** workflow on NexCart. ✅

### Phase 2 status

**Git + GitLab core workflow: COMPLETE ✅**

Next logical part is **GitLab CI/CD**. Before starting that, we should add this command reference to:

```text
docs/03-git-gitlab/
```

and create a **Phase 2 checkpoint**, just like we did for Phase 1.
