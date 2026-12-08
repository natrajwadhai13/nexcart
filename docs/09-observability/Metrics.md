# Observability — Metrics

**Metrics** का मतलब है application और infrastructure से मिलने वाले numerical data को collect करके system की health और performance monitor करना।

Kubernetes में metrics की मदद से हम monitor कर सकते हैं:

- CPU और Memory usage
- Pod और Node health
- Application response time
- Request count
- Error rate
- Container restarts
- Resource utilization

---

## 1. Prometheus क्या है?

**Prometheus** एक open-source monitoring और time-series database tool है।

यह metrics को time-series format में store करता है और उन्हें query करने के लिए **PromQL** का उपयोग करता है।

### Prometheus का workflow

```text
Kubernetes Pods
      │
      ▼
Metrics Endpoint
      │
      ▼
Prometheus
      │
      ▼
PromQL Queries
      │
      ▼
Grafana Dashboard
```

Prometheus सामान्यतः application के `/metrics` endpoint से metrics collect करता है।

---

## 2. Kubernetes Monitoring के मुख्य Components

| Component          | Purpose                                          |
| ------------------ | ------------------------------------------------ |
| Prometheus Server  | Metrics collect और store करता है                 |
| kube-state-metrics | Kubernetes objects की स्थिति expose करता है      |
| Node Exporter      | Node के CPU, memory और disk metrics देता है      |
| cAdvisor           | Container resource metrics provide करता है       |
| Grafana            | Metrics के dashboards और visualizations बनाता है |
| Alertmanager       | Alert notifications भेजता है                     |

---

## 3. NexCart में Monitoring के लिए Important Metrics

हमारे NexCart project में निम्न metrics monitor किए जा सकते हैं:

### Infrastructure Metrics

- Node CPU usage
- Node memory usage
- Disk utilization
- Network traffic
- Node availability

### Kubernetes Metrics

- Running और failed Pods
- Pod restart count
- Deployment replicas
- Pending Pods
- Container CPU और memory usage

### Application Metrics

- HTTP request count
- HTTP error rate
- API response time
- Database connection status
- Order और payment failures

---

## 4. Useful PromQL Queries

### Pod CPU Usage

```promql
sum by (pod) (
  rate(container_cpu_usage_seconds_total[5m])
)
```

### Pod Memory Usage

```promql
sum by (pod) (
  container_memory_working_set_bytes
)
```

### Pod Restart Count

```promql
sum by (namespace, pod) (
  kube_pod_container_status_restarts_total
)
```

### Running Pods

```promql
count(kube_pod_status_phase{phase="Running"})
```

### Node Memory Usage Percentage

```promql
100 * (
  1 -
  node_memory_MemAvailable_bytes
  /
  node_memory_MemTotal_bytes
)
```

> इन queries के लिए संबंधित exporters और metric collectors का configured होना आवश्यक है।

---

## 5. Metrics और Logs में Difference

| Metrics                          | Logs                                   |
| -------------------------------- | -------------------------------------- |
| Numerical data                   | Text-based event details               |
| Trends और performance दिखाते हैं | किसी specific घटना की जानकारी देते हैं |
| Prometheus उपयोग होता है         | Loki या Elasticsearch उपयोग हो सकता है |
| Example: CPU 80%                 | Example: `Connection refused`          |

**Traces** request की पूरी journey दिखाते हैं—जैसे Frontend से API Gateway, फिर Backend और Database तक।

इस प्रकार Observability के तीन pillars हैं:

```text
Metrics + Logs + Traces
```

---

## Interview Explanation

> “In our NexCart Kubernetes project, we use Prometheus-based monitoring to collect infrastructure, Kubernetes, and application metrics. We monitor CPU, memory, pod restarts, replica availability, request rates, and error rates. PromQL is used to query the metrics, and Grafana can be used to create dashboards and visualize system health.”

### Important Note

Prometheus और Grafana को NexCart cluster में अभी install/configure नहीं किया गया है, इसलिए इसे project में **planned observability implementation** के रूप में explain करना चाहिए, जब तक actual setup complete न हो।

**Next topic: `Grafana` — Metrics dashboards और visualization.**

========================================


