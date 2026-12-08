# Kubeconfig — Managing Kubernetes Cluster Access

## 1. What is Kubeconfig?

**Kubeconfig** is a configuration file used by `kubectl` to connect to a Kubernetes cluster.

It contains information about:

* Kubernetes cluster address
* User authentication details
* Certificates
* Available contexts
* Current active context

The default kubeconfig file is:

```bash
~/.kube/config
```

---

## 2. Kubeconfig Structure

A kubeconfig file mainly contains three sections:

| Section    | Meaning                                      |
| ---------- | -------------------------------------------- |
| `clusters` | Kubernetes cluster details                   |
| `users`    | Authentication information                   |
| `contexts` | Connects a user with a cluster and namespace |

Example:

```text
Kubeconfig
   │
   ├── Cluster
   ├── User
   └── Context
```

A **context** tells `kubectl` which cluster and user to use.

---

## 3. Important Commands

### Check current context

```bash
kubectl config current-context
```

Example output:

```text
kind-nexcart
```

This means `kubectl` is currently connected to the NexCart kind cluster.

---

### List all contexts

```bash
kubectl config get-contexts
```

Example:

```text
CURRENT   NAME           CLUSTER        AUTHINFO
*         kind-nexcart   kind-nexcart    kind-nexcart
          dev-cluster    dev-cluster     dev-user
```

---

### Switch context

```bash
kubectl config use-context kind-nexcart
```

To switch to another cluster:

```bash
kubectl config use-context dev-cluster
```

---

### View kubeconfig details

```bash
kubectl config view
```

To display the configuration in raw form:

```bash
kubectl config view --raw
```

> Be careful with `--raw` because it may display sensitive certificate or token information.

---

### Check the current cluster

```bash
kubectl cluster-info
```

---

### View current context details

```bash
kubectl config view --minify
```

---

## 4. Set a Default Namespace

You can configure a default namespace for a context:

```bash
kubectl config set-context --current \
  --namespace=nexcart-helm
```

Now you can run:

```bash
kubectl get pods
```

Instead of:

```bash
kubectl get pods -n nexcart-helm
```

---

## 5. Using a Different Kubeconfig File

You can specify another kubeconfig file:

```bash
kubectl --kubeconfig=/path/to/config get nodes
```

Or set the environment variable:

```bash
export KUBECONFIG=/path/to/config
```

For multiple kubeconfig files:

```bash
export KUBECONFIG=~/.kube/config:~/.kube/dev-config
```

---

## 6. NexCart Project Example

In our NexCart project, we are using a kind cluster.

Check the connection:

```bash
kubectl config current-context
```

Expected output:

```text
kind-nexcart
```

Check the cluster:

```bash
kubectl get nodes
```

Example:

```text
NAME                  STATUS   ROLES           AGE   VERSION
nexcart-control-plane  Ready    control-plane   ...   ...
```

This confirms that `kubectl` is connected to the NexCart Kubernetes cluster.

---

## 7. Interview Explanation

> “Kubeconfig is used by kubectl to connect to and manage Kubernetes clusters. It contains cluster details, user authentication information, and contexts. In our NexCart project, I use `kubectl config current-context` to check the active cluster and `kubectl config use-context` to switch between clusters. I also configure the default namespace to simplify Kubernetes commands.”

### Important Security Points

* Do not share kubeconfig files publicly.
* Do not commit kubeconfig files to Git.
* Store kubeconfig files securely.
* Give users only the required Kubernetes permissions.

**Next topic: `Nodes` — Kubernetes worker-node management.**
