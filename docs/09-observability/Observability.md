Yes, you are correct. **Observability was pending**, so we should implement it in the NexCart project before moving to Terraform.

## Correct Project Roadmap

| Topic                       | Status                        |
| --------------------------- | ----------------------------- |
| NexCart Application         | ✅ Completed                  |
| Git + GitLab                | ✅ Completed                  |
| Docker                      | ✅ Completed                  |
| GitLab CI/CD                | ✅ Completed                  |
| Security Scanning           | ✅ Completed                  |
| Nexus Repository            | ✅ Completed                  |
| Kubernetes Basic Deployment | ✅ Completed                  |
| Helm                        | ✅ Completed                  |
| Ingress                     | ✅ Completed                  |
| Probes                      | ✅ Completed                  |
| ConfigMap                   | ✅ Completed                  |
| Secret                      | ✅ Completed                  |
| Resource Requests & Limits  | ✅ Completed                  |
| ServiceAccount              | ✅ Completed                  |
| RBAC                        | ✅ Completed                  |
| SecurityContext             | ✅ Completed                  |
| NetworkPolicy               | ✅ Completed                  |
| **Observability**           | ⏳ **Implementation Pending** |

# Next: Implement Observability

We will implement observability in the NexCart Kubernetes cluster in this order:

```text
NexCart Kubernetes Cluster
          │
          ▼
Prometheus
          │
          ▼
Grafana
          │
          ▼
Metrics Dashboard
          │
          ▼
Grafana Alloy
          │
          ▼
Loki
          │
          ▼
Centralized Logs
```

### Observability Implementation Plan

1. Install **Prometheus**
2. Install **Grafana**
3. Verify Kubernetes metrics
4. Create NexCart monitoring dashboards
5. Install **Grafana Alloy**
6. Install **Loki**
7. Collect Kubernetes application logs
8. View logs in Grafana
9. Configure basic alerts
10. Test complete observability setup

After this is completed, we will continue:

```text
Observability ✅
      ↓
Terraform
      ↓
Azure AKS
      ↓
Azure Key Vault + Managed Identity
      ↓
Argo CD + GitOps
      ↓
Jenkins
      ↓
AWS + EKS
```

## Start with Prometheus and Grafana

First, we will check whether Helm repositories and the monitoring namespace are already configured.

Run this command on `k8s-master`:

```bash
helm repo list
```

Then check the namespaces:

```bash
kubectl get namespaces
```

**Send me the output. We will implement Prometheus and Grafana step by step.**

=================================

Great! ✅ Prometheus Community Helm repository successfully add और update हो गया है।

अब हम **Prometheus Stack** install करेंगे। इसमें मुख्य components मिलेंगे:

- Prometheus — Metrics collection
- Grafana — Metrics dashboard
- Alertmanager — Alerts
- Node Exporter — Node metrics
- kube-state-metrics — Kubernetes resource metrics

## Step 2: Monitoring Namespace बनाएं

Run करें:

```bash
kubectl create namespace monitoring
```

अगर namespace पहले से मौजूद है, तो यह message आ सकता है:

```text
Error from server (AlreadyExists)
```

यह कोई problem नहीं है।

Verify करें:

```bash
kubectl get namespace monitoring
```

इसके बाद हम `kube-prometheus-stack` install करेंगे।

# **पहले यह command चलाकर output भेजें।**

✅ **Prometheus and Grafana stack installation successful.**

The warnings about `int32`, `int64`, and `SessionAffinity` are generally non-blocking. Helm installation completed successfully:

```text
STATUS: deployed
```

Some pods are still starting:

- `operator` → Running ✅
- `kube-state-metrics` → Running ✅
- `node-exporter` → Running ✅
- Grafana → ContainerCreating ⏳
- Prometheus → PodInitializing ⏳
- Alertmanager → PodInitializing ⏳

### Step 1: Check pod status again

Wait for 2–3 minutes, then run:

```bash
kubectl get pods -n monitoring -w
```

Press **Ctrl + C** after the pods become ready.

Then run:

```bash
kubectl get pvc -n monitoring
```

And:

