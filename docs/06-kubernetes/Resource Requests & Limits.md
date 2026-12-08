## Kubernetes Resource Requests & Limits

Ab hum **NexCart ke existing Helm deployment** mein Resource Requests & Limits implement karenge.

### 1. Basic theory

Kubernetes mein har container ke liye CPU aur Memory define kar sakte hain:

```yaml
resources:
  requests:
    cpu: "100m"
    memory: "128Mi"
  limits:
    cpu: "500m"
    memory: "512Mi"
```

### `requests`

**Minimum guaranteed resource requirement.**

Scheduler requests ko dekhkar decide karta hai ki Pod ko kis Node par schedule karna hai.

Example:

```yaml
requests:
  cpu: 100m
  memory: 128Mi
```

Meaning:

> "Mere container ko approximately 100 millicores CPU aur 128Mi memory chahiye."

### `limits`

**Maximum resource usage.**

```yaml
limits:
  cpu: 500m
  memory: 512Mi
```

Meaning:

> "Container 500m CPU aur 512Mi memory se zyada use nahi kar sakta."

---

### 2. CPU samjho

```text
1 CPU = 1000m

100m = 0.1 CPU
250m = 0.25 CPU
500m = 0.5 CPU
1000m = 1 CPU
```

For example:

```yaml
requests:
  cpu: 100m
limits:
  cpu: 500m
```

Container ko scheduling ke liye **100m** chahiye, aur maximum **500m** consume kar sakta hai.

---

### 3. Memory

Memory generally:

```text
Mi = Mebibyte
Gi = Gibibyte
```

Example:

```yaml
requests:
  memory: 128Mi
limits:
  memory: 512Mi
```

Agar application memory limit cross karti hai, Kubernetes container ko **OOMKilled** kar sakta hai.

---

## 4. NexCart mein hum kya karenge?

NexCart mein 11 workloads hain:

```text
Frontend
API Gateway
User Service
Product Service
Order Service
Payment Service
Notification Service

PostgreSQL
MySQL
MongoDB
Redis
```

Lekin sabko same resources dena correct nahi hai.

Example:

```text
Frontend           → low
API Gateway        → low/medium
Microservices      → medium
Databases          → medium/high
Redis              → low/medium
```

Hum practice project ke liye **small resource values** rakhenge because tumhara kind cluster single-node hai.

---

## 5. Important interview point

**Request vs Limit**

|           | Request                      | Limit                    |
| --------- | ---------------------------- | ------------------------ |
| Purpose   | Minimum resource requirement | Maximum allowed resource |
| Scheduler | Yes                          | No                       |
| CPU       | Guaranteed/requested amount  | Maximum                  |
| Memory    | Requested amount             | Maximum                  |
| Exceeding | Usually scheduling concern   | Memory → OOMKill         |

### Simple interview answer

> "In Kubernetes, resource requests define the minimum CPU and memory required by a container and are used by the scheduler for pod placement. Limits define the maximum CPU and memory a container can consume. If a container exceeds its memory limit, it can be terminated with OOMKilled, while CPU is throttled."

---

### NexCart implementation

Abhi **koi change mat karo**.

Pehle hum existing Helm templates mein check karenge ki resources already configured hain ya nahi—bilkul probes ki tarah.

Run:

```bash
grep -Rni "resources:" templates/
```

Bas iska output bhejo. Uske basis par next exact change karenge.

======================================

