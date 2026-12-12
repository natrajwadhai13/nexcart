# **NexCart – SSL/TLS Configuration using cert-manager and Let's Encrypt**

Ab aapka NexCart application Azure Public DNS ke through HTTP par successfully accessible hai. Next step mein hum **Gateway API + cert-manager + Let's Encrypt** use karke HTTPS configure karenge.

Iske liye paid domain purchase karne ki zarurat nahi hai, provided Let's Encrypt aapke Azure DNS hostname ko successfully validate kar sake.

| Component             | Configuration      |
| --------------------- | ------------------ |
| AKS cluster           | `nexcart-dev-aks`  |
| Resource group        | `rg-nexcart-dev`   |
| Namespace             | `nexcart-dev`      |
| GatewayClass          | `approuting-istio` |
| Gateway               | `nexcart-gateway`  |
| HTTPRoute             | `nexcart-route`    |
| Certificate Manager   | cert-manager       |
| Certificate Authority | Let's Encrypt      |
| TLS Secret            | `nexcart-tls`      |
| Validation method     | ACME HTTP-01       |
| HTTPS port            | 443                |

## **1. Target architecture**

Hum pehle certificate generate karenge, uske baad HTTPS listener enable karenge. Isse existing HTTP application ko unnecessarily disturb nahi karna padega.

## **2. Verify existing Gateway and DNS**

Execute all commands from your CentOS server.

```
kubectl get gatewayclass
kubectl get gateway,httproute -n nexcart-dev
kubectl get svc -A
```

Set environment variables:

```
export NAMESPACE=nexcart-dev
export DOMAIN=nexcart-dev-natraj.centralindia.cloudapp.azure.com
export GATEWAY_IP=$(kubectl get gateway nexcart-gateway -n "$NAMESPACE" -o jsonpath='{.status.addresses[0].value}')
```

Verify DNS and HTTP connectivity:

```
echo "$GATEWAY_IP"
nslookup "$DOMAIN"
curl -I "http://$DOMAIN"
```

DNS IP aur Gateway IP same hona chahiye.

## **3. Install cert-manager using Helm**

Check existing Gateway API CRDs:

```
kubectl get crd | grep gateway.networking.k8s.io
```

Check whether cert-manager is already installed:

```
helm list -A | grep cert-manager
```

Install cert-manager with Gateway API support:

```
helm upgrade --install cert-manager oci://quay.io/jetstack/charts/cert-manager --namespace cert-manager --create-namespace --set crds.enabled=true --set config.gatewayAPI.enabled=true --wait --timeout 10m
```

Current cert-manager documentation uses `config.gatewayAPI.enabled=true` to enable Gateway API integration. Older versions use a different configuration parameter.&#x20;

