# C4 Model (Structurizr DSL)

C4 architecture model for the Secure Document Management API. Matches the HLD in `../hld.md`.

## Validate (CI)

```bash
docker run --rm -v $PWD:/workspace -w /workspace structurizr/cli validate \
  -workspace workflows/spec-driven/02-design/c4/structurizr.dsl
```

## Generate diagrams (local)

```bash
bash scripts/generate-c4-diagrams.sh
```

Output: `workflows/spec-driven/02-design/c4/diagrams/` (PlantUML)