```bash
kubectl get svc -n monitoring
```

📌 Send me the output of these commands. We will then access **Grafana** and verify Prometheus metrics.

========================

✅ **All monitoring pods are running successfully!**

Your Prometheus, Grafana, Alertmanager, and exporters are ready.

### Step 2: Access Grafana

Run this command on `k8s-master`:

```bash
kubectl port-forward -n monitoring svc/monitoring-grafana 3000:80 --address 0.0.0.0
```

Keep this terminal open.

### Step 3: Open Grafana in your browser

From your laptop, open:

```text
http://<K8S_MASTER_IP>:3000
```

Find the master IP using:

```bash
hostname -I
```

### Step 4: Get Grafana credentials

Open another terminal and run:

```bash
kubectl get secret monitoring-grafana \
  -n monitoring \
  -o jsonpath="{.data.admin-user}" | base64 -d
echo
```

Get the password:

```bash
kubectl get secret monitoring-grafana \
  -n monitoring \
  -o jsonpath="{.data.admin-password}" | base64 -d
echo
```

Login using:

```text
Username: admin
Password: <password displayed above>
```

📌 **Next:** After opening Grafana, tell me whether the login page is accessible.

=============================

🎉 **Great! Grafana is accessible successfully.**

### Step 3: Verify Prometheus Data Source

In Grafana:

1. Go to **Connections → Data sources**.
2. Open **Prometheus**.
3. Click **Save & test**.
4. Confirm that you see **“Successfully queried the Prometheus API.”**

### Step 4: Import Kubernetes Dashboard

1. Go to **Dashboards**.
2. Click **New → Import**.
3. Enter this dashboard ID:

```text
15757
```

4. Click **Load**.
5. Select the **Prometheus** data source.
6. Click **Import**.

This dashboard will help you monitor:

- Kubernetes cluster CPU and memory
- Node health
- Pod status
- Namespace usage
- Resource consumption

# 📌 After importing the dashboard, send me a screenshot or tell me whether the dashboard is displaying metrics.

🎉 **Excellent! Kubernetes monitoring is working successfully.**

Your Grafana dashboard is displaying live Kubernetes metrics:

- Cluster CPU usage
- Cluster memory usage
- Node count: **1**
- Running pods: **27**
- Namespace resource usage
- CPU and memory utilization
- Network traffic
- Pod QoS information

Some panels show **“No data”**, such as CPU throttling and restart reasons. This is normal when there are no throttling events or restart metrics available during the selected time range.

## Step 4: Verify Prometheus Targets

Run this command on `k8s-master`:

```bash
kubectl port-forward -n monitoring svc/monitoring-kube-prometheus-prometheus 9090:9090 --address 0.0.0.0
```

Keep the terminal open.

Now open this URL in your browser:

```text
http://192.168.16.131:9090/targets
```

Check whether the targets are showing **UP**.

# Send me a screenshot of the **Targets** page.

✅ **Prometheus is working correctly.**

From your screenshots:

### Target status

| Target                | Status  |
| --------------------- | ------- |
| Grafana               | UP ✅   |
| Alertmanager          | UP ✅   |
| Kubernetes API Server | UP ✅   |
| CoreDNS               | UP ✅   |
| Kubelet               | UP ✅   |
| Prometheus Operator   | UP ✅   |
| Prometheus            | UP ✅   |
| Kube State Metrics    | UP ✅   |
| Node Exporter         | UP ✅   |
| Controller Manager    | DOWN ⚠️ |
| etcd                  | DOWN ⚠️ |
| kube-proxy            | DOWN ⚠️ |
| Scheduler             | DOWN ⚠️ |

### Why are some targets DOWN?

You are using a **kind Kubernetes cluster**. In kind, components such as:

- `kube-controller-manager`
- `etcd`
- `kube-scheduler`
- `kube-proxy`

often bind their metrics endpoints to localhost or do not expose metrics externally. Therefore, Prometheus cannot scrape them and shows **connection refused**.

This does **not** mean your Kubernetes cluster is unhealthy. Your main monitoring components are working.

## Step 5: Remove unsupported targets

