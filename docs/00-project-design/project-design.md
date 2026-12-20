# NexCart – Project Design

## 1. Project Overview

**Project Name:** NexCart  
**Short Name:** NexCart  
**Tagline:** Production-style cloud-native e-commerce and order management platform demonstrating DevOps, Kubernetes, GitOps, Security and Observability across Azure and AWS.

NexCart is a hands-on, end-to-end DevOps project designed to combine application development, Linux administration, containers, Kubernetes, CI/CD, Infrastructure as Code, configuration management, cloud, security and observability.

The same application will be practiced in multiple environments:

1. Local VMware / Docker environment
2. Azure AKS environment
3. Later AWS EKS environment using Jenkins

The goal is not only to deploy an application, but to demonstrate the complete production-style lifecycle from source code to infrastructure, deployment, monitoring, security and troubleshooting.

---

## 2. Primary Objectives

The project should provide practical experience with:

- Microservices architecture
- Multi-tier application design
- Multiple programming languages
- Multiple databases
- Git and GitLab
- GitLab CI/CD
- Docker
- Kubernetes
- Helm
- ArgoCD / GitOps
- Terraform
- Ansible
- Azure
- AWS
- Linux administration
- Nginx / Apache
- Tomcat / WildFly / JBoss
- SSL/TLS
- Security scanning
- Secrets management
- Monitoring
- Logging
- Distributed tracing
- Enterprise observability tools
- Production troubleshooting

---

## 3. High-Level Architecture

```text
                         Internet
                            |
                            v
                  Azure Application Gateway
                            |
                            v
                         NGINX
                            |
                            v
                    Frontend / API Gateway
                            |
             +--------------+--------------+
             |              |              |
             v              v              v
       User Service   Product Service   Order Service
             |              |              |
             v              v              v
        PostgreSQL        MySQL         PostgreSQL

                         Order Flow
                            |
                            v
                    Payment Service
                            |
                            v
                         MongoDB

                            |
                            v
                  Notification Service
                            |
                            v
                           Redis
```

The exact routing layer may evolve during implementation, but the logical architecture remains multi-tier and service-oriented.

---

## 4. Application Stack

### 4.1 Frontend

Technology:

- React
- Vite
- JavaScript

Responsibilities:

- Product display
- Search
- Cart UI
- Order interaction
- Service-health messaging
- Communication with backend APIs

Local development:

```text
http://localhost:5173/
```

---

### 4.2 API Gateway

Technology:

- Node.js
- Express

Responsibilities:

- Central API entry point
- Request routing
- Basic API aggregation
- Future authentication/authorization integration

---

### 4.3 User Service

Technology:

- Java 21
- Spring Boot
- Spring Data JPA
- PostgreSQL

Port:

```text
8081
```

Responsibilities:

- Create user
- Read user
- Update user
- Delete user
- User persistence

API:

```text
/api/users
```

Health:

```text
/actuator/health
```

---

### 4.4 Product Service

Technology:

- Node.js
- Express
- MySQL

Port:

```text
8082
```

Responsibilities:

- Product catalog
- Product creation
- Product retrieval
- Stock information

API:

```text
/api/products
```

Health:

```text
/health
```

---

### 4.5 Order Service

Technology:

- Java 21
- Spring Boot
- PostgreSQL

Port:

```text
8083
```

Responsibilities:

- Create order
- Retrieve order
- Order status
- User/product relationship

API:

```text
/api/orders
```

---

### 4.6 Payment Service

Technology:

- Python
- FastAPI
- MongoDB

Responsibilities:

- Payment request
- Payment transaction
- Payment status

Example request uses:

```json
{
  "order_id": 1,
  "amount": 130000,
  "currency": "INR"
}
```

---

### 4.7 Notification Service

Technology:

- Python
- FastAPI
- Redis

Responsibilities:

- Queue notification
- Email/SMS notification simulation
- Notification status

Example:

```json
{
  "user_id": 1,
  "message": "Your order has been created successfully",
  "channel": "EMAIL"
}
```

---

## 5. Polyglot Architecture

NexCart intentionally uses multiple programming languages.

