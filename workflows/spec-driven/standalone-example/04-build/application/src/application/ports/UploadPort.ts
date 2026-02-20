// Application Port - Upload Use Case
// Hexagonal Architecture - Port (Interface)

import { Document } from '../../domain/entities/Document';

export interface FileUpload {
  buffer: Buffer;
  fileName: string;
  mimeType: string;
  size: number;
}

export interface UploadResult {
  document: Document;
  virusScanPassed: boolean;
}

export interface UploadPort {
  /**
   * Upload a document with validation and virus scanning
   * @param file The file to upload
   * @param userId The user uploading the document
   * @param metadata Optional document metadata
   * @returns Upload result with document and scan status
   */
  uploadDocument(
    file: FileUpload,
    userId: string,
    metadata?: { title?: string; description?: string; tags?: string[] }
  ): Promise<UploadResult>;
}