[image](https://www.google.com/s2/favicons?domain=https://cert-manager.io\&sz=32)

cert-manager Documentation+1



Verify installation:

```
kubectl get pods -n cert-manager
```

Expected pods:

```
cert-manager                  1/1   Running
cert-manager-cainjector       1/1   Running
cert-manager-webhook          1/1   Running
```

Verify cert-manager CRDs:

```
kubectl get crd | grep cert-manager.io
```

## **4. Create SSL configuration directory**

Main SSL configuration ko application Helm chart se separate rakh raha hoon, jisse infrastructure aur certificate management independently manage kar sakein.

```
cd /home/natraj/projects/nexcart
mkdir -p kubernetes/cert-manager
cd kubernetes/cert-manager
```

Proposed directory structure:

&#x20;**nexcart/**

&#x20;terraform/

&#x20;helm/

&#x20;nexcart/

&#x20;kubernetes/

&#x20;**cert-manager/**

01-clusterissuer-staging.yaml

New

02-clusterissuer-prod.yaml

New

03-certificate-staging.yaml

New

04-certificate.yaml

New

## **5. Create Let's Encrypt Staging ClusterIssuer**

Pehle staging environment mein certificate validation test karenge, jisse production rate limits ka unnecessary risk nahi hoga.

Create file:

```
vi 01-clusterissuer-staging.yaml
```

```
apiVersion: cert-manager.io/v1
kind: ClusterIssuer
metadata:
  name: letsencrypt-staging
spec:
  acme:
    email: YOUR_EMAIL_ADDRESS
    server: https://acme-staging-v02.api.letsencrypt.org/directory
    privateKeySecretRef:
      name: letsencrypt-staging-account-key
    solvers:
      - http01:
          gatewayHTTPRoute:
            parentRefs:
              - name: nexcart-gateway
                namespace: nexcart-dev
                kind: Gateway
                sectionName: http
```

Replace `YOUR_EMAIL_ADDRESS` with your actual email address.

Apply configuration:

```
kubectl apply -f 01-clusterissuer-staging.yaml
```

Verify:

```
kubectl get clusterissuer
```

```
kubectl describe clusterissuer letsencrypt-staging
```

Expected:

```
NAME                   READY
letsencrypt-staging    True
```

## **6. Create staging SSL certificate**

```
vi 03-certificate-staging.yaml
```

```
apiVersion: cert-manager.io/v1
kind: Certificate
metadata:
  name: nexcart-staging-certificate
  namespace: nexcart-dev
spec:
  secretName: nexcart-staging-tls
  issuerRef:
    name: letsencrypt-staging
    kind: ClusterIssuer
  dnsNames:
    - nexcart-dev-natraj.centralindia.cloudapp.azure.com
```

Apply certificate:

```
kubectl apply -f 03-certificate-staging.yaml
```

Monitor certificate generation:

```
kubectl get certificate,certificaterequest,order,challenge -n nexcart-dev
```

```
kubectl get certificate -n nexcart-dev -w
```

### **How certificate validation works**

1. cert-manager requests a certificate from Let's Encrypt.
2. cert-manager creates a temporary solver Pod, Service and HTTPRoute.
3. Let's Encrypt validates the public hostname through port 80.
4. After successful validation, the certificate is issued.
5. cert-manager stores the certificate and private key in a Kubernetes TLS Secret.

The Gateway HTTP listener must remain available on port 80 for HTTP-01 validation.&#x20;

[image](https://www.google.com/s2/favicons?domain=https://cert-manager.io\&sz=32)

cert-manager Documentation



Wait for certificate readiness:

```
kubectl wait --for=condition=Ready certificate/nexcart-staging-certificate -n nexcart-dev --timeout=300s
```

Staging certificate browser-trusted nahi hota. Ye sirf validation testing ke liye hai.

## **7. Create Let's Encrypt Production ClusterIssuer**

Staging certificate successful hone ke baad hi production configuration proceed karein.

```
vi 02-clusterissuer-prod.yaml
```

```
apiVersion: cert-manager.io/v1
kind: ClusterIssuer
metadata:
  name: letsencrypt-prod
spec:
  acme:
    email: YOUR_EMAIL_ADDRESS
    server: https://acme-v02.api.letsencrypt.org/directory
    privateKeySecretRef:
      name: letsencrypt-prod-account-key
    solvers:
      - http01:
          gatewayHTTPRoute:
            parentRefs:
              - name: nexcart-gateway
                namespace: nexcart-dev
                kind: Gateway
                sectionName: http
```

Apply:

```
kubectl apply -f 02-clusterissuer-prod.yaml
```

Verify:

```
kubectl get clusterissuer
```

## **8. Generate production SSL certificate**

```
vi 04-certificate.yaml
```

```
apiVersion: cert-manager.io/v1
kind: Certificate
metadata:
  name: nexcart-certificate
  namespace: nexcart-dev
spec:
  secretName: nexcart-tls
  issuerRef:
    name: letsencrypt-prod
    kind: ClusterIssuer
  dnsNames:
    - nexcart-dev-natraj.centralindia.cloudapp.azure.com
```

Apply:

```
kubectl apply -f 04-certificate.yaml
```

Wait for certificate:

```
kubectl wait --for=condition=Ready certificate/nexcart-certificate -n nexcart-dev --timeout=300s
```

Verify:

```
kubectl get certificate -n nexcart-dev
```

Expected output:

```
NAME                   READY   SECRET
nexcart-certificate    True    nexcart-tls
```

Verify TLS Secret:

```
kubectl get secret nexcart-tls -n nexcart-dev
```

Expected:

```
NAME          TYPE                DATA
nexcart-tls   kubernetes.io/tls    2
```

TLS Secret automatically contains `tls.crt` and `tls.key`. Private key ko GitLab mein commit nahi karna hai.

## **9. Enable HTTPS in Helm values**

Navigate to the NexCart Helm chart:

```
cd /home/natraj/projects/nexcart/helm/nexcart
```

Update:

```
vi values-dev.yaml
```

Replace existing Gateway configuration:

```
ingress:
  enabled: false
  className: nginx

gateway:
  enabled: true
  className: approuting-istio
  hostname: nexcart-dev-natraj.centralindia.cloudapp.azure.com

  tls:
    enabled: true
    secretName: nexcart-tls

releaseNote: "azure-aks-gateway-ssl-deployment-v1"
```

Keep default `values.yaml` unchanged:

```
gateway:
  enabled: false
  className: approuting-istio
  hostname: ""

  tls:
    enabled: false
    secretName: nexcart-tls
```

## **10. Verify existing Gateway template**

Aapka existing `templates/gateway.yaml` already HTTPS support karta hai. Isliye is file mein changes required nahi hain.

```
{{- if .Values.gateway.enabled }}
apiVersion: gateway.networking.k8s.io/v1
kind: Gateway
metadata:
  name: nexcart-gateway
  namespace: {{ .Release.Namespace }}
spec:
  gatewayClassName: {{ .Values.gateway.className }}
  listeners:
    - name: http
      protocol: HTTP
      port: 80
      allowedRoutes:
        namespaces:
          from: Same

    {{- if .Values.gateway.tls.enabled }}
    - name: https
      protocol: HTTPS
      port: 443
      hostname: {{ .Values.gateway.hostname | quote }}
      tls:
        mode: Terminate
        certificateRefs:
          - kind: Secret
            name: {{ .Values.gateway.tls.secretName }}
      allowedRoutes:
        namespaces:
          from: Same
    {{- end }}
{{- end }}
```

TLS enable karne ke baad Gateway par dono listeners available honge.

| Listener | Protocol | Port |
| -------- | -------- | ---- |
| http     | HTTP     | 80   |
| https    | HTTPS    | 443  |

## **11. Verify existing HTTPRoute template**

Aapke existing `httproute.yaml` mein already following condition hai:

```
parentRefs:
  - name: nexcart-gateway
    sectionName: {{ ternary "https" "http" .Values.gateway.tls.enabled }}
```

Isliye `tls.enabled: true` karne ke baad application routing automatically HTTPS listener par shift ho jayegi.

Is file mein bhi abhi changes required nahi hain.

## **12. Validate and upgrade Helm deployment**

```
helm lint . -f values-dev.yaml
```

```
helm template nexcart . -n nexcart-dev -f values-dev.yaml
```

```
helm upgrade --install nexcart . -n nexcart-dev -f values-dev.yaml --dry-run=client
```

Deploy:

```
helm upgrade --install nexcart . -n nexcart-dev -f values-dev.yaml --wait --timeout 10m
```

Verify:

```
kubectl get gateway,httproute -n nexcart-dev
```

```
kubectl describe gateway nexcart-gateway -n nexcart-dev
```

```
kubectl describe httproute nexcart-route -n nexcart-dev
```

Verify Gateway and listener conditions such as `Programmed`, `Accepted` and `ResolvedRefs`.

## **13. Verify Azure NSG and HTTPS port**

Aapne previously HTTP port 80 ke liye NSG configuration kiya tha. Ab HTTPS port 443 bhi verify karna hai.

```
az network nsg rule list -g rg-nexcart-dev --nsg-name nsg-nexcart-dev-aks -o table
```

Agar effective NSG rules HTTPS traffic block kar rahe hain, to Terraform security module mein appropriate inbound HTTPS rule add karein.

| Setting          | Value                     |
| ---------------- | ------------------------- |
| Rule name        | Allow-HTTPS               |
| Direction        | Inbound                   |
| Access           | Allow                     |
| Protocol         | TCP                       |
| Destination port | 443                       |
| Priority         | Available unique priority |

Exact Terraform resource configuration existing security module dekhkar decide karna hoga. Duplicate NSG rule create mat karein.

## **14. Test HTTPS connectivity**

From CentOS:

```
curl -I "https://$DOMAIN"
```

Verify certificate details:

```
echo | openssl s_client -connect "$DOMAIN:443" -servername "$DOMAIN" 2>/dev/null | openssl x509 -noout -subject -issuer -dates
```

From Windows PowerShell:

```
Test-NetConnection nexcart-dev-natraj.centralindia.cloudapp.azure.com -Port 443
```

Expected:

```
TcpTestSucceeded : True
```

Access application from Windows browser:

**NexCart HTTPS Application**

Target URL after successful SSL deployment

[https://nexcart-dev-natraj.centralindia.cloudapp.azure.com](https://nexcart-dev-natraj.centralindia.cloudapp.azure.com?utm_source=chatgpt.com)

Open NexCart HTTPS&#x20;

## **15. Configure HTTP to HTTPS redirect**

HTTPS successfully accessible hone ke baad redirect configure karein.

Create new Helm template:

```
vi templates/httproute-redirect.yaml
```

```
{{- if and .Values.gateway.enabled .Values.gateway.tls.enabled }}
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata:
  name: nexcart-http-redirect
  namespace: {{ .Release.Namespace }}
spec:
  parentRefs:
    - name: nexcart-gateway
      sectionName: http
  hostnames:
    - {{ .Values.gateway.hostname | quote }}
  rules:
    - filters:
        - type: RequestRedirect
          requestRedirect:
            scheme: https
            port: 443
            statusCode: 301
{{- end }}
```

Validate and deploy:

```
helm lint . -f values-dev.yaml
```

```
helm upgrade --install nexcart . -n nexcart-dev -f values-dev.yaml --wait --timeout 10m
```

Verify redirect:

```
curl -I "http://$DOMAIN"
```

Expected:

```
HTTP/1.1 301 Moved Permanently
Location: https://nexcart-dev-natraj.centralindia.cloudapp.azure.com/
```

Keep port 80 open for future certificate renewal. The more-specific ACME challenge route should take precedence over the general redirect route; verify this during renewal.

## **16. Verify certificate automatic renewal**

cert-manager automatically manages certificate renewal.

```
kubectl describe certificate nexcart-certificate -n nexcart-dev
```

Check certificate expiry and renewal time:

```
kubectl get certificate nexcart-certificate -n nexcart-dev -o jsonpath='{.status.notAfter}{"\n"}{.status.renewalTime}{"\n"}'
```

Automatic renewal requires the cluster, DNS, Gateway and ACME validation path to remain functional.

## **17. Troubleshooting commands**

| Issue                        | Possible cause                            |
| ---------------------------- | ----------------------------------------- |
| Certificate `Ready=False`    | ACME validation failure                   |
| Challenge pending            | DNS or HTTP connectivity issue            |
| Gateway HTTPS not programmed | TLS Secret or listener issue              |
| HTTPS connection timeout     | NSG or Load Balancer issue                |
| Browser certificate warning  | Staging certificate or incorrect hostname |
| HTTP 404                     | HTTPRoute hostname or backend mismatch    |
| HTTP 503                     | Backend service or pod unavailable        |

Useful commands:

```
kubectl get certificate,certificaterequest,order,challenge -n nexcart-dev
```

```
kubectl describe challenge -n nexcart-dev
```

```
kubectl get httproute -n nexcart-dev
```

```
kubectl logs deployment/cert-manager -n cert-manager --tail=100
```

```
kubectl get events -n nexcart-dev --sort-by=.lastTimestamp
```

## **18. Final implementation checklist**

# **7% completed**

1/15 tasks

Verify Gateway and Azure DNS

Install cert-manager

Enable Gateway API support

Create staging ClusterIssuer

Validate staging certificate

Create production ClusterIssuer

Generate production TLS certificate

Verify nexcart-tls Secret

Enable HTTPS in Helm values

Upgrade NexCart Helm deployment

Verify Azure NSG port 443

Access application using HTTPS

Configure HTTP to HTTPS redirect

Verify automatic renewal configuration

Commit configuration to GitLab

**Important for your practice:** Abhi Terraform destroy ya NexCart uninstall karne ki zarurat nahi hai. Maine aapke existing Gateway aur HTTPRoute templates reuse kiye hain. Azure DNS hostname ki certificate eligibility, installed cert-manager version aur effective NSG rules abhi live verify nahi kiye gaye hain.

Pehle **Step 2 se Step 6** tak execute karein. Staging certificate `Ready=True` aane ke baad production SSL configuration proceed karein.