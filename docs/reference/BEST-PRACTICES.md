# DevOps Architecture Best Practices

Aligned with [DevOps Architecture Blog](https://sprinkle-stinger-24d.notion.site/DevOps-Architecture-Blog-82e724403aea47d481f3f88310c816e4), [GCP K8s CI/CD](https://cloud.google.com/kubernetes-engine/docs/concepts/best-practices-continuous-integration-delivery-kubernetes), [State of DevOps 2024](https://www.puppet.com/blog/state-devops-report-2024), and [HashiCorp Well-Architected](https://developer.hashicorp.com/well-architected-framework).

## Spec-Driven / Governance Flow

The project implements a **governance flow**: RFP → Ingest → Design → License → Build.

1. **Ingest** — Extract ASRs from RFP
2. **Design** — Generate HLD, diagrams, ADRs (Hexagonal, zero-trust)
3. **LLD** — Low-Level Design (per-component, data models, interfaces)
4. **License** — Verify NIS2, ISO27001, GDPR; grant License to Build
5. **Build** — Generate Terraform, API, Docker, K8s, application code

See [Governance Flow](GOVERNANCE-FLOW.md) and [workflows/spec-driven/](../../workflows/spec-driven/README.md).

**Upkeep:** Code changes → update HLD/LLD/ADRs. See [Governance Flow § Upkeep](GOVERNANCE-FLOW.md#upkeep-keep-documentation-in-sync). Full how-to: [upkeep-docs.md](../how-to/upkeep-docs.md).

**Fitness functions:** Automated checks that verify decisions are maintained. Implemented:
- `validate-docs.sh` — docs structure, ADR index
- `validate-openapi.sh` — OpenAPI spec (Redocly)
- `lint-markdown.sh` — markdown style (markdownlint)
- ArchUnit — Java architecture rules (no cycles, controller placement)
- Structurizr DSL validation — C4 model parse check

## CI/CD Pipeline Strategy

### Two-Tier Pipeline
- **Rapid pipeline (<10 min)**: Runs on every PR and push. Fast feedback for developers.
  - Terraform validate
  - Docker build (with cache)
  - App compile (no full test suite)
- **Full pipeline**: Runs on main/develop merge.
  - Infrastructure security (Checkov, Terrascan, TFLint)
  - CodeQL analysis
  - Security audit
  - Deployment gates

### Key Practices
- Security early in the pipeline
- Container image validation (Trivy)
- Linting, testing, building enable rapid iteration

## Kubernetes Best Practices

### Pod Security
- `runAsNonRoot: true`, `runAsUser: 1000`
- `allowPrivilegeEscalation: false`
- `capabilities: drop: ["ALL"]`
- `seccompProfile: RuntimeDefault`

### Workload Isolation
- NetworkPolicy for zero-trust segmentation
- PodDisruptionBudget for availability
- HPA for dynamic scaling

### Observability
- Liveness and readiness probes
- Metrics endpoints (/metrics, /actuator/prometheus)
- Structured logging

## Infrastructure (Well-Architected)

### Four Pillars
1. **Define and automate** - IaC (Terraform), repeatable workflows
2. **Secure systems** - Identity, encryption, secrets management
3. **Design resilient systems** - Redundancy, zero-downtime deployments
4. **Optimize systems** - Right-sizing, cost management, scaling

## Container Best Practices
- Multi-stage builds
- Non-root user
- Minimal base images (Alpine, slim)
- Health checks in Dockerfile
- Layer caching

## Platform Engineering (2024)
- Self-service infrastructure
- Golden paths and templates
- Consistent developer experience
- Security and compliance built-in
