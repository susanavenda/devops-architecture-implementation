// Application Use Case - Upload Document
// Hexagonal Architecture - Application Layer

import { Document, DocumentId, DocumentMetadata, DocumentPermissions } from '../../domain/entities/Document';
import { UploadPort, FileUpload, UploadResult } from '../ports/UploadPort';
import { StoragePort } from '../ports/StoragePort';
import { VirusScannerPort } from '../ports/VirusScannerPort';
import { AuditPort } from '../ports/AuditPort';
import { v4 as uuidv4 } from 'uuid';

export class UploadDocumentUseCase implements UploadPort {
  constructor(
    private storageAdapter: StoragePort,
    private virusScannerAdapter: VirusScannerPort,
    private auditAdapter: AuditPort
  ) {}

  async uploadDocument(
    file: FileUpload,
    userId: string,
    metadata?: { title?: string; description?: string; tags?: string[] }
  ): Promise<UploadResult> {
    // 1. Validate file
    this.validateFile(file);

    // 2. Scan for viruses
    const virusScanResult = await this.virusScannerAdapter.scan(file.buffer);
    if (!virusScanResult.isClean) {
      await this.auditAdapter.log({
        event: 'document_upload_rejected',
        userId,
        reason: 'virus_detected',
        fileName: file.fileName,
        timestamp: new Date()
      });
      throw new Error(`Virus detected: ${virusScanResult.threatName}`);
    }

    // 3. Generate document ID and storage key
    const documentId = new DocumentId(uuidv4());
    const storageKey = `documents/${userId}/${documentId.value}/${file.fileName}`;

    // 4. Encrypt and store file
    const encryptionKeyId = await this.storageAdapter.storeEncrypted(
      storageKey,
      file.buffer,
      file.mimeType
    );

    // 5. Create document entity
    const documentMetadata: DocumentMetadata = {
      title: metadata?.title || file.fileName,
      description: metadata?.description || '',
      tags: metadata?.tags || []
    };

    const documentPermissions: DocumentPermissions = {
      read: [userId],  // Owner can read
      write: [userId]   // Owner can write
    };

    const document = new Document(
      documentId,
      file.fileName,
      file.mimeType,
      file.size,
      new Date(),
      userId,
      1,
      documentMetadata,
      documentPermissions,
      storageKey,
      encryptionKeyId
    );

    // 6. Store document metadata
    await this.storageAdapter.storeMetadata(document);

    // 7. Audit log
    await this.auditAdapter.log({
      event: 'document_uploaded',
      userId,
      documentId: documentId.value,
      fileName: file.fileName,
      fileSize: file.size,
      timestamp: new Date()
    });

    return {
      document,
      virusScanPassed: true
    };
  }

  private validateFile(file: FileUpload): void {
    const MAX_FILE_SIZE = 50 * 1024 * 1024; // 50MB
    const ALLOWED_MIME_TYPES = [
      'application/pdf',
      'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
      'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      'image/jpeg',
      'image/png'
    ];

    if (file.size > MAX_FILE_SIZE) {
      throw new Error(`File size exceeds maximum allowed size of ${MAX_FILE_SIZE} bytes`);
    }

    if (!ALLOWED_MIME_TYPES.includes(file.mimeType)) {
      throw new Error(`File type ${file.mimeType} is not allowed`);
    }
  }
}
