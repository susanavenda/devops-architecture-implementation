# Repository Ecosystem

Master index of repos in the susanavenda workspace. Use this to navigate and understand relationships.

---

## Hub: Architecture Governance Factory

| Repo | Purpose | Location |
|------|---------|----------|
| [devops-architecture-implementation](https://github.com/susanavenda/devops-architecture-implementation) | **Main hub** — RFP→Architecture→Implementation flow, workflows, docs, services | `workflows/spec-driven/`, `services/`, `docs/` |

---

## Services (in hub only)

Services live in the hub at `devops-architecture-implementation/services/` — no standalone repos.

| Path | Content |
|------|---------|
| `services/practice-platform` | Spring Boot, ArchUnit, Docker |
| `services/spring-boot-demo` | Spring Boot REST API, ArchUnit |
| `services/angular-hybrid` | Angular + Webpack hybrid |
| `services/containerized` | Container configs, Terraform |
| `services/observability-platform` | OpenTelemetry demo |
| `services/api-java`, `api-python` | API demos |

**Catalog:** [services/sbom.json](../services/sbom.json) — CycloneDX SBOM for microservice visibility, security, and governance.

---

## Libraries & Toolkits

| Repo | Purpose |
|------|---------|
| [devops-libs](https://github.com/susanavenda/devops-libs) | Reusable Terraform (VPC, EKS, RDS, S3), GitHub workflows, Ansible, Docker/K8s templates |

---

## Personal & Content

| Repo | Purpose |
|------|---------|
| [professional-portfolio](https://github.com/susanavenda/professional-portfolio) | Personal portfolio site |
| blog-implementations | Blog → implementation index (Notion articles → GitHub code). *Local only (no GitHub remote yet).* |

---

## Tools (no standalone repo yet)

| Directory | Purpose |
|-----------|---------|
| `tools/video-to-frames` | Video frame extraction, Notion upload |
| `spec-driven-workflow-example` | Spec-driven workflow reference |

---

## Structure

- **Single source of truth:** `devops-architecture-implementation` — all services live in `services/`

---

## Workspace Layout

```
workspace/
├── devops-architecture-implementation/   # Hub (services in services/)
├── devops-libs/                          # Libs (Terraform, workflows, Ansible)
├── professional-portfolio/               # Personal
├── blog-implementations/                 # Content index
├── video-to-frames/                      # Tool
└── spec-driven-workflow-example/         # Reference
```

---

## GitHub Profile Updates

To align your [GitHub repositories page](https://github.com/susanavenda?tab=repositories) with this layout, update each repo's **description** and **topics** when logged in.

| Repo | Suggested description | Suggested topics |
|------|------------------------|------------------|
| **devops-architecture-implementation** | Main hub: RFP→Architecture→Implementation flow, docs-as-code, services | `architecture`, `devops`, `spec-driven`, `documentation`, `terraform` |
| **devops-libs** | Reusable Terraform, GitHub workflows, Ansible, Docker/K8s templates | `devops`, `terraform`, `ansible`, `docker`, `kubernetes`, `github-actions` |
| **professional-portfolio** | Personal portfolio (React, Vite) | `portfolio`, `react`, `vite` |

**How to update:**
- **Automated:** Run `./scripts/update-github-repos.sh` (uses GITHUB_TOKEN from .env). Updates all 3 repos with descriptions and topics.
- **Manual:** Repo → Settings → General → Repository name / description; or use "Add topic" under the repo name on the main repo page.

**Profile README:** Not in use (susanavenda/susanavenda was removed). See [GitHub Profile Best Practices](docs/how-to/github-profile-best-practices.md) to recreate.