| Component            | Technology         |
| -------------------- | ------------------ |
| Frontend             | React / JavaScript |
| API Gateway          | Node.js / Express  |
| User Service         | Java / Spring Boot |
| Product Service      | Node.js / Express  |
| Order Service        | Java / Spring Boot |
| Payment Service      | Python / FastAPI   |
| Notification Service | Python / FastAPI   |

This demonstrates the ability to build and operate heterogeneous production environments.

---

## 6. Database Architecture

NexCart uses multiple databases to demonstrate polyglot persistence.

| Service              | Database   |
| -------------------- | ---------- |
| User Service         | PostgreSQL |
| Product Service      | MySQL      |
| Order Service        | PostgreSQL |
| Payment Service      | MongoDB    |
| Notification Service | Redis      |

### Local database containers

```text
nexcart-postgres
nexcart-mysql
nexcart-mongodb
nexcart-redis
```

### Local ports

| Database   | Host Port |
| ---------- | --------: |
| PostgreSQL |      5432 |
| MySQL      |      3307 |
| MongoDB    |     27017 |
| Redis      |      6379 |

MySQL uses host port `3307` so existing Windows MySQL services are not disturbed.

---

## 7. Local Development Architecture

The majority of development is performed locally to reduce cloud cost.

```text
Windows Host
    |
    +-- VMware
    |     +-- RHEL
    |     +-- Ubuntu
    |     +-- CentOS
    |
    +-- Docker Desktop
          +-- PostgreSQL
          +-- MySQL
          +-- MongoDB
          +-- Redis
```

The application can initially run directly on the development machine while databases run in Docker.

Later the application itself will be containerized.

---

## 8. VMware Linux Lab

Linux practice is part of the NexCart project.

Planned operating systems:

- RHEL
- Ubuntu
- CentOS

Possible role allocation:

### RHEL

Enterprise Linux administration and application/server practice.

### Ubuntu

DevOps tooling, Docker and Kubernetes practice.

### CentOS

Legacy application-server practice, including JBoss/WildFly and troubleshooting.

Roles can be adjusted according to available CPU and RAM.

---

## 9. Linux Skills Covered

The project will provide practice with:

- OS installation
- Package management
- Patching
- Users and groups
- File permissions
- SSH
- Logs
- systemd
- Networking
- Firewall
- LVM
- NFS
- Performance troubleshooting
- Process management
- Disk management
- OS upgrade
- Application troubleshooting
- Server hardening

---

## 10. Web and Application Servers

Enterprise server technologies will be included as dedicated lab/integration components.

### Nginx

- Reverse proxy
- Load balancing
- TLS termination
- Static content

### Apache HTTP Server

- Enterprise web-server practice
- Reverse proxy
- TLS configuration

### Tomcat

- Java application deployment
- WAR deployment
- Logs
- JVM troubleshooting

### WildFly / JBoss

- Enterprise Java application-server practice
- Datasources
- Deployment
- Logs
- JVM configuration
- Troubleshooting

WildFly is the upstream/open-source application server project associated with the JBoss ecosystem; these will be treated as related enterprise application-server technologies rather than unrelated products.

---

## 11. SSL/TLS

SSL/TLS will be practiced for:

- HTTPS
- Certificate generation
- Certificate installation
- Nginx TLS termination
- Application-server TLS
- Certificate troubleshooting
- Expiry and trust-chain checks

---

## 12. Source Control Strategy

Primary source-control platform:

**GitLab**

Expected repository structure:

```text
GitLab
 |
 +-- application code
 +-- Dockerfiles
 +-- Helm charts
 +-- Kubernetes/GitOps configuration
 +-- Terraform
 +-- Ansible
 +-- CI/CD configuration
 +-- Security configuration
 +-- Observability configuration
 +-- Documentation
```

Git workflow will include:

- Clone
- Branch
- Commit
- Push
- Merge Request
- Code review
- Tags
- Release versions

---

## 13. CI/CD Strategy

Initial cloud CI/CD:

```text
Developer
   |
   v
GitLab
   |
   v
GitLab CI/CD
   |
   +--> Build
   +--> Unit Test
   +--> Code Quality
   +--> Secret Scan
   +--> Dependency Scan
   +--> Docker Build
   +--> Container Scan
   |
   v
Azure Container Registry
   |
   v
GitOps Repository
   |
   v
ArgoCD
   |
   v
AKS
```

