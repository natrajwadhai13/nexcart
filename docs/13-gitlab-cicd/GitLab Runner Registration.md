# **NexCart – GitLab Runner Registration**

## **1. Create Project Runner in GitLab**

Navigate to:

**GitLab → NexCart Project → Settings → CI/CD → Runners → Create project runner**

Configure the following settings:

| Parameter          | Value                           |
| ------------------ | ------------------------------- |
| Runner description | `nexcart-runner`                |
| Runner type        | Project Runner                  |
| Tags               | `nexcart-runner`                |
| Run untagged jobs  | Disabled                        |
| Protected          | Disabled (Practice environment) |
| Paused             | Disabled                        |
| Operating system   | Linux                           |
| Executor           | Shell                           |

Click **Create runner** and copy the authentication token (`glrt-...`).

## **2. Register GitLab Runner**

Execute on the CentOS Stream 10 server:

```
sudo gitlab-runner register
```

Enter the following details:

```
GitLab instance URL: https://gitlab.com
Authentication token: glrt-xxxxxxxxxxxxxxxx
Runner name: nexcart-runner
Executor: shell
```

**Note:** Always register the runner using `sudo` for system-level registration.

## **3. Start and Enable GitLab Runner**

```
sudo systemctl enable --now gitlab-runner
```

```
sudo systemctl restart gitlab-runner
```

```
sudo systemctl status gitlab-runner
```

## **4. Verify Runner Registration**

```
sudo gitlab-runner list
```

```
sudo gitlab-runner verify
```

## **5. Runner Configuration File**

```
sudo vi /etc/gitlab-runner/config.toml
```

Example configuration:

```
concurrent = 1
check_interval = 0

[[runners]]
  name = "nexcart-runner"
  url = "https://gitlab.com"
  token = "glrt-xxxxxxxxxxxxxxxx"
  executor = "shell"
```

## **6. Troubleshooting – Runner Offline**

**Issue:** GitLab Runner service is running, but the runner appears offline in GitLab UI.

**Possible root cause:** Runner registered in user mode instead of system mode.

| Registration mode | Configuration file               |
| ----------------- | -------------------------------- |
| User mode         | `~/.gitlab-runner/config.toml`   |
| System mode       | `/etc/gitlab-runner/config.toml` |

Check both registrations:

```
gitlab-runner list
sudo gitlab-runner list
```

If the runner is registered only in user mode and the system configuration contains no runners, migrate the configuration:

```
sudo systemctl stop gitlab-runner
sudo cp /etc/gitlab-runner/config.toml /etc/gitlab-runner/config.toml.bak
sudo cp ~/.gitlab-runner/config.toml /etc/gitlab-runner/config.toml
sudo chown root:root /etc/gitlab-runner/config.toml
sudo chmod 600 /etc/gitlab-runner/config.toml
sudo systemctl start gitlab-runner
sudo gitlab-runner verify
```

Alternatively, register the existing runner using `sudo gitlab-runner register`.

## **7. Verify Runner in GitLab UI**

Navigate to **Settings → CI/CD → Runners**.

**nexcart-runner**

Project Runner · Linux · Shell

Online

Idle

Runner ID

\#61318598

Version

19.6.2

Runner tag

`nexcart-runner`

## **8. Test GitLab Runner**

Create `.gitlab-ci.yml` in the project root directory.

```
stages:
  - test

test-runner:
  stage: test
  tags:
    - nexcart-runner
  script:
    - echo "NexCart GitLab Runner is working"
    - hostname
    - whoami
    - git --version
    - docker --version
```

Commit and push:

```
git add .gitlab-ci.yml
git commit -m "Test NexCart GitLab Runner"
git push origin main
```

Verify the pipeline under **GitLab → Build → Pipelines**.

## **9. Important Commands**

| Purpose         | Command                                |
| --------------- | -------------------------------------- |
| Check version   | `gitlab-runner --version`              |
| Register runner | `sudo gitlab-runner register`          |
| List runners    | `sudo gitlab-runner list`              |
| Verify runner   | `sudo gitlab-runner verify`            |
| Service status  | `sudo systemctl status gitlab-runner`  |
| Restart runner  | `sudo systemctl restart gitlab-runner` |
| Check logs      | `sudo journalctl -u gitlab-runner -f`  |

**Final Status:** GitLab Runner registered successfully and online. Pipeline execution verification is pending.