To avoid unnecessary `DOWN` targets in this local kind environment, run:

```bash
helm upgrade monitoring prometheus-community/kube-prometheus-stack \
  -n monitoring \
  --reuse-values \
  --set kubeControllerManager.enabled=false \
  --set kubeEtcd.enabled=false \
  --set kubeScheduler.enabled=false \
  --set kubeProxy.enabled=false
```

Then verify:

```bash
kubectl get pods -n monitoring
```

Refresh the Prometheus **Targets** page after 1–2 minutes.

# The remaining targets should be mostly **UP**.

Understood. We will **keep the DOWN targets** for troubleshooting practice. We will not remove or disable them.

## Step 6: Create a NexCart application dashboard

Now we will monitor your **NexCart namespace** in Grafana.

### 1. Open Grafana

Go to:

**Dashboards → New → New dashboard**

Click:

**Add visualization**

Select the **Prometheus** data source.

### 2. Create the first panel: NexCart Running Pods

In the Prometheus query box, enter:

```promql
sum(kube_pod_status_phase{
  namespace="nexcart-helm",
  phase="Running"
})
```

Set the visualization to **Stat**.

Panel title:

```text
NexCart Running Pods
```

Click **Save dashboard** and name it:

```text
NexCart Application Monitoring
```

### 3. Create the second panel: NexCart CPU Usage

Add another visualization and use:

```promql
sum(
  rate(container_cpu_usage_seconds_total{
    namespace="nexcart-helm",
    container!="",
    image!=""
  }[5m])
)
```

Panel title:

```text
NexCart CPU Usage
```

### 4. Create the third panel: NexCart Memory Usage

Use:

```promql
sum(
  container_memory_working_set_bytes{
    namespace="nexcart-helm",
    container!="",
    image!=""
  }
)
```

Panel title:

```text
NexCart Memory Usage
```

Format the unit as:

```text
bytes → IEC bytes
```

### 5. Create the fourth panel: Pod Restart Count

Use:

```promql
sum by (pod) (
  kube_pod_container_status_restarts_total{
    namespace="nexcart-helm"
  }
)
```

Set the visualization to **Time series**.

Panel title:

```text
NexCart Pod Restarts
```

After creating these panels, save the dashboard.

# 📌 This will give you a practical application-level monitoring dashboard for your NexCart project.

✅ **NexCart dashboard is displaying metrics successfully.**

I noticed a few small improvements:

1. **CPU Usage panel is duplicated** — keep only one CPU panel.
2. **Memory Usage** is displayed as a gauge; you can keep it or change it to **Stat**.
3. Change the dashboard title from `New dashboard` to:

```text
NexCart Application Monitoring
```

4. Click **Save dashboard**.

---

## Step 5: Install Grafana Alloy for log collection

Now we will collect Kubernetes and NexCart application logs using **Grafana Alloy**.

Run on `k8s-master`:

```bash
helm repo add grafana https://grafana.github.io/helm-charts
```

Then:

```bash
helm repo update
```

Verify the repository:

```bash
helm repo list
```

📌 Send me the output. We will install **Grafana Alloy** in the next step.

================================

✅ Grafana Helm repository is configured correctly.

Before installing **Grafana Alloy**, we need a log storage backend. We will install **Loki** first.

## Step 6: Install Loki

Run this command:

```bash
helm install loki grafana/loki \
  --namespace monitoring \
  --set deploymentMode=SingleBinary \
  --set loki.auth_enabled=false \
  --set loki.commonConfig.replication_factor=1 \
  --set singleBinary.replicas=1 \
  --set backend.replicas=0 \
  --set read.replicas=0 \
  --set write.replicas=0 \
  --set gateway.replicas=0 \
  --set chunksCache.enabled=false \
  --set resultsCache.enabled=false \
  --set loki.storage.type=filesystem
```

Then check the Loki pods:

```bash
kubectl get pods -n monitoring
```

Check the Loki services:

```bash
kubectl get svc -n monitoring | grep loki
```

📌 Send me the output. We will then install **Grafana Alloy** and configure it to collect NexCart logs.

=================================

The error is expected. Recent Loki Helm charts require a `schema_config`.