GitLab CI/CD should build, test and publish artifacts/images.

ArgoCD should be responsible for GitOps-based Kubernetes deployment rather than using direct production `kubectl` deployment from CI.

---

## 14. Docker Strategy

Each service will eventually have its own Docker image.

Example:

```text
nexcart-user-service
nexcart-product-service
nexcart-order-service
nexcart-payment-service
nexcart-notification-service
nexcart-frontend
nexcart-api-gateway
```

Docker topics:

- Dockerfile
- Images
- Containers
- Volumes
- Networks
- Environment variables
- Multi-stage builds
- Image optimization
- Health checks
- Container logs
- Docker Compose
- Registry
- Image scanning

---

## 15. Kubernetes Strategy

Kubernetes will be used as the application orchestration platform.

Planned resources:

- Namespace
- Deployment
- Service
- ConfigMap
- Secret
- Ingress
- ServiceAccount
- RBAC
- HPA
- PersistentVolume
- PersistentVolumeClaim
- Probes
- Resource requests/limits

Application flow:

```text
Ingress
   |
Services
   |
Deployments
   |
Pods
```

---

## 16. Helm Strategy

Helm will package NexCart Kubernetes deployments.

Example:

```text
helm/
└── nexcart/
    ├── Chart.yaml
    ├── values.yaml
    └── templates/
```

Helm will be used for:

- Application configuration
- Environment-specific values
- Image tags
- Resource configuration
- Service configuration
- Ingress
- Secrets/configuration integration

---

## 17. GitOps Strategy – ArgoCD

ArgoCD will provide continuous deployment using GitOps.

```text
GitLab
   |
   v
GitOps configuration
   |
   v
ArgoCD
   |
   v
Kubernetes / AKS
```

ArgoCD responsibilities:

- Monitor desired state
- Detect drift
- Synchronize Kubernetes manifests/Helm
- Roll out application changes
- Provide deployment visibility

---

## 18. Terraform Strategy

Terraform will provision cloud infrastructure.

Azure target resources:

```text
Resource Group
   |
   +-- Virtual Network
   |     +-- AKS Subnet
   |     +-- Application Gateway Subnet
   |
   +-- NSG
   +-- AKS
   +-- Azure Container Registry
   +-- Key Vault
   +-- Managed Identity / Workload Identity
   +-- Monitoring resources
```

Terraform responsibilities:

- Infrastructure provisioning
- Networking
- AKS
- ACR
- Key Vault
- Identity
- Monitoring integration

Terraform should be idempotent and state-managed.

---

## 19. Ansible Strategy

Ansible will be used mainly for configuration management and Linux administration.

Example tasks:

- Install packages
- Create users/groups
- Configure SSH
- Configure Nginx
- Configure Apache
- Install Docker
- Configure monitoring agents
- Apply server hardening
- Deploy configuration
- Restart services
- Verify service status

Terraform and Ansible responsibilities remain separate:

```text
Terraform -> Provision infrastructure

Ansible -> Configure systems
```

---

## 20. Azure Architecture

Azure is the first public-cloud deployment target.

Main services:

- Azure Resource Group
- Azure Virtual Network
- Azure Kubernetes Service (AKS)
- Azure Container Registry (ACR)
- Azure Key Vault
- Managed Identity / Workload Identity
- Application Gateway
- Azure Monitor
- Log Analytics
- Application Insights where applicable

High-level:

```text
Internet
   |
Application Gateway
   |
AKS
   |
NexCart Services
   |
Databases / supporting services
```

---

## 21. Azure Cost Strategy

Azure usage will be intentionally short for practice, approximately 3–4 hours when required.

Cost-control principles:

- Use the smallest practical AKS configuration
- Minimize node count
- Avoid unnecessary managed database services initially
- Run databases in Kubernetes/local environments where appropriate for practice
- Destroy temporary infrastructure after the exercise
- Use local VMware/Docker for most development
- Consider budget alerts

Typical cleanup:

