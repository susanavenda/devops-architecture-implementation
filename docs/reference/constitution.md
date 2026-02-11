# Constitution — Immutable Principles

> Principles applied to **every** change. Like GitHub Spec Kit's constitution—the foundation for AI-assisted development.

## Architecture

1. **Hexagonal pattern** — Domain, ports, adapters. No domain dependencies on infrastructure.
2. **Microservices** — Independent deployable units with clear boundaries.
3. **Zero-trust** — mTLS between services, network segmentation, least privilege.
4. **C4 model** — Context → Container → Component diagrams; one level per diagram.

## Security

5. **Encryption** — At rest (AES-256) and in transit (TLS 1.3).
6. **Non-root containers** — Run as unprivileged user; drop capabilities.
7. **No secrets in code** — Use env vars, secrets managers.

## Compliance

8. **License to Build** — No implementation without compliance verification (NIS2, ISO27001, GDPR as applicable).
9. **Audit trail** — Document access, changes, decisions.

## Documentation

10. **Docs-as-code** — Store in Git; diagrams as Mermaid.
11. **Upkeep** — Code changes → update HLD/LLD/ADRs in same PR.
12. **Traceability** — Link RFP → ASRs → HLD → LLD → Code with IDs.
13. **ADR for decisions** — Significant architectural choices go in ADRs; supersede, don't delete.

## Process

14. **Governance flow** — Ingest → Design → LLD → License → Build. No shortcuts.
15. **Distributed ownership** — Any team member can create/own ADRs and update docs.