For our **local practice project**, use Loki’s test schema.

Run:

```bash
helm install loki grafana/loki \
  --namespace monitoring \
  --set deploymentMode=SingleBinary \
  --set loki.auth_enabled=false \
  --set loki.useTestSchema=true \
  --set loki.commonConfig.replication_factor=1 \
  --set singleBinary.replicas=1 \
  --set backend.replicas=0 \
  --set read.replicas=0 \
  --set write.replicas=0 \
  --set gateway.replicas=0 \
  --set chunksCache.enabled=false \
  --set resultsCache.enabled=false \
  --set loki.storage.type=filesystem
```

Then verify:

```bash
kubectl get pods -n monitoring
```

Check Loki services:

```bash
kubectl get svc -n monitoring | grep loki
```

📌 **Note:** `useTestSchema=true` is suitable for local, non-persistent practice. It is not recommended for production.

Send me the output.

==================================

Loki is installed, but the main pod is not fully ready yet:

```text
loki-0   1/2   Running
```

The Loki services have been created successfully. Now we need to identify why one container is not ready.

## Step 7: Check Loki pod details

Run:

```bash
kubectl describe pod loki-0 -n monitoring
```

Then check the container logs:

```bash
kubectl logs loki-0 -n monitoring --all-containers=true --tail=100
```

Also check recent events:

```bash
kubectl get events -n monitoring --sort-by=.lastTimestamp | tail -20
```

📌 Send me the output, especially any **Warning**, **Error**, or **Readiness probe failed** messages.

=================================

🎉 **Loki is now fully ready!**

```text
loki-0   2/2   Running ✅
```

Your monitoring stack is healthy:

- Prometheus ✅
- Grafana ✅
- Alertmanager ✅
- Node Exporter ✅
- Loki ✅
- Loki Canary ✅

## Step 8: Install Grafana Alloy

Grafana Alloy will collect logs from your Kubernetes nodes and containers and send them to Loki.

Run:

```bash
helm install alloy grafana/alloy \
  --namespace monitoring \
  --set alloy.configMap.create=false
```

⚠️ This command installs Alloy without a configuration. We will configure log collection in the next step.

Then check:

```bash
kubectl get pods -n monitoring | grep alloy
```

# Send me the output.

🎉 **Loki is now fully ready!**

```text
loki-0   2/2   Running ✅
```

Your monitoring stack is healthy:

- Prometheus ✅
- Grafana ✅
- Alertmanager ✅
- Node Exporter ✅
- Loki ✅
- Loki Canary ✅

## Step 8: Install Grafana Alloy

Grafana Alloy will collect logs from your Kubernetes nodes and containers and send them to Loki.

Run:

```bash
helm install alloy grafana/alloy \
  --namespace monitoring \
  --set alloy.configMap.create=false
```

⚠️ This command installs Alloy without a configuration. We will configure log collection in the next step.

Then check:

```bash
kubectl get pods -n monitoring | grep alloy
```

# Send me the output.

The issue is clear:

```text
configmap "alloy" not found
```

We installed Alloy with:

```bash
--set alloy.configMap.create=false
```

This told Helm **not to create the ConfigMap**, but the Alloy pod is still expecting a ConfigMap named `alloy`.

## Step 10: Fix Alloy installation

First, uninstall the incomplete Alloy release:

```bash
helm uninstall alloy -n monitoring
```

Now install Alloy with its default configuration enabled:

```bash
helm install alloy grafana/alloy \
  --namespace monitoring
```

Check the pod:

```bash
kubectl get pods -n monitoring | grep alloy
```

📌 Send me the output. After Alloy becomes `Running`, we will configure it to collect NexCart logs and send them to Loki.

============================

The old pod name `alloy-rzwbv` no longer exists because we uninstalled Alloy. The new pod is:

```text
alloy-g6vf4
```

It is still starting. Wait 1–2 minutes, then run:

```bash
kubectl get pods -n monitoring | grep alloy
```

If it is still stuck in `ContainerCreating`, check the **new pod**:

```bash
kubectl describe pod alloy-g6vf4 -n monitoring
```

