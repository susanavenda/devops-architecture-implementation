# Observability Config

Prometheus scrape configs, Grafana dashboards and provisioning. Reusable across apps.

## Contents

- **prometheus/** - prometheus.yml with scrape configs
- **grafana/** - Dashboards, datasource provisioning
- **kubernetes/** - Prometheus deployment for K8s

## Usage

### Docker Compose
```yaml
volumes:
  - ./config/observability/prometheus/prometheus.yml:/etc/prometheus/prometheus.yml:ro
  - ./config/observability/grafana/provisioning:/etc/grafana/provisioning:ro
```

### Kubernetes
```bash
kubectl apply -f config/observability/kubernetes/
```

Source: devops-libs/observability-config (copied for local dev).
