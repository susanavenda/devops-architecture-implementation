# Market Best Practices for Architecture Governance & Documentation Upkeep

Synthesis of practices from AWS, GitHub, Microsoft, C4 model, Martin Fowler / Thoughtworks, and enterprise governance frameworks.

---

## 1. Docs-as-Code & Living Documentation

### Treat Documentation as Code
- Store docs in version control (Git) alongside code
- Enable version tracking, `git bisect`, and PR-based doc reviews
- Update docs in the **same PR** as code changes when possible

### Diagrams as Code
- Use text-based formats (Mermaid, PlantUML, Structurizr) for diagrams—easier to diff and version
- Keeps diagrams close to the codebase
- Tooling: Mermaid (used in this project), PlantUML, C4-PlantUML

### Structure for Audiences
- **Diátaxis methodology**: Tutorials, How-to guides, Reference, Explanations
- C4 model: Context → Container → Component → Code (hierarchical, one diagram per level)

---

## 2. Architecture Decision Records (ADRs)

### AWS Prescriptive Guidance
- **Ownership:** Empower all team members to create/own ADRs (distributed governance)
- **History:** Preserve change history; when superseding, mark old ADR as "Superseded" and keep it in the log (append-only)
- **Central storage:** Git repo or wiki; versioned and accessible
- **Review cadence:** Regular ADR meetings (before/after standup); expect 2–3 sprints to stabilize on greenfield
- **Non-compliant code:** Either update gradually or create explicit technical-debt tasks

### ADR Content Quality
- Clear problem statement + context
- Alternatives considered with evaluation criteria
- Decision rationale and implications
- Related decisions and dependencies
- Status: proposed | accepted | deprecated | superseded

### Microsoft Well-Architected
- ADR as a living artifact with identified owners
- Traceability: link decisions to requirements and implementation

---

## 3. Spec-Driven Development (SDD)

### Three Implementation Levels (Martin Fowler / Thoughtworks)
1. **Spec-first:** Spec guides AI-assisted development, then may be discarded
2. **Spec-anchored:** Spec persists for evolution and maintenance
3. **Spec-as-source:** Spec is the primary artifact; humans edit specs, not code

### Traceability
- **Bidirectional traceability:** Requirements ↔ Spec ↔ Tests ↔ Implementation (NASA SWE-072)
- Specifications as "living, executable artifacts that evolve with the project" (GitHub Spec Kit)
- Spec-anchored = maintenance means evolving specifications, not just code

### GitHub Spec Kit
- **Constitution:** High-level principles applied to every change
- Workflow: Constitution → Specify → Plan → Tasks
- Specs = shared source of truth; refine when project grows, break down when tasks feel too large

---

## 4. Architecture Governance & Review Gates

### Enterprise Gating (Yale IT, TOGAF-style)
- **Initiate Gate:** Assign lead architect, engage governance
- **Design Gate:** Preliminary architecture; ruling: Approved | Approved with contingency | Not approved
- **Build Gate:** Document substantive design changes for final approval
- **Change Advisory Board:** Implementation concerns

### Modern Governance (AWS)
- Move from one-off signoffs to **continuous, collaborative** model
- **Preapproved blueprints** instead of ad hoc reviews
- **Distributed governance** (domain councils, async approvals)
- **Automated insights** and policy-as-code
- Risk-aware controls scaled proportionally; transparency in criteria

---

## 5. C4 Model for Architecture Diagrams

### Hierarchical Abstractions
- **System:** Highest level delivering value
- **Container:** Independently deployable (apps, DBs)
- **Component:** Building blocks within containers
- **Code:** UML class level (rarely needed)

### Living Documentation
- C4 designed to minimize gap between docs and source code
- Notation and tooling independent
- Widely adopted (Spotify, Decathlon, many tools)

---

## 6. Automation & CI/CD

### Documentation Sync
- **CI triggers:** Update or validate docs when code changes (e.g. MkDocs, Docusaurus)
- **Contract tests:** Ensure OpenAPI matches implementation
- **AI-assisted updates:** GitHub Copilot, Cursor—update docs to reflect current implementation

### PR Practices
- PR template with checklist: "Does this require HLD/LLD/ADR update?"
- Docs updated in same PR as code when change affects architecture

---

## 7. Alignment with This Project

| Practice | Our Implementation |
|----------|-------------------|
| Docs-as-code | HLD, LLD, ADRs in Git; Mermaid diagrams |
| Upkeep matrix | "When You Change… Update This" in GOVERNANCE-FLOW |
| ADR ownership | Anyone can create; store in 02-design/ |
| Spec-anchored | Workflows persist; upkeep flow documents code→docs |
| PR checklist | .github/PULL_REQUEST_TEMPLATE.md |
| Governance flow | Ingest→Design→LLD→License→Build + upkeep |
| C4 | Can adopt C4 hierarchy in HLD (Context/Container/Component) |

---

## References

- [AWS Architectural Decision Records - Best Practices](https://docs.aws.amazon.com/prescriptive-guidance/latest/architectural-decision-records/best-practices.html)
- [C4 Model](https://c4model.com/)
- [GitHub Spec Kit / Spec-Driven Development](https://github.com/github/spec-kit) — constitution, specify/plan/tasks workflow, AGENTS.md
- [joelparkerhenderson/architecture-decision-record](https://github.com/joelparkerhenderson/architecture-decision-record) — ADR templates, file naming (imperative verb), lifecycle, fitness functions
- [MADR (Markdown Architectural Decision Records)](https://adr.github.io/madr/) — Context/Problem/Options/Decision/Consequences, confirmation
- [milanm/architecture-docs](https://github.com/milanm/architecture-docs) — arc42 + C4 + Structurizr + AsciiDoc
- [Martin Fowler: Understanding Spec-Driven Development](https://martinfowler.com/articles/exploring-gen-ai/sdd-3-tools.html)
- [AWS: Empower Teams with Modern Architecture Governance](https://aws.amazon.com/blogs/architecture/empower-your-teams-with-modern-architecture-governance/)
- [Diagrams as Code](https://engineering.deptagency.com/diagrams-as-code)
- [NASA SWE-072: Bidirectional Traceability](https://swehb.nasa.gov/display/SWEHBVB/SWE-072+-+Bidirectional+Traceability)
- [Microsoft: Maintain an ADR](https://learn.microsoft.com/en-us/azure/well-architected/architect-role/architecture-decision-record)