Also run:

```bash
kubectl get events -n monitoring \
  --sort-by=.lastTimestamp | tail -20
```

Send the **Events** section from the new `describe` output.

==========================

🎉 **Grafana Alloy is now running successfully!**

```text
alloy-g6vf4   2/2   Running ✅
```

## Step 11: Configure Alloy to collect Kubernetes logs

First, identify the Alloy ConfigMap created by Helm:

```bash
kubectl get configmap -n monitoring | grep alloy
```

Then check the Alloy service:

```bash
kubectl get svc -n monitoring | grep alloy
```

# Run these commands and send me the output. Next, we will configure Alloy to collect **NexCart application logs** and forward them to **Loki**.

🎉 **Grafana Alloy is now running successfully!**

```text
alloy-g6vf4   2/2   Running ✅
```

## Step 11: Configure Alloy to collect Kubernetes logs

First, identify the Alloy ConfigMap created by Helm:

```bash
kubectl get configmap -n monitoring | grep alloy
```

Then check the Alloy service:

```bash
kubectl get svc -n monitoring | grep alloy
```

# Run these commands and send me the output. Next, we will configure Alloy to collect **NexCart application logs** and forward them to **Loki**.

✅ Alloy ConfigMap and Service are available.

Now we will replace the default Alloy configuration with a configuration that:

- Reads Kubernetes container logs.
- Filters logs from the `nexcart-helm` namespace.
- Sends logs to Loki.

## Step 12: Check the current Alloy configuration

Run:

```bash
kubectl get configmap alloy -n monitoring \
  -o jsonpath='{.data.config\.alloy}'
```

If the output is lengthy, use this instead:

```bash
kubectl get configmap alloy -n monitoring -o yaml
```

📌 Send me the output. Then I will provide the correct configuration based on your installed Alloy version.

==========================

Your Alloy configuration is the **default discovery configuration**. It discovers Kubernetes resources but does **not collect or send logs to Loki yet**.

We will now configure it for NexCart logs.

## Step 13: Create the Alloy log-collection configuration

First, create a backup:

```bash
kubectl get configmap alloy -n monitoring -o yaml > /tmp/alloy-backup.yaml
```

Open the ConfigMap:

```bash
kubectl edit configmap alloy -n monitoring
```

Find the `config.alloy` section and replace its content with:

```alloy
logging {
  level  = "info"
  format = "logfmt"
}

discovery.kubernetes "pods" {
  role = "pod"
}

discovery.relabel "pod_logs" {
  targets = discovery.kubernetes.pods.targets

  rule {
    source_labels = ["__meta_kubernetes_namespace"]
    regex         = "nexcart-helm"
    action        = "keep"
  }

  rule {
    source_labels = ["__meta_kubernetes_pod_node_name"]
    target_label  = "__host__"
  }

  rule {
    source_labels = ["__meta_kubernetes_namespace"]
    target_label  = "namespace"
  }

  rule {
    source_labels = ["__meta_kubernetes_pod_name"]
    target_label  = "pod"
  }

  rule {
    source_labels = ["__meta_kubernetes_pod_container_name"]
    target_label  = "container"
  }
}

loki.source.kubernetes "pod_logs" {
  targets    = discovery.relabel.pod_logs.output
  forward_to = [loki.write.default.receiver]
}

loki.write "default" {
  endpoint {
    url = "http://loki-gateway.monitoring.svc.cluster.local/loki/api/v1/push"
  }
}
```

Save and exit the editor.

### Step 14: Restart Alloy

```bash
kubectl rollout restart daemonset alloy -n monitoring
```

Check the Alloy pod:

```bash
kubectl get pods -n monitoring | grep alloy
```

⚠️ If the restart command reports that the DaemonSet does not exist, run:

```bash
kubectl get daemonset -n monitoring
```

Send me the output after saving the configuration.

=================================================

✅ **Grafana Alloy restarted successfully.**

```text
alloy-mtrxz   2/2   Running
```

Now we need to verify that Alloy is collecting logs and sending them to Loki.

## Step 15: Check Alloy logs

Run:

