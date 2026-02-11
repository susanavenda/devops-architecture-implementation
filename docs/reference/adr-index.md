# Architecture Decision Record (ADR) Index

Central index of all ADRs. Store in Git; version with code. See [AWS ADR Best Practices](../explanation/MARKET-BEST-PRACTICES.md).

## Active ADRs

| ID | Title | Status | Date | Owner |
|----|-------|--------|------|-------|
| [ADR-001](../../workflows/spec-driven/02-design/adr-001-microservices-pattern.md) | Microservices Architecture Pattern | Accepted | 2026-02-09 | — |
| [ADR-002](../../workflows/spec-driven/02-design/adr-002-hexagonal-architecture.md) | Hexagonal Architecture | Accepted | 2026-02-09 | — |

## Superseded

*None yet. When superseding, mark old ADR `Status: Superseded` and add `Supersedes: ADR-NNN` to new ADR.*

## Creating a New ADR

1. Copy [adr-template.md](adr-template.md) to `workflows/spec-driven/02-design/adr-NNN-title.md`
2. **Naming:** Use imperative verb phrase (e.g. `adr-003-choose-postgresql.md`, `adr-004-manage-secrets.md`). Lowercase, dashes.
3. Fill in problem, context, options, decision, consequences. Add **Confirmation** section for verification.
4. Add to this index
5. Anyone can create/own ADRs (distributed ownership)

### ADR Lifecycle (optional reference)

Initiating → Researching → Evaluating → Implementing → Maintaining → Sunsetting. For superseded decisions, create new ADR and mark old one `Status: Superseded`.

## Links

- **ADR location:** `workflows/spec-driven/02-design/`
- **Template:** [adr-template.md](adr-template.md)
- **Constitution:** [constitution.md](constitution.md)
