import 'package:dartz/dartz.dart';
import 'package:life_os/core/errors/failures.dart';
import 'package:life_os/features/vault/domain/entities/document.dart';

/// Document Repository Interface - Defines contract for document operations
abstract class DocumentRepository {
  // CREATE
  Future<Either<Failure, Document>> createDocument(Document document);

  // READ
  Future<Either<Failure, Document?>> getDocumentById(String id);
  Future<Either<Failure, List<Document>>> getAllDocuments();
  Future<Either<Failure, List<Document>>> getDocumentsByType(DocumentType type);
  Future<Either<Failure, List<Document>>> getDocumentsByStatus(DocumentStatus status);
  Future<Either<Failure, List<Document>>> searchDocuments(String query);
  Future<Either<Failure, List<Document>>> getExpiringDocuments(int daysThreshold);

  // UPDATE
  Future<Either<Failure, Document>> updateDocument(Document document);
  Future<Either<Failure, void>> archiveDocument(String id);
  Future<Either<Failure, void>> restoreDocument(String id);

  // DELETE
  Future<Either<Failure, void>> deleteDocument(String id);
  Future<Either<Failure, void>> permanentlyDeleteDocument(String id);

  // SECURITY
  Future<Either<Failure, bool>> verifyBiometric();
  Future<Either<Failure, void>> toggleBiometricLock(String id, bool require);

  // CLOUD SYNC
  Future<Either<Failure, void>> enableCloudBackup(String id);
  Future<Either<Failure, void>> disableCloudBackup(String id);
}