```bash
kubectl logs -n monitoring alloy-mtrxz --all-containers=true --tail=100
```

Look for errors related to:

- `loki`
- `kubernetes`
- `permission denied`
- `failed`
- `error`

## Step 16: Check whether Loki is receiving logs

Run:

```bash
kubectl logs -n monitoring deploy/monitoring-grafana --tail=20
```

Then open Grafana:

1. Go to **Connections → Data sources**.
2. Click **Add data source**.
3. Select **Loki**.
4. Set the URL to:

```text
http://loki-gateway.monitoring.svc.cluster.local
```

5. Click **Save & test**.

Expected result:

```text
Data source successfully connected
```

# 📌 First, send me the output of the Alloy logs command. We will verify the configuration before testing Loki in Grafana.

The issue is confirmed:

```text
loki-gateway   ENDPOINTS: <none>
```

Your **Loki Gateway Service exists, but no Gateway pod is running**. This happened because we disabled the gateway using:

```bash
--set gateway.replicas=0
```

However, Alloy and Grafana are configured to use the Gateway URL.

## Step 1: Check Loki services

Run:

```bash
kubectl get svc -n monitoring | grep loki
```

Then check Loki deployments:

```bash
kubectl get deploy -n monitoring | grep loki
```

## Step 2: Fix the Loki Gateway

We will enable one Gateway replica:

```bash
helm upgrade loki grafana/loki \
  --namespace monitoring \
  --reuse-values \
  --set gateway.replicas=1
```

Wait for the Gateway pod:

```bash
kubectl get pods -n monitoring | grep loki
```

Then verify the endpoint:

```bash
kubectl get endpoints loki-gateway -n monitoring
```

Expected output should contain an IP address instead of:

```text
<none>
```

After that, return to Grafana and click **Save & test** again for the Loki data source.

=============================================

**“No logs volume available”** का मतलब है कि Loki connected है, लेकिन अभी **Loki में NexCart के logs नहीं पहुँच रहे हैं**।

### Step 1: Alloy logs check करें

`k8s-master` पर यह command चलाएँ:

```bash
kubectl logs -n monitoring -l app.kubernetes.io/name=alloy --tail=100
```

इसका पूरा output यहाँ भेजें। इससे पता चलेगा कि Alloy logs collect कर रहा है या कोई permission/configuration error आ रहा है।

===========================

Loki Gateway अब सही है ✅

लेकिन Alloy logs में **`loki.source.kubernetes` और `loki.write` components दिखाई नहीं दे रहे हैं**। इसका मतलब है कि हमारी log-collection configuration शायद ConfigMap में save नहीं हुई है।

### Step 1: Alloy configuration check करें

यह command चलाएँ:

```bash
kubectl get configmap alloy -n monitoring \
  -o jsonpath='{.data.config\.alloy}'
```

पूरा output यहाँ भेजें।

==============================

Error clear है: **line 50 पर extra `}` है**। हमने पहले ही एक closing brace add कर दिया था, जबकि configuration में वह पहले से मौजूद था।

### Step 1: Extra `}` हटाएँ

यह command चलाएँ:

```bash
sed -i '50d' /tmp/config.alloy
```

अब configuration की आखिरी lines check करें:

```bash
tail -10 /tmp/config.alloy
```

Output में आखिरी हिस्सा ऐसा होना चाहिए:

```alloy
loki.write "default" {
  endpoint {
    url = "http://loki-gateway.monitoring.svc.cluster.local/loki/api/v1/push"
  }
}
```

### Step 2: ConfigMap दोबारा update करें

```bash
kubectl get configmap alloy -n monitoring -o json > /tmp/alloy-backup.json
```

```bash
python3 - <<'PY'
import json

with open("/tmp/alloy-backup.json") as f:
    cm = json.load(f)

with open("/tmp/config.alloy") as f:
    config = f.read()

cm["data"]["config.alloy"] = config

with open("/tmp/alloy-updated.json", "w") as f:
    json.dump(cm, f)
PY
```

```bash
kubectl replace -f /tmp/alloy-updated.json
```

### Step 3: Alloy restart करें

