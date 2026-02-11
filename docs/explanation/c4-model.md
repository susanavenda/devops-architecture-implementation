# C4 Model for Architecture Diagrams

We use the **C4 model** (Simon Brown) for living, hierarchical architecture documentation. See [c4model.com](https://c4model.com/).

## Four Levels

| Level | Name | Purpose | Audience |
|-------|------|---------|----------|
| 1 | **System Context** | System + external actors | Everyone |
| 2 | **Container** | Deployable units (apps, DBs) | Technical |
| 3 | **Component** | Internals of a container | Developers |
| 4 | **Code** | UML class diagrams | Rarely used |

## One Diagram Per Level

- Don't mix levels in one diagram
- Each diagram zooms into the previous
- Use Mermaid (or PlantUML, Structurizr) for text-based, versionable diagrams

## Supplementary Diagrams

- **Deployment** — Infrastructure, Kubernetes, cloud
- **Dynamic** — Sequence / flow
- **System Landscape** — Multiple systems (optional)

## In This Project

- **HLD** uses C4: §2.1 System Context, §2.2 Container, §2.3 Component (per service)
- Diagrams stored in `workflows/spec-driven/02-design/hld.md`
- Living docs: update when architecture changes
