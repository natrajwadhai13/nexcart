Good. 👍 Your VM is suitable for a **local Kubernetes lab**:

* Ubuntu 24.04 LTS ✅
* 12 CPUs ✅
* 3.8 GiB RAM — workable for a small lab, but we'll keep it lightweight
* containerd 2.2.1 ✅
* Docker 29.2.1 ✅
* Kubernetes tools not installed yet

For NexCart, I recommend **kind (Kubernetes in Docker)** on this VM rather than setting up a full kubeadm cluster. It is much faster and lighter for our local practice, while still letting us practice Deployments, Services, ConfigMaps, Secrets, Ingress, Helm, RBAC, NetworkPolicy, etc.

### Step 5.1 — Install `kubectl`

Run:

```bash
sudo snap install kubectl --classic
```

Verify:

```bash
kubectl version --client
```

### Step 5.2 — Install `kind`

Run:

```bash
curl -Lo ./kind https://kind.sigs.k8s.io/dl/v0.30.0/kind-linux-amd64
chmod +x ./kind
sudo mv ./kind /usr/local/bin/kind
```

Verify:

```bash
kind version
```

### Step 5.3 — Install Helm

Run:

```bash
curl https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-4 | bash
```

Verify:

```bash
helm version
```

### Important

Don't create the Kubernetes cluster yet.

Run these **three verification commands**:

```bash
kubectl version --client
kind version
helm version
```

Send me the output.

Then we'll create the **NexCart local Kubernetes cluster** and start deploying the application.