```bash
kubectl rollout restart daemonset alloy -n monitoring
```

फिर check करें:

```bash
kubectl get pods -n monitoring | grep alloy
```

# `2/2 Running` आने पर Grafana में फिर से Logs query चलाएँ।

Excellent! ✅ **Alloy is now running successfully (`2/2 Running`).**

### Next Step: Check logs in Grafana

1. Open **Grafana → Explore**.
2. Select **Loki** data source.
3. Click **Code** mode.
4. Enter this query:

```logql
{namespace="nexcart-helm"}
```

5. Select the time range **Last 15 minutes**.
6. Click **Run query**.

Now check whether NexCart logs are visible.

**If logs still do not appear**, run this command:

```bash
kubectl logs -n monitoring -l app.kubernetes.io/name=alloy --tail=50
```

# Send me the Grafana result or Alloy logs.

Excellent! 🎉 **NexCart logs are successfully visible in Grafana.**

Your complete log pipeline is working:

```text
NexCart Pods
     ↓
Grafana Alloy
     ↓
Loki
     ↓
Grafana Explore
```

Screenshot confirms:

- **441 log lines displayed**
- Namespace: `nexcart-helm`
- Logs from NexCart services are visible
- Log volume graph is working
- Health-check logs such as `/health` and `/` are visible

✅ **Observability – Logs collection completed.**

### Next Step

We will create a **NexCart Logs Dashboard** in Grafana, with panels for:

1. All application logs
2. Error logs
3. Logs by pod
4. Logs by container

=======================

## Next Step: Create NexCart Logs Dashboard 📊

### Step 1: Create a new dashboard

In Grafana:

1. Go to **Dashboards** from the left menu.
2. Click **New → New dashboard**.
3. Click **+ Add visualization**.
4. Select the **Loki** data source.
5. In **Code** mode, enter:

```logql
{namespace="nexcart-helm"}
```

6. Select the visualization type **Logs**.
7. Click **Apply**.

Now you should see NexCart logs in the dashboard.

**First complete this step and tell me when it is done.**

======================

Great! ✅ Now add these **remaining panels** to your **NexCart Logs Dashboard**.

---

## 1. Error Logs Panel

Click **Add → Visualization** and select **Loki**.

Use **Code** mode:

```logql
{namespace="nexcart-helm"} |~ "(?i)error|exception|failed"
```

- Visualization: **Logs**
- Panel title: `NexCart Error Logs`
- Click **Apply**

---

## 2. Logs by Pod

Add another visualization → Select **Loki**.

```logql
sum by (pod) (
  count_over_time({namespace="nexcart-helm"}[5m])
)
```

- Visualization: **Time series**
- Panel title: `Logs by Pod`
- Click **Apply**

This shows how many logs each pod generates.

---

## 3. Logs by Container

Add another visualization → Select **Loki**.

```logql
sum by (container) (
  count_over_time({namespace="nexcart-helm"}[5m])
)
```

- Visualization: **Time series**
- Panel title: `Logs by Container`
- Click **Apply**

---

## 4. Total Log Volume

Add another visualization → Select **Loki**.

```logql
sum(count_over_time({namespace="nexcart-helm"}[5m]))
```

- Visualization: **Stat**
- Panel title: `Total Logs – Last 5 Minutes`
- Click **Apply**

---

## 5. Logs by Service/Pod

Add another visualization → Select **Loki**.

```logql
sum by (pod) (
  count_over_time({namespace="nexcart-helm"}[1h])
)
```

- Visualization: **Bar chart**
- Panel title: `Pod-wise Log Count – Last 1 Hour`
- Click **Apply**

---

## Final Dashboard Panels

Your **NexCart Logs Dashboard** will contain:

| Panel                | Purpose                          |
| -------------------- | -------------------------------- |
| All Application Logs | View all NexCart logs            |
| NexCart Error Logs   | Find errors and exceptions       |
| Logs by Pod          | Compare pod log activity         |
| Logs by Container    | Compare container log activity   |
| Total Log Volume     | Total logs in the last 5 minutes |
| Pod-wise Log Count   | Compare logs over the last hour  |

