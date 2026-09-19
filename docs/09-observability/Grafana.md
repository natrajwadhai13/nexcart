# Grafana — Metrics Dashboards and Visualization

## 1. What is Grafana?

**Grafana** is an open-source visualization tool.

It collects data from monitoring tools like **Prometheus** and displays that data in the form of:

* Graphs
* Charts
* Tables
* Gauges
* Alerts
* Dashboards

Grafana helps DevOps engineers easily understand the health of applications and infrastructure.

---

## 2. Prometheus and Grafana Workflow

```text
Kubernetes Cluster
       │
       ▼
Prometheus collects metrics
       │
       ▼
Grafana reads metrics
       │
       ▼
Grafana Dashboard
       │
       ▼
DevOps Team monitors system
```

**Prometheus stores the metrics.**
**Grafana displays the metrics.**

---

## 3. What can we monitor in Grafana?

### Kubernetes Dashboard

We can create dashboards for:

* Node CPU usage
* Node memory usage
* Pod CPU usage
* Pod memory usage
* Pod restart count
* Running and failed Pods
* Deployment replica status
* Namespace resource usage

### NexCart Application Dashboard

For our NexCart project, we can monitor:

* API request count
* API response time
* HTTP 4xx and 5xx errors
* Order-service health
* Payment-service failures
* Database connection status
* Application availability

---

## 4. Grafana Important Terms

| Term        | Meaning                                          |
| ----------- | ------------------------------------------------ |
| Data Source | Where Grafana gets data from, such as Prometheus |
| Dashboard   | A complete monitoring screen                     |
| Panel       | One graph, table, or chart inside a dashboard    |
| Query       | Request used to fetch metrics                    |
| PromQL      | Query language used to read Prometheus metrics   |
| Alert       | Notification when a condition is met             |
| Variable    | Dynamic filter, such as namespace or pod         |

---

## 5. Example Dashboard Panels

A NexCart dashboard can contain:

```text
NexCart Monitoring Dashboard
│
├── Total Running Pods
├── Node CPU Usage
├── Node Memory Usage
├── Pod Restart Count
├── API Request Rate
├── API Error Rate
└── Service Availability
```

Example PromQL query for a panel:

```promql
sum by (pod) (
  rate(container_cpu_usage_seconds_total[5m])
)
```

This query can be used to display CPU usage per Pod.

---

## 6. Alerts in Grafana

Grafana can generate alerts when a metric crosses a defined threshold.

Example:

```text
If CPU usage > 80% for 5 minutes
             │
             ▼
       Grafana Alert
             │
             ▼
      Notification
```

Notifications can be sent through configured contact points such as email or messaging systems.

---

## 7. Interview Explanation

> “Grafana is used to visualize the metrics collected by Prometheus. In our NexCart project, we can create dashboards for Kubernetes nodes, Pods, CPU, memory, restarts, and application performance. We use PromQL queries in Grafana panels and configure alerts for important conditions such as high CPU usage or service failures.”

### Important Project Note

If Grafana is not yet installed and configured in the NexCart cluster, explain it as a **planned observability implementation**, not as an already completed task.

**Next topic: `Logs` — Loki and Kubernetes log monitoring.**
