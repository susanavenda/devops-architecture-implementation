# How to Add an RFP

Add a new client or project RFP to the governance flow.

## Steps

1. **Create the RFP file**

   ```
   workflows/spec-driven/01-ingest/rfp-<client-or-project>.txt
   ```

   Include: business requirements, constraints, compliance needs, performance targets.

2. **Run Ingest (Stage 1)**

   Use Cursor with:
   ```
   Analyze the RFP in 01-ingest/rfp-<name>.txt and extract Architecturally 
   Significant Requirements. Follow the format in 01-ingest/asrs-extracted.md.
   Create 01-ingest/asrs-<name>.md.
   ```

3. **Run Design (Stage 2)**

   ```
   Generate High-Level Design based on 01-ingest/asrs-<name>.md. Use C4 model:
   - System Context diagram (level 1)
   - Container diagram (level 2)
   - Component diagram for key containers (level 3)
   Follow Hexagonal Architecture. Create ADRs for key decisions. Output to 02-design/.
   ```

4. **Run LLD (Stage 3)**

   ```
   Generate Low-Level Design for key components based on 02-design/hld.md. 
   Create 03-lld/lld-<component>.md and update lld-data-models.md.
   ```

5. **Run License (Stage 4)**

   ```
   Verify HLD and LLD against compliance frameworks. Generate 04-license/compliance-<name>.md.
   Grant or deny License to Build.
   ```

6. **Run Build (Stage 5)**

   ```
   Generate implementation based on licensed HLD and LLD: Terraform, OpenAPI, 
   Docker, Kubernetes, application code. Output to 05-build/ or services/.
   ```

## Traceability

Link artifacts with IDs:

- RFP sections → ASRs (e.g. F-ASR-001)
- ASRs → HLD sections, ADRs
- HLD → LLD components
- LLD → OpenAPI, code modules

See [Traceability](../explanation/traceability.md).
