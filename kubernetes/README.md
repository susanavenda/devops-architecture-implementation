# Kubernetes Manifests

Deployment configurations for the DevOps Architecture stack.

## Resources

- **deployment.yaml** - API deployment, Service, HPA, PDB, Pod Security (seccomp, no privilege escalation)
- **networkpolicy.yaml** - Workload isolation (optional, requires NetworkPolicy CNI)
- **pod-security.yaml** - Namespace + Pod Security Standards reference
- **ingress.yaml** - Ingress for external traffic (requires ingress controller + cert-manager)
- **configmap.yaml** - Application configuration
- **../ai-ml-infrastructure/** - ML model serving manifests
- **../config/observability/** - Prometheus, Grafana configs (from devops-libs)

## Apply

```bash
kubectl apply -f services/
```

## Namespace

To deploy to a dedicated namespace:

```bash
kubectl create namespace devops-arch
kubectl apply -f services/ -n devops-arch
```