```powershell
terraform destroy
```

The Azure environment should not be left running unnecessarily.

---

## 22. Azure Identity and Key Vault

Secrets should not be hard-coded in application source code.

Azure security architecture:

```text
GitLab
   |
OIDC / Federated Identity
   |
Azure
   |
Managed Identity / Workload Identity
   |
Key Vault
   |
Application secrets
```

Initial practice may use a Service Principal.

Advanced implementation will use:

- GitLab OIDC
- Federated credentials
- Azure Workload Identity
- Managed Identity
- Key Vault
- Secrets Store CSI Driver

---

## 23. Security Strategy

Security will be integrated into the software lifecycle.

Planned tools:

### SonarQube

- Static analysis
- Code quality
- Bugs
- Vulnerabilities

### OWASP Dependency-Check

- Dependency vulnerability scanning

### Gitleaks

- Secret detection

### Trivy

- Container image scanning
- Filesystem scanning
- Kubernetes/IaC scanning where appropriate

### OWASP ZAP

- Dynamic application security testing

### Fortify

Optional enterprise SAST practice.

### Nexus Repository

Artifact repository practice.

Important distinction:

**Nexus Repository is primarily an artifact repository, not a vulnerability scanner.**

---

## 24. Secrets Management

Development:

- Environment variables
- Kubernetes Secrets
- Local secret configuration

Azure:

- Azure Key Vault
- Workload Identity / Managed Identity
- Secrets Store CSI Driver

Secrets must not be committed to Git.

Examples of sensitive values:

- Database passwords
- API keys
- Cloud credentials
- Tokens
- Certificates/private keys

---

## 25. Observability Strategy

Observability will cover the three major pillars:

```text
Metrics
Logs
Traces
```

### Metrics

- Prometheus
- Grafana

### Logs

- Loki
- Grafana

### Traces

- OpenTelemetry
- Tempo

### LGTM

```text
L = Loki
G = Grafana
T = Tempo
M = Mimir
```

Additional enterprise/cloud observability practice:

- Splunk
- Azure Monitor
- Log Analytics
- Application Insights
- BigPanda

---

## 26. Observability Architecture

```text
Applications
   |
   +---- Metrics ----> Prometheus / Mimir
   |
   +---- Logs -------> Loki
   |
   +---- Traces -----> OpenTelemetry ----> Tempo
                              |
                              v
                           Grafana
```

The goal is to correlate:

```text
User request
    |
    +-- Application logs
    +-- Metrics
    +-- Distributed trace
```

---

## 27. Monitoring and Troubleshooting

Production-style troubleshooting will be practiced for:

- Pod CrashLoopBackOff
- ImagePullBackOff
- OOMKilled
- Readiness failure
- Liveness failure
- DNS problems
- Service connectivity
- Database connectivity
- Certificate errors
- High CPU
- High memory
- Disk full
- Network/firewall issues
- Application errors
- Kubernetes scheduling
- Deployment failures
- CI/CD failures
- ArgoCD sync failures
- Terraform errors
- Ansible failures

Standard documentation format:

```text
Problem
   ->
Root Cause
   ->
Solution
   ->
Command
   ->
Verification
```

Actual project errors and their fixes should be documented in:

```text
docs/15-troubleshooting/
```

---

## 28. Project Repository Structure

```text
nexcart/
│
├── application/
│   ├── frontend/
│   ├── api-gateway/
│   ├── user-service/
│   ├── product-service/
│   ├── order-service/
│   ├── payment-service/
│   └── notification-service/
│
├── docker/
├── kubernetes/
├── helm/
├── argocd/
├── terraform/
├── ansible/
├── ci/
├── security/
├── observability/
├── scripts/
│
├── docs/
│   ├── 00-project-design/
│   ├── 01-application/
│   ├── 02-linux/
│   ├── 03-git-gitlab/
│   ├── 04-docker/
│   ├── 05-databases/
│   ├── 06-kubernetes/
│   ├── 07-helm/
│   ├── 08-security/
│   ├── 09-observability/
│   ├── 10-terraform/
│   ├── 11-azure/
│   ├── 12-keyvault-identity/
│   ├── 13-gitlab-cicd/
│   ├── 14-argocd/
│   ├── 15-troubleshooting/
│   ├── 16-jenkins/
│   └── 17-aws/
│
└── README.md
```

