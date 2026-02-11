# Traceability

Bidirectional links between requirements, design, and implementation. Aligned with NASA SWE-072 and spec-driven development.

## Flow

```
RFP (sections)  →  ASRs (F-ASR-xxx, NF-ASR-xxx)
                        ↓
                   HLD (C4 diagrams, sections)
                        ↓
                   LLD (components, data models)
                        ↓
                   OpenAPI, Code (modules)
```

## Identifiers

| Artifact | ID format | Example |
|----------|-----------|---------|
| ASR (functional) | F-ASR-NNN | F-ASR-001 |
| ASR (non-functional) | NF-ASR-NNN | NF-ASR-001 |
| ASR (compliance) | C-ASR-NNN | C-ASR-001 |
| ADR | ADR-NNN | ADR-001 |
| HLD section | Section number | §3.1 |
| LLD component | Component name | Document Upload Service |

## Linking

- In HLD: "Implements F-ASR-001, F-ASR-002"
- In LLD: "Implements HLD §3.1; ASRs: F-ASR-001"
- In ADR: "Addresses NF-ASR-002 (scalability)"
- In code: Comments with `@implements F-ASR-001` (optional)

## Upkeep

When code changes, update the chain backward: Code → LLD → HLD → ASRs (if requirements changed).
