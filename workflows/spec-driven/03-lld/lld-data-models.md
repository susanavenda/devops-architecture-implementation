# Low-Level Design: Data Models

**Based on:** HLD (§2, §11), ASRs F-ASR-002, F-ASR-003  
**Scope:** Document metadata, search index, audit events

---

## 1. Document Metadata (PostgreSQL)

```sql
CREATE TABLE documents (
  id                UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  storage_key       VARCHAR(512) NOT NULL,
  file_name         VARCHAR(255) NOT NULL,
  file_type         VARCHAR(128) NOT NULL,
  file_size         BIGINT NOT NULL CHECK (file_size > 0 AND file_size <= 52428800),
  checksum          VARCHAR(64) NOT NULL,
  version           INTEGER NOT NULL DEFAULT 1,
  uploaded_at       TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  uploaded_by       VARCHAR(255) NOT NULL,
  encryption_key_id VARCHAR(256),
  metadata          JSONB DEFAULT '{}',
  created_at        TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at        TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_documents_uploaded_by ON documents(uploaded_by);
CREATE INDEX idx_documents_uploaded_at ON documents(uploaded_at);
CREATE INDEX idx_documents_file_type ON documents(file_type);
CREATE INDEX idx_documents_metadata ON documents USING GIN (metadata);
```

---

## 2. Document Permissions (PostgreSQL)

```sql
CREATE TABLE document_permissions (
  document_id UUID NOT NULL REFERENCES documents(id) ON DELETE CASCADE,
  principal_id VARCHAR(255) NOT NULL,
  principal_type VARCHAR(16) NOT NULL CHECK (principal_type IN ('user', 'role')),
  permission   VARCHAR(16) NOT NULL CHECK (permission IN ('read', 'write', 'admin')),
  granted_at   TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  PRIMARY KEY (document_id, principal_id, principal_type, permission)
);
```

---

## 3. Document Versions (PostgreSQL)

```sql
CREATE TABLE document_versions (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  document_id UUID NOT NULL REFERENCES documents(id) ON DELETE CASCADE,
  version     INTEGER NOT NULL,
  storage_key VARCHAR(512) NOT NULL,
  checksum    VARCHAR(64) NOT NULL,
  created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  created_by  VARCHAR(255) NOT NULL,
  UNIQUE (document_id, version)
);
```

---

## 4. Search Index (OpenSearch mapping)

```json
{
  "mappings": {
    "properties": {
      "document_id": { "type": "keyword" },
      "file_name": { "type": "text", "analyzer": "standard" },
      "file_type": { "type": "keyword" },
      "uploaded_at": { "type": "date" },
      "uploaded_by": { "type": "keyword" },
      "metadata": {
        "type": "object",
        "properties": {
          "title": { "type": "text" },
          "description": { "type": "text" },
          "tags": { "type": "keyword" }
        }
      },
      "content_extract": { "type": "text", "analyzer": "standard" }
    }
  }
}
```

---

## 5. API Request/Response Schemas (OpenAPI alignment)

### POST /documents (Upload)

```yaml
DocumentUploadRequest:
  type: object
  required: [file]
  properties:
    file:
      type: string
      format: binary
    metadata:
      type: object
      properties:
        title: { type: string }
        description: { type: string }
        tags: { type: array, items: { type: string } }

DocumentUploadResponse:
  type: object
  properties:
    id: { type: string, format: uuid }
    fileName: { type: string }
    fileSize: { type: integer }
    version: { type: integer }
    uploadedAt: { type: string, format: date-time }
    storageKey: { type: string }
```

### GET /documents/{id}

```yaml
DocumentMetadataResponse:
  type: object
  properties:
    id: { type: string, format: uuid }
    fileName: { type: string }
    fileType: { type: string }
    fileSize: { type: integer }
    version: { type: integer }
    uploadedAt: { type: string, format: date-time }
    uploadedBy: { type: string }
    metadata: { type: object }
    permissions: { type: object }
```

---

## 6. Event Schemas (SQS/SNS)

### DocumentUploadedEvent

```json
{
  "eventType": "DOCUMENT_UPLOADED",
  "documentId": "uuid",
  "storageKey": "string",
  "fileName": "string",
  "uploadedBy": "string",
  "timestamp": "ISO8601",
  "version": 1
}
```

---

**Next:** [04-license](../04-license/) — Compliance verification
