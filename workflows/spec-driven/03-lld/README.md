# Low-Level Design (LLD)

**Goal:** Detailed design per component—class structure, data models, APIs, and logic—to enable implementation.

**Input:** HLD (`02-design/hld.md`)  
**Output:** Per-component LLD documents, data model schemas, interface specs

## Contents

| Document | Description |
|----------|-------------|
| `lld-document-upload-service.md` | Document Upload Service — class diagram, ports/adapters, flows |
| `lld-data-models.md` | Entity schemas, database tables, API request/response shapes |

## LLD Checklist (per component)

- [ ] Class/module structure (Hexagonal: Domain, Application, Adapters)
- [ ] Port interfaces (TypeScript/Java signatures)
- [ ] Adapter implementations (REST, S3, Queue, etc.)
- [ ] Data model (entities, value objects, DB schema)
- [ ] API contract details (OpenAPI schema alignment)
- [ ] Sequence diagram (component-level flows)
- [ ] Error handling strategy
- [ ] Validation rules

## AI Prompt Example

```
Generate a Low-Level Design for the Document Upload Service based on 
02-design/hld.md. Include:
1. Class diagram (Mermaid) with Domain, Ports, Adapters
2. Port interface definitions (UploadPort, StoragePort, VirusScanPort)
3. Data model for Document entity (fields, validation)
4. Detailed sequence diagram for upload flow
5. Error handling and retry logic
```
