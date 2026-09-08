Exactly. Now we move to **Step 5.12 — Health Checks + Resource Requests/Limits**.

The goal is to make our Kubernetes Deployments more production-like.

### What we will add

For each application Pod:

* **Liveness Probe** → Is the application still alive?
* **Readiness Probe** → Is the application ready to receive traffic?
* **Startup Probe** → Gives slow-starting applications time to start.
* **Resource requests** → Minimum CPU/memory Kubernetes should reserve.
* **Resource limits** → Maximum CPU/memory the container can consume.

For NexCart, we'll do this for all 7 application services.

---

# 5.12.1 First — User Service

Open:

```text
kubernetes/backend/user-service.yaml
```

Inside the container, after `ports`, add:

```yaml
          readinessProbe:
            httpGet:
              path: /actuator/health
              port: 8081
            initialDelaySeconds: 10
            periodSeconds: 10
            timeoutSeconds: 3
            failureThreshold: 3

          livenessProbe:
            httpGet:
              path: /actuator/health
              port: 8081
            initialDelaySeconds: 30
            periodSeconds: 20
            timeoutSeconds: 3
            failureThreshold: 3

          resources:
            requests:
              cpu: "100m"
              memory: "256Mi"
            limits:
              cpu: "500m"
              memory: "512Mi"
```

So the container section becomes approximately:

```yaml
      containers:
        - name: user-service
          image: nexcart/user-service:1.0
          imagePullPolicy: IfNotPresent

          ports:
            - containerPort: 8081

          readinessProbe:
            httpGet:
              path: /actuator/health
              port: 8081
            initialDelaySeconds: 10
            periodSeconds: 10
            timeoutSeconds: 3
            failureThreshold: 3

          livenessProbe:
            httpGet:
              path: /actuator/health
              port: 8081
            initialDelaySeconds: 30
            periodSeconds: 20
            timeoutSeconds: 3
            failureThreshold: 3

          resources:
            requests:
              cpu: "100m"
              memory: "256Mi"
            limits:
              cpu: "500m"
              memory: "512Mi"

          env:
            ...
```

### Apply

```bash
kubectl apply -f kubernetes/backend/user-service.yaml
```

Check:

```bash
kubectl rollout status deployment/user-service
```

Then:

```bash
kubectl describe pod -l app=user-service
```

Look near the bottom for:

```text
Liveness:     http-get http://:8081/actuator/health
Readiness:    http-get http://:8081/actuator/health
```

And:

```bash
kubectl get pod -l app=user-service
```

You should see:

```text
READY   STATUS
1/1     Running
```

---

# 5.12.2 Order Service

Order Service is also Spring Boot, so use the same probes.

Only the port remains `8083`:

```yaml
          readinessProbe:
            httpGet:
              path: /actuator/health
              port: 8083
            initialDelaySeconds: 10
            periodSeconds: 10
            timeoutSeconds: 3
            failureThreshold: 3

          livenessProbe:
            httpGet:
              path: /actuator/health
              port: 8083
            initialDelaySeconds: 30
            periodSeconds: 20
            timeoutSeconds: 3
            failureThreshold: 3

          resources:
            requests:
              cpu: "100m"
              memory: "256Mi"
            limits:
              cpu: "500m"
              memory: "512Mi"
```

Apply:

```bash
kubectl apply -f kubernetes/backend/order-service.yaml
kubectl rollout status deployment/order-service
```

---

# 5.12.3 Product Service

Product Service has:

```text
/health
```

So use:

```yaml
          readinessProbe:
            httpGet:
              path: /health
              port: 8082
            initialDelaySeconds: 10
            periodSeconds: 10
            timeoutSeconds: 3
            failureThreshold: 3

          livenessProbe:
            httpGet:
              path: /health
              port: 8082
            initialDelaySeconds: 30
            periodSeconds: 20
            timeoutSeconds: 3
            failureThreshold: 3

          resources:
            requests:
              cpu: "100m"
              memory: "128Mi"
            limits:
              cpu: "500m"
              memory: "256Mi"
```

Apply:

```bash
kubectl apply -f kubernetes/backend/product-service.yaml
kubectl rollout status deployment/product-service
```

---

## Why different memory?

We don't need to give every service the same resources.

For example:

```text
Java/Spring Boot
    → generally more memory

Node.js
    → moderate memory

Python FastAPI
    → relatively small memory
```

These are **initial lab values**, not production capacity planning. Later, Prometheus metrics can help us tune them.

---

# 5.12.4 Payment Service

Payment Service uses FastAPI and port `8084`.

Use:

