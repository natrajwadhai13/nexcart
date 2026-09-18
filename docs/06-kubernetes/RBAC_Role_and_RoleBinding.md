## RBAC — Role and RoleBinding

RBAC का मतलब **Role-Based Access Control** है। Kubernetes में RBAC का उपयोग यह control करने के लिए होता है कि **कौन-सा user या ServiceAccount कौन-से Kubernetes resources पर क्या action कर सकता है।**

### 1. Role क्या है?

`Role` किसी एक namespace के अंदर permissions define करता है।

Example: `nexcart-sa` को केवल Pods देखने की permission देना।

Create file:

```bash
cd /home/devops/nexcart/helm/nexcart
vi templates/role.yaml
```

इसमें डालें:

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: nexcart-read-role
rules:
  - apiGroups: [""]
    resources: ["pods"]
    verbs: ["get", "list", "watch"]
```

इस Role में `nexcart-sa` का नाम नहीं है। यह केवल permissions define करता है।

---

### 2. RoleBinding क्या है?

`RoleBinding` किसी User या ServiceAccount को Role की permissions assign करता है।

Create file:

```bash
vi templates/rolebinding.yaml
```

इसमें डालें:

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: nexcart-read-binding
subjects:
  - kind: ServiceAccount
    name: nexcart-sa
    namespace: nexcart-helm
roleRef:
  kind: Role
  name: nexcart-read-role
  apiGroup: rbac.authorization.k8s.io
```

अब `nexc​art-sa` को `nexcart-read-role` की permissions मिल जाएँगी।

---

### 3. Deploy करें

Chart directory में run करें:

```bash
helm lint .
```

फिर:

```bash
helm upgrade nexcart-helm . -n nexcart-helm
```

---

### 4. Verify करें

Role check करें:

```bash
kubectl get role -n nexcart-helm
```

RoleBinding check करें:

```bash
kubectl get rolebinding -n nexcart-helm
```

ServiceAccount की permission test करें:

```bash
kubectl auth can-i get pods \
  --as=system:serviceaccount:nexcart-helm:nexcart-sa \
  -n nexcart-helm
```

Expected output:

```text
yes
```

दूसरी resource की permission check करें:

```bash
kubectl auth can-i delete pods \
  --as=system:serviceaccount:nexcart-helm:nexc​art-sa \
  -n nexcart-helm
```

Expected output:

```text
no
```

> **Interview point:** `Role` permissions define करता है, जबकि `RoleBinding` उन permissions को किसी User, Group या ServiceAccount से जोड़ता है। `Role` namespace-scoped होता है।

==================================