---

## 29. Documentation Strategy

The `docs/` directory is the project's source of truth for learning notes.

Application code and documentation should evolve together.

For each major implementation:

```text
Implementation
     +
Documentation
     +
Verification
     +
Troubleshooting
```

The project should not depend on searching old chat messages to recover commands or solutions.

---

## 30. Complete Project Roadmap

### Phase 0 – Project Design

- Architecture
- Technology selection
- Repository structure
- Documentation strategy

### Phase 1 – Application Development

- Environment
- User Service
- Product Service
- Order Service
- Payment Service
- Notification Service
- Frontend
- Database integration
- Application testing

### Phase 2 – Linux

- VMware
- RHEL
- Ubuntu
- CentOS
- Administration
- Troubleshooting

### Phase 3 – Git + GitLab

- Git workflow
- Branching
- Merge Requests
- Tags
- GitLab repository

### Phase 4 – Docker

- Dockerfiles
- Images
- Containers
- Compose
- Registry

### Phase 5 – Databases

- PostgreSQL
- MySQL
- MongoDB
- Redis
- Persistence
- Backup/restore
- Troubleshooting

### Phase 6 – Kubernetes

- Pods
- Deployments
- Services
- ConfigMaps
- Secrets
- Ingress
- Probes
- RBAC
- HPA
- Storage

### Phase 7 – Helm

- Chart
- Values
- Templates
- Environment configuration
- Releases

### Phase 8 – Security

- SonarQube
- Dependency-Check
- Gitleaks
- Trivy
- OWASP ZAP
- Fortify
- Nexus
- Security gates

### Phase 9 – Observability

- Prometheus
- Grafana
- Loki
- Tempo
- OpenTelemetry
- LGTM
- Splunk
- Azure Monitor
- BigPanda

### Phase 10 – Terraform

- Terraform structure
- Variables
- Outputs
- State
- Modules
- Azure infrastructure

### Phase 11 – Azure AKS

- Azure networking
- AKS
- ACR
- Application Gateway
- Deployment
- Scaling
- Cost management

### Phase 12 – Key Vault + Identity

- Service Principal
- Managed Identity
- Workload Identity
- GitLab OIDC
- Key Vault
- CSI Driver

### Phase 13 – GitLab CI/CD

- Pipeline
- Build
- Test
- Security
- Docker build
- ACR push
- GitOps update

### Phase 14 – ArgoCD

- GitOps repository
- Applications
- Sync
- Drift detection
- Rollback

### Phase 15 – Production Troubleshooting

- Linux
- Docker
- Kubernetes
- Azure
- Application
- Database
- Network
- CI/CD
- GitOps

### Phase 16 – Jenkins

- Jenkins installation
- Pipelines
- Agents
- Credentials
- Docker
- Terraform
- AWS deployment flow

### Phase 17 – AWS

- AWS networking
- ECR
- EKS
- IAM
- Secrets Manager
- CloudWatch
- Terraform
- Jenkins
- ArgoCD

---

## 31. Azure vs AWS Mapping

The same NexCart application will later be deployed to AWS.

| Capability         | Azure                                | AWS             |
| ------------------ | ------------------------------------ | --------------- |
| Kubernetes         | AKS                                  | EKS             |
| Container Registry | ACR                                  | ECR             |
| Secrets            | Key Vault                            | Secrets Manager |
| Identity           | Managed Identity / Workload Identity | IAM             |
| Monitoring         | Azure Monitor                        | CloudWatch      |
| Logs               | Log Analytics                        | CloudWatch Logs |
| Network            | VNet                                 | VPC             |
| Load Balancing     | Application Gateway                  | ALB             |
| IaC                | Terraform                            | Terraform       |
| GitOps             | ArgoCD                               | ArgoCD          |
| CI/CD              | GitLab CI/CD                         | Jenkins         |
| SCM                | GitLab                               | GitLab          |

The application code should remain largely the same; infrastructure and cloud integrations change.

---

## 32. Jenkins + AWS Future Flow

