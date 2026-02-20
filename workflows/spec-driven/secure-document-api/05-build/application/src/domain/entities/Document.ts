// Domain Entity - Document
// Hexagonal Architecture - Domain Layer (no external dependencies)

export interface DocumentId {
  value: string;
}

export interface DocumentMetadata {
  title?: string;
  description?: string;
  tags: string[];
}

export interface DocumentPermissions {
  read: string[];  // User IDs or roles
  write: string[];  // User IDs or roles
}

export class Document {
  constructor(
    public readonly id: DocumentId,
    public readonly fileName: string,
    public readonly fileType: string,
    public readonly fileSize: number,
    public readonly uploadedAt: Date,
    public readonly uploadedBy: string,
    public readonly version: number,
    public readonly metadata: DocumentMetadata,
    public readonly permissions: DocumentPermissions,
    public readonly storageKey: string,  // S3 key
    public readonly encryptionKeyId?: string
  ) {}

  canRead(userId: string, userRoles: string[]): boolean {
    return (
      this.permissions.read.includes(userId) ||
      this.permissions.read.some(role => userRoles.includes(role)) ||
      this.uploadedBy === userId
    );
  }

  canWrite(userId: string, userRoles: string[]): boolean {
    return (
      this.permissions.write.includes(userId) ||
      this.permissions.write.some(role => userRoles.includes(role)) ||
      this.uploadedBy === userId
    );
  }

  updateMetadata(metadata: Partial<DocumentMetadata>): Document {
    return new Document(
      this.id,
      this.fileName,
      this.fileType,
      this.fileSize,
      this.uploadedAt,
      this.uploadedBy,
      this.version + 1,
      { ...this.metadata, ...metadata },
      this.permissions,
      this.storageKey,
      this.encryptionKeyId
    );
  }
}
