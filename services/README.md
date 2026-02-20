# Services — Microservice Catalog

Individual applications that follow a **microservice approach**. Each service is self-contained with its own dependencies, build, and deployment.

## SBOM (Software Bill of Materials)

The [sbom.json](sbom.json) is a CycloneDX manifest listing all services. Use it for:

- **Visibility** — See what runs in the ecosystem
- **Security** — Feed into Dependency-Track, Grype, or Snyk
- **Governance** — Audit and compliance (e.g. license, known vulnerabilities)
- **Service mesh** — Discovery and dependency mapping

## Services

| Service | Language | Description |
|---------|----------|-------------|
| [practice-platform](practice-platform/) | Java 21 | DevOps learning — Spring Boot, ArchUnit, Docker, K8s |
| [spring-boot-demo](spring-boot-demo/) | Java 21 | REST API demo |
| [angular-hybrid](angular-hybrid/) | TypeScript | AngularJS → Angular migration |
| [api-java](api-java/) | Java | Health / REST API |
| [api-python](api-python/) | Python | FastAPI health + Prometheus metrics |
| [containerized](containerized/) | Multi | Container configs, Terraform patterns |
| [observability-platform](observability-platform/) | Java | OpenTelemetry (tracing, metrics, APM) |

## Microservice Principles

Each service:

- Has its own build (Maven, npm, pip)
- Ships via Docker
- Exposes health/readiness
- Can be deployed independently
- Shares common patterns from [devops-libs](https://github.com/susanavenda/devops-libs)

## Updating the SBOM

When adding or changing a service, update `sbom.json` so the catalog stays current.