Later implementation:

```text
Developer
   |
   v
GitLab
   |
   v
Jenkins
   |
   +--> Build
   +--> Test
   +--> Security
   +--> Docker Build
   |
   v
AWS ECR
   |
   v
GitOps Repository
   |
   v
ArgoCD
   |
   v
AWS EKS
```

This demonstrates both GitLab CI/CD and Jenkins in the same overall project.

---

## 33. Development Principles

### Principle 1 – Build incrementally

Each phase must be verified before moving to the next.

### Principle 2 – Reuse the same application

Do not create separate demo projects for every tool.

### Principle 3 – Document real errors

Real failures are part of the learning material.

### Principle 4 – Separate responsibilities

```text
Terraform -> Infrastructure
Ansible   -> Configuration
Docker    -> Packaging
Kubernetes -> Orchestration
Helm      -> Packaging/configuration
ArgoCD    -> GitOps deployment
GitLab CI -> CI/build/security
Jenkins   -> Later CI/CD practice
```

### Principle 5 – Prefer local practice

Use VMware/Docker for most exercises and cloud only when required.

### Principle 6 – Avoid hard-coded secrets

Use appropriate secret-management mechanisms.

---

## 34. Current Implementation Checkpoint

Completed:

- Project design
- Local development environment
- User Service
- Product Service
- Order Service
- Payment Service
- Notification Service
- Frontend
- Docker Compose database infrastructure
- PostgreSQL integration for User Service

Verified local databases:

```text
PostgreSQL -> UP
MySQL      -> UP
MongoDB    -> UP
Redis      -> UP
```

Verified PostgreSQL user data:

```text
id | email              | name
---+--------------------+------
1  | natraj@example.com | Natraj
```

## Next Implementation

```text
Product Service
      |
      v
MySQL Integration
      |
      v
Order Service -> PostgreSQL
      |
      v
Payment Service -> MongoDB
      |
      v
Notification Service -> Redis
```

---

## 35. Final Project Goal

At completion, NexCart should demonstrate an end-to-end production-style DevOps workflow:

```text
Developer
   |
   v
GitLab
   |
   v
CI/CD
   |
   +--> Code Quality
   +--> Security Scanning
   +--> Tests
   +--> Docker Build
   |
   v
Container Registry
   |
   v
GitOps Repository
   |
   v
ArgoCD
   |
   v
Kubernetes
   |
   +--> NexCart Services
   +--> Databases
   +--> Ingress
   +--> Security
   +--> Observability
   |
   v
Cloud
(Azure AKS / AWS EKS)
```

The final project should be explainable both as a working application and as a complete DevOps engineering case study.

=============================================

Result

Perfect. ✅ **Order Service → PostgreSQL integration officially COMPLETE.**

Direct PostgreSQL verification confirms:

```text
orders
--------------------------------
id | user_id | product_id | quantity | status
1  |    1    |     3      |    2     | CREATED
2  |    1    |     3      |    2     | CREATED
```

So the complete flow is working:

```text
POST /api/orders
       ↓
Order Service
Java 21 + Spring Boot
       ↓
Spring Data JPA
       ↓
PostgreSQL
       ↓
orders table
       ↓
GET /api/orders
```

### Application + Database status

| Service              | Technology         | Database   | Status |
| -------------------- | ------------------ | ---------- | ------ |
| User Service         | Java + Spring Boot | PostgreSQL | ✅     |
| Product Service      | Node.js + Express  | MySQL      | ✅     |
| Order Service        | Java + Spring Boot | PostgreSQL | ✅     |
| Payment Service      | Python + FastAPI   | MongoDB    | ✅     |
| Notification Service | Python + FastAPI   | Redis      | ✅     |
| Frontend             | React/Vite         | —          | ✅     |

🎯 **अब सभी 5 backend services का database integration पूरा हो गया है।**

अगला planned काम **Phase 1.8 — Application Testing / End-to-End Testing** होना चाहिए, जिसमें हम पूरे NexCart flow को test करेंगे:

```text
Frontend
   ↓
Product
   ↓
Order
   ↓
Payment
   ↓
Notification
   ↓
Databases
```

=====

=========
