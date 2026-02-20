# Low-Level Design: Document Upload Service

**Component:** Document Upload Service  
**Based on:** HLD (§3.1), ASRs F-ASR-001, F-ASR-002  
**Pattern:** Hexagonal Architecture

---

## 1. Component Structure

```mermaid
classDiagram
    class UploadDocumentUseCase {
        +execute(file, userId): Result~Document~
        -validateFile(file): ValidationResult
        -scanForVirus(file): ScanResult
    }
    class UploadPort {
        <<interface>>
        +upload(file, metadata): Promise~StorageResult~
        +getPresignedUrl(key): Promise~string~
    }
    class VirusScanPort {
        <<interface>>
        +scan(file): Promise~ScanResult~
    }
    class AuditPort {
        <<interface>>
        +log(event): Promise~void~
    }
    class MessageQueuePort {
        <<interface>>
        +publish(event): Promise~void~
    }
    class S3StorageAdapter {
        +upload(file, metadata): Promise~StorageResult~
        +getPresignedUrl(key): Promise~string~
    }
    class Document {
        +id: DocumentId
        +fileName: string
        +fileType: string
        +fileSize: number
        +uploadedAt: Date
        +uploadedBy: string
        +version: number
        +storageKey: string
    }

    UploadDocumentUseCase --> UploadPort : uses
    UploadDocumentUseCase --> VirusScanPort : uses
    UploadDocumentUseCase --> AuditPort : uses
    UploadDocumentUseCase --> MessageQueuePort : uses
    S3StorageAdapter ..|> UploadPort : implements
    UploadDocumentUseCase --> Document : creates
```

---

## 2. Port Interfaces

### UploadPort (Storage)

```typescript
interface StorageResult {
  storageKey: string;
  versionId: string;
  checksum: string;
  encryptionKeyId?: string;
}

interface UploadPort {
  upload(file: Buffer, metadata: StorageMetadata): Promise<StorageResult>;
  getPresignedUrl(key: string, expirySeconds: number): Promise<string>;
}
```

### VirusScanPort

```typescript
interface ScanResult {
  clean: boolean;
  scanId: string;
  scannedAt: Date;
  threats?: string[];
}

interface VirusScanPort {
  scan(file: Buffer, fileName: string): Promise<ScanResult>;
}
```

### AuditPort

```typescript
interface AuditEvent {
  eventType: 'DOCUMENT_UPLOADED' | 'DOCUMENT_REJECTED' | 'SCAN_FAILED';
  userId: string;
  documentId?: string;
  details: Record<string, unknown>;
  timestamp: Date;
}

interface AuditPort {
  log(event: AuditEvent): Promise<void>;
}
```

### MessageQueuePort

```typescript
interface DocumentUploadedEvent {
  documentId: string;
  storageKey: string;
  fileName: string;
  uploadedBy: string;
  timestamp: string;
}

interface MessageQueuePort {
  publish(event: DocumentUploadedEvent): Promise<void>;
}
```

---

## 3. Data Model: Document Entity

```typescript
interface Document {
  id: DocumentId;           // UUID
  fileName: string;         // max 255 chars
  fileType: string;         // MIME type
  fileSize: number;         // bytes, max 50MB
  uploadedAt: Date;
  uploadedBy: string;       // User ID
  version: number;          // starts at 1
  metadata: DocumentMetadata;
  permissions: DocumentPermissions;
  storageKey: string;       // S3 key
  encryptionKeyId?: string;
  checksum: string;         // SHA-256
}

// Validation rules (from RFP)
// - fileSize <= 50 * 1024 * 1024 (50MB)
// - fileType in [application/pdf, application/vnd.openxmlformats..., image/*, ...]
// - fileName: alphanumeric, dash, underscore
```

---

## 4. Use Case: Upload Document

```mermaid
sequenceDiagram
    participant API as REST Adapter
    participant UC as UploadDocumentUseCase
    participant Validate
    participant VirusScan
    participant Storage
    participant Queue
    participant Audit

    API->>UC: execute(file, userId)
    UC->>Validate: validateFile(file)
    alt Validation fails
        Validate-->>UC: ValidationError
        UC->>Audit: log(REJECTED)
        UC-->>API: 400 Bad Request
    end
    UC->>VirusScan: scan(file)
    alt Infected
        VirusScan-->>UC: ScanResult(clean: false)
        UC->>Audit: log(REJECTED)
        UC-->>API: 400 Bad Request
    end
    UC->>Storage: upload(file, metadata)
    Storage-->>UC: StorageResult
    UC->>UC: create Document entity
    UC->>Queue: publish(DocumentUploadedEvent)
    UC->>Audit: log(UPLOADED)
    UC-->>API: 201 Created (documentId)
```

---

## 5. Error Handling

| Error | HTTP | Action |
|-------|------|--------|
| File too large | 400 | Reject, log |
| Invalid file type | 400 | Reject, log |
| Virus detected | 400 | Reject, log, alert |
| Storage unavailable | 503 | Retry 3x, then 503 |
| Virus scan timeout | 504 | Fail closed (reject) |
| Audit failure | — | Log locally, don't block upload |

---

## 6. Adapter Mapping

| Port | Adapter | Implementation |
|------|---------|----------------|
| UploadPort | S3Adapter | AWS S3 client, KMS encryption |
| VirusScanPort | ClamAVAdapter / SaaSAdapter | ClamAV or third-party API |
| AuditPort | CloudWatchAdapter | CloudWatch Logs / SIEM |
| MessageQueuePort | SQSAdapter | Amazon SQS |

---

**Next:** [04-license](../04-license/) — Compliance verification before Build