> **Note:** For each new panel, set the dashboard time range to **Last 1 hour** and click **Save dashboard**.

===============================

Your **NexCart Logs Dashboard is created successfully** ✅

### Dashboard panels visible

- ✅ All Application Logs
- ✅ NexCart Error Logs
- ✅ Logs by Pod
- ✅ Logs by Container
- ✅ Total Logs – Last 5 Minutes
- ✅ Pod-wise Log Count – Last 1 Hour

### Important observation ⚠️

Your **NexCart Error Logs** panel shows:

```text
Database health check failed: getaddrinfo EAI_AGAIN mysql
```

This indicates that the application temporarily failed to resolve the hostname `mysql`. We should investigate this later.

### Step 1: Save the dashboard

Click **Save** at the top-right and use this title:

```text
NexCart Logs Monitoring
```

After saving, our next observability task will be:

## Next: Configure Basic Alerts 🔔

We will create alerts for:

1. High CPU usage
2. High memory usage
3. Pod restart
4. # Application error logs

## Next: Configure Basic Alerts 🔔

We will create alerts one by one. First, we will configure a **High CPU Usage Alert** for NexCart.

### Step 1: Open Alerting

In Grafana:

1. Click **Alerting** from the left menu.
2. Select **Alert rules**.
3. Click **+ New alert rule**.

### Step 2: Enter alert details

**Rule name:**

```text
NexCart High CPU Usage
```

**Query A — Prometheus:**

Select the **Prometheus** data source and enter:

```promql
100 *
sum(rate(container_cpu_usage_seconds_total{namespace="nexcart-helm",container!="",image!=""}[5m]))
/
sum(kube_pod_container_resource_requests{namespace="nexcart-helm",resource="cpu",unit="core"})
```

This calculates NexCart CPU usage compared with the requested CPU resources.

### Step 3: Set the condition

Configure:

- **Condition:** `IS ABOVE`
- **Threshold:** `80`
- **Evaluate every:** `1m`
- **For:** `5m`

Meaning: The alert will trigger if CPU usage remains above **80% for 5 minutes**.

# **First open “New alert rule” and tell me what screen you see.**

## Observability Status – NexCart 📊

### ✅ Completed

1. Prometheus installation
2. Grafana installation
3. Kubernetes metrics verification
4. Prometheus targets verification
5. NexCart application monitoring dashboard
6. Grafana Alloy installation
7. Loki installation
8. Alloy → Loki log collection
9. NexCart logs visible in Grafana
10. NexCart Logs Dashboard created

### 🔄 In Progress

11. **Basic Alerts**

You have opened **New Alert Rule**, but these alerts are still pending:

| Alert                            | Status                   |
| -------------------------------- | ------------------------ |
| High CPU Usage                   | 🔄 Pending configuration |
| High Memory Usage                | ⏳ Pending               |
| Pod Restart Alert                | ⏳ Pending               |
| Application Error Logs Alert     | ⏳ Pending               |
| Alert notification/contact point | ⏳ Pending               |
| Alert testing                    | ⏳ Pending               |

### 📌 Observability Completion Plan

We will complete alerts in this order:

1. High CPU Usage Alert
2. High Memory Usage Alert
3. Pod Restart Alert
4. Application Error Alert
5. Configure email/notification contact point
6. Test alerts
7. Final observability documentation

**Next action:** Complete the **High CPU Usage Alert** configuration first.

==================

Haan, aapke current plan ke hisaab se **Observability ka main implementation complete hai**. ✅

### ✅ Completed

- Prometheus
- Grafana
- Kubernetes metrics
- NexCart application dashboard
- Grafana Alloy
- Loki
- Application logs collection
- Grafana mein logs verification
- NexCart Logs Dashboard

### ⏳ Optional / Baad mein kar sakte hain

- CPU, Memory aur Pod Restart alerts
- Email/Slack notification setup
- Alert testing
- Distributed tracing using **Tempo/OpenTelemetry**
- Advanced SLI/SLO dashboards

**Conclusion:** Abhi ke liye Observability ko complete maan sakte hain. Aap next **Terraform** par proceed kar sakte hain. 🚀