```yaml
          readinessProbe:
            httpGet:
              path: /health
              port: 8084
            initialDelaySeconds: 10
            periodSeconds: 10
            timeoutSeconds: 3
            failureThreshold: 3

          livenessProbe:
            httpGet:
              path: /health
              port: 8084
            initialDelaySeconds: 30
            periodSeconds: 20
            timeoutSeconds: 3
            failureThreshold: 3

          resources:
            requests:
              cpu: "100m"
              memory: "128Mi"
            limits:
              cpu: "500m"
              memory: "256Mi"
```

Apply:

```bash
kubectl apply -f kubernetes/backend/payment-service.yaml
kubectl rollout status deployment/payment-service
```

---

# 5.12.5 Notification Service

Port `8085`, health endpoint `/health`.

```yaml
          readinessProbe:
            httpGet:
              path: /health
              port: 8085
            initialDelaySeconds: 10
            periodSeconds: 10
            timeoutSeconds: 3
            failureThreshold: 3

          livenessProbe:
            httpGet:
              path: /health
              port: 8085
            initialDelaySeconds: 30
            periodSeconds: 20
            timeoutSeconds: 3
            failureThreshold: 3

          resources:
            requests:
              cpu: "100m"
              memory: "128Mi"
            limits:
              cpu: "500m"
              memory: "256Mi"
```

Apply:

```bash
kubectl apply -f kubernetes/backend/notification-service.yaml
kubectl rollout status deployment/notification-service
```

---

# 5.12.6 API Gateway

API Gateway has:

```text
/health
port 8080
```

Use:

```yaml
          readinessProbe:
            httpGet:
              path: /health
              port: 8080
            initialDelaySeconds: 10
            periodSeconds: 10
            timeoutSeconds: 3
            failureThreshold: 3

          livenessProbe:
            httpGet:
              path: /health
              port: 8080
            initialDelaySeconds: 30
            periodSeconds: 20
            timeoutSeconds: 3
            failureThreshold: 3

          resources:
            requests:
              cpu: "100m"
              memory: "128Mi"
            limits:
              cpu: "500m"
              memory: "256Mi"
```

Apply:

```bash
kubectl apply -f kubernetes/backend/api-gateway.yaml
kubectl rollout status deployment/api-gateway
```

---

# 5.12.7 What about Frontend?

Frontend is NGINX and doesn't currently have an application `/health` endpoint.

We can use NGINX's `/` endpoint:

```yaml
          readinessProbe:
            httpGet:
              path: /
              port: 80
            initialDelaySeconds: 5
            periodSeconds: 10
            timeoutSeconds: 3
            failureThreshold: 3

          livenessProbe:
            httpGet:
              path: /
              port: 80
            initialDelaySeconds: 15
            periodSeconds: 20
            timeoutSeconds: 3
            failureThreshold: 3

          resources:
            requests:
              cpu: "50m"
              memory: "64Mi"
            limits:
              cpu: "200m"
              memory: "128Mi"
```

Apply:

```bash
kubectl apply -f kubernetes/frontend/frontend.yaml
kubectl rollout status deployment/frontend
```

---

# 5.12.8 Final verification

After applying all manifests:

```bash
kubectl get pods
```

Expected:

```text
NAME                                    READY   STATUS
api-gateway-xxxxx                       1/1     Running
frontend-xxxxx                          1/1     Running
notification-service-xxxxx              1/1     Running
payment-service-xxxxx                   1/1     Running
product-service-xxxxx                   1/1     Running
order-service-xxxxx                     1/1     Running
user-service-xxxxx                      1/1     Running
```

Check probes:

```bash
kubectl get pods -o wide
```

For detailed verification:

```bash
kubectl describe pod -l app=user-service
```

Check resource configuration:

```bash
kubectl get pod -l app=user-service -o jsonpath='{.items[0].spec.containers[0].resources}'
```

---

### Important interview concept

**Readiness vs Liveness:**

```text
Readiness
   ↓
"Can this Pod receive traffic?"
   ↓
NO → Remove Pod from Service endpoints


Liveness
   ↓
"Is this application still alive?"
   ↓
NO → Kubernetes restarts the container
```

And:

```text
Requests
   ↓
Resource reservation / scheduling

Limits
   ↓
Maximum resource consumption
```

We'll use these concepts later when we configure **HPA + Prometheus**, so the resource values won't be arbitrary forever.

**Do these changes now. If all 7 Pods become `1/1 Running`, tell me `done` and we'll move to Step 5.13 — ServiceAccount + RBAC.**


==============================================

| Command                                              | Purpose                                               |
| ---------------------------------------------------- | ----------------------------------------------------- |
| `kubectl get pods`                                   | Pods ki current condition dekhna                      |
| `kubectl rollout status deployment/product-service`  | **Deployment ka rollout complete hua ya nahi** dekhna |
| `kubectl rollout history deployment/product-service` | Deployment ke previous versions/history dekhna        |
| `kubectl rollout undo deployment/product-service`    | Previous version par rollback karna                   |


