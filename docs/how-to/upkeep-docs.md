# How to Upkeep Architecture Documentation

Keep HLD, LLD, and ADRs in sync when code or design changes.

## When You Change… Update This

| Change type | Update |
|-------------|--------|
| New service / new API | HLD (C4 Container diagram), LLD, ADR (if new pattern), OpenAPI |
| API contract change | `05-build/api/openapi.yaml`, LLD data models |
| New DB table / schema | `03-lld/lld-data-models.md`, HLD if new data store |
| Technology switch | New ADR in `02-design/`, HLD, LLD |
| Refactor / rename | LLD, HLD if boundaries change |
| New compliance requirement | ASRs, `04-license/` |

## Process

1. **Before merging:** Ask: *Does this require an HLD/LLD/ADR update?*
2. **Same PR:** Prefer updating docs in the same PR as the code change.
3. **ADR for significant changes:** Add `adr-NNN-title.md` for tech choices, pattern changes, major refactors.
4. **Supersede, don't delete:** When an ADR is replaced, mark it `Status: Superseded` and add a new ADR with `Supersedes: ADR-NNN`.

## AI Prompt

```
I changed [describe change]. Update the architecture documentation:
- 02-design/hld.md — C4 diagrams (Context, Container, Component)
- 03-lld/ — data models, interfaces
- 05-build/api/openapi.yaml — if API changed
Create an ADR in 02-design/ if this is a significant architectural decision.
```

## PR Checklist

Use the Architecture Upkeep section in the PR template. See [reference/GOVERNANCE-FLOW.md](../reference/GOVERNANCE-FLOW.md#upkeep-keep-documentation-in-sync).
