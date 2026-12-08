# SecurityContext in Kubernetes

**SecurityContext** Kubernetes में Pod और Container की security settings define करने के लिए उपयोग होता है।

इससे हम control कर सकते हैं:

* Container किस **user** से run होगा
* Container `root` user से run होगा या नहीं
* Linux capabilities enable/disable करना
* Privilege escalation रोकना
* Read-only filesystem enable करना
* File और process permissions manage करना

---

## 1. Pod-level SecurityContext

Pod-level settings सभी containers पर लागू होती हैं।

Example:

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: security-demo
spec:
  securityContext:
    runAsUser: 1000
    runAsGroup: 3000
    fsGroup: 2000
  containers:
    - name: app
      image: nginx:stable
```

### Important fields

| Field          | Purpose                                                       |
| -------------- | ------------------------------------------------------------- |
| `runAsUser`    | Container को किस Linux user ID से run करना है                 |
| `runAsGroup`   | Primary group ID define करता है                               |
| `fsGroup`      | Mounted volumes की group ownership set करता है                |
| `runAsNonRoot` | Container को non-root user से run करने के लिए enforce करता है |

---

## 2. Container-level SecurityContext

Container-level settings केवल उसी container पर लागू होती हैं।

Example:

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: secure-container
spec:
  containers:
    - name: app
      image: nginx:stable
      securityContext:
        runAsNonRoot: true
        allowPrivilegeEscalation: false
        readOnlyRootFilesystem: true
        capabilities:
          drop:
            - ALL
```

### Important fields

| Field                      | Purpose                                     |
| -------------------------- | ------------------------------------------- |
| `runAsNonRoot`             | Root user से container चलने से रोकता है     |
| `allowPrivilegeEscalation` | Process को अधिक privileges लेने से रोकता है |
| `readOnlyRootFilesystem`   | Root filesystem को read-only बनाता है       |
| `capabilities.drop: ALL`   | Linux की सभी capabilities remove करता है    |
| `privileged: false`        | Privileged container को disable करता है     |

> ध्यान दें: `readOnlyRootFilesystem: true` के कारण कुछ applications को `/tmp` या अन्य writable directories की आवश्यकता हो सकती है।

---

# NexCart Project में Implement करें

हम अपने application workloads में container security settings add करेंगे।

### Step 1: Helm values में security settings add करें

```bash
cd /home/devops/nexcart/helm/nexcart
vi values.yaml
```

इसमें add करें:

```yaml
securityContext:
  runAsNonRoot: true
  allowPrivilegeEscalation: false
  readOnlyRootFilesystem: false
  capabilities:
    drop:
      - ALL
```

`readOnlyRootFilesystem` को अभी `false` रखें, क्योंकि applications को runtime पर writable directories की आवश्यकता हो सकती है।

---

### Step 2: किसी application Deployment में add करें

उदाहरण के लिए `api-gateway`:

```bash
vi templates/api-gateway.yaml
```

Container के अंदर existing `securityContext` न होने पर यह add करें:

```yaml
securityContext:
  runAsNonRoot: true
  allowPrivilegeEscalation: false
  readOnlyRootFilesystem: false
  capabilities:
    drop:
      - ALL
```

इसे `containers:` के अंदर container definition में add करना है।

> सभी services में blindly add करने से पहले image के default user को verify करना जरूरी है। यदि image root user से run होती है, तो `runAsNonRoot: true` के कारण Pod start नहीं होगा।

---

## Step 3: Validate करें

```bash
helm lint .
```

```bash
helm template nexcart-helm . | grep -n -A8 "securityContext:"
```

फिर deployment करें:

```bash
helm upgrade nexcart-helm . -n nexcart-helm
```

Verify करें:

```bash
kubectl get pods -n nexcart-helm
```

Pod का SecurityContext देखें:

```bash
kubectl get pod -n nexcart-helm \
  -l app=api-gateway \
  -o jsonpath='{.items[0].spec.containers[0].securityContext}{"\n"}'
```

---

## Interview Explanation

> “In our NexCart Kubernetes project, we use SecurityContext to improve container security. We disable privilege escalation, drop unnecessary Linux capabilities, and configure containers to run as non-root wherever the application image supports it. We also avoid privileged containers and can enable a read-only root filesystem for compatible workloads.”

**Next topic: `NetworkPolicy` — Pod-to-Pod network traffic control.**
