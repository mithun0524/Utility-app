import 'package:dartz/dartz.dart';
import 'package:life_os/core/errors/failures.dart';
import 'package:life_os/features/vault/domain/entities/document.dart';
import 'package:life_os/features/vault/domain/repositories/document_repository.dart';
import 'package:uuid/uuid.dart';

// ============ CREATE DOCUMENT USE CASE ============

class CreateDocumentParams {
  final String title;
  final DocumentType type;
  final String description;
  final String filePath;
  final String mimeType;
  final int fileSize;
  final String fileHash;
  final String? documentNumber;
  final DateTime? issuedDate;
  final DateTime? expiryDate;
  final String? issuer;
  final bool isEncrypted;
  final bool requiresBiometric;

  CreateDocumentParams({
    required this.title,
    required this.type,
    required this.description,
    required this.filePath,
    required this.mimeType,
    required this.fileSize,
    required this.fileHash,
    this.documentNumber,
    this.issuedDate,
    this.expiryDate,
    this.issuer,
    this.isEncrypted = true,
    this.requiresBiometric = false,
  });
}

class CreateDocumentUseCase {
  final DocumentRepository repository;

  CreateDocumentUseCase(this.repository);

  Future<Either<Failure, Document>> call(CreateDocumentParams params) async {
    // Validation
    if (params.title.trim().isEmpty) {
      return Left(ValidationFailure(message: 'Title cannot be empty'));
    }

    if (params.filePath.isEmpty) {
      return Left(ValidationFailure(message: 'File path is required'));
    }

    if (params.fileSize <= 0) {
      return Left(ValidationFailure(message: 'Invalid file size'));
    }

    // Create document entity
    final document = Document(
      id: const Uuid().v4(),
      title: params.title.trim(),
      type: params.type,
      description: params.description.trim(),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      filePath: params.filePath,
      mimeType: params.mimeType,
      fileSize: params.fileSize,
      fileHash: params.fileHash,
      documentNumber: params.documentNumber,
      issuedDate: params.issuedDate,
      expiryDate: params.expiryDate,
      issuer: params.issuer,
      isEncrypted: params.isEncrypted,
      requiresBiometric: params.requiresBiometric,
      hasCloudBackup: false,
      cloudStoragePath: null,
      isSynced: false,
      syncedAt: null,
      serverDocumentId: null,
      status: DocumentStatus.active,
    );

    return await repository.createDocument(document);
  }
}

// ============ GET DOCUMENTS USE CASE ============

class GetDocumentsUseCase {
  final DocumentRepository repository;

  GetDocumentsUseCase(this.repository);

  Future<Either<Failure, List<Document>>> call() async {
    return await repository.getAllDocuments();
  }
}

// ============ GET DOCUMENTS BY TYPE USE CASE ============

class GetDocumentsByTypeUseCase {
  final DocumentRepository repository;

  GetDocumentsByTypeUseCase(this.repository);

  Future<Either<Failure, List<Document>>> call(DocumentType type) async {
    return await repository.getDocumentsByType(type);
  }
}

// ============ GET EXPIRING DOCUMENTS USE CASE ============

class GetExpiringDocumentsUseCase {
  final DocumentRepository repository;

  GetExpiringDocumentsUseCase(this.repository);

  Future<Either<Failure, List<Document>>> call({int daysThreshold = 30}) async {
    if (daysThreshold <= 0) {
      return Left(ValidationFailure(message: 'Days threshold must be positive'));
    }
    return await repository.getExpiringDocuments(daysThreshold);
  }
}

// ============ SEARCH DOCUMENTS USE CASE ============

class SearchDocumentsUseCase {
  final DocumentRepository repository;

  SearchDocumentsUseCase(this.repository);

  Future<Either<Failure, List<Document>>> call(String query) async {
    return await repository.searchDocuments(query);
  }
}

// ============ UPDATE DOCUMENT USE CASE ============

class UpdateDocumentUseCase {
  final DocumentRepository repository;

  UpdateDocumentUseCase(this.repository);

  Future<Either<Failure, Document>> call(Document document) async {
    if (document.title.trim().isEmpty) {
      return Left(ValidationFailure(message: 'Title cannot be empty'));
    }

    final updatedDocument = document.copyWith(updatedAt: DateTime.now());
    return await repository.updateDocument(updatedDocument);
  }
}

// ============ DELETE DOCUMENT USE CASE ============

class DeleteDocumentUseCase {
  final DocumentRepository repository;

  DeleteDocumentUseCase(this.repository);

  Future<Either<Failure, void>> call(String id) async {
    return await repository.deleteDocument(id);
  }
}

// ============ ARCHIVE DOCUMENT USE CASE ============

class ArchiveDocumentUseCase {
  final DocumentRepository repository;

  ArchiveDocumentUseCase(this.repository);

  Future<Either<Failure, void>> call(String id) async {
    return await repository.archiveDocument(id);
  }
}

// ============ RESTORE DOCUMENT USE CASE ============

class RestoreDocumentUseCase {
  final DocumentRepository repository;

  RestoreDocumentUseCase(this.repository);

  Future<Either<Failure, void>> call(String id) async {
    return await repository.restoreDocument(id);
  }
}

// ============ VERIFY BIOMETRIC USE CASE ============

class VerifyBiometricUseCase {
  final DocumentRepository repository;

  VerifyBiometricUseCase(this.repository);

  Future<Either<Failure, bool>> call() async {
    return await repository.verifyBiometric();
  }
}

// ============ TOGGLE BIOMETRIC LOCK USE CASE ============

class ToggleBiometricLockUseCase {
  final DocumentRepository repository;

  ToggleBiometricLockUseCase(this.repository);

  Future<Either<Failure, void>> call(String id, bool require) async {
    return await repository.toggleBiometricLock(id, require);
  }
}

// ============ ENABLE CLOUD BACKUP USE CASE ============

class EnableCloudBackupUseCase {
  final DocumentRepository repository;

  EnableCloudBackupUseCase(this.repository);

  Future<Either<Failure, void>> call(String id) async {
    return await repository.enableCloudBackup(id);
  }
}

// ============ DISABLE CLOUD BACKUP USE CASE ============

class DisableCloudBackupUseCase {
  final DocumentRepository repository;

  DisableCloudBackupUseCase(this.repository);

  Future<Either<Failure, void>> call(String id) async {
    return await repository.disableCloudBackup(id);
  }
}
