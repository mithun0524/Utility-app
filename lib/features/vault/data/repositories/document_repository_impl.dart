import 'package:dartz/dartz.dart';
import 'package:isar/isar.dart';
import 'package:life_os/core/errors/failures.dart';
import 'package:life_os/features/vault/data/models/document_model.dart';
import 'package:life_os/features/vault/domain/entities/document.dart';
import 'package:life_os/features/vault/domain/repositories/document_repository.dart';
import 'package:local_auth/local_auth.dart';

/// Document Repository Implementation - Manages document data with Isar
class DocumentRepositoryImpl implements DocumentRepository {
  final Isar isar;
  final LocalAuthentication _localAuth = LocalAuthentication();

  DocumentRepositoryImpl({required this.isar});

  @override
  Future<Either<Failure, Document>> createDocument(Document document) async {
    try {
      final model = DocumentModel.fromEntity(document);

      await isar.writeTxn(() async {
        await isar.documentModels.put(model);
      });

      return Right(model.toEntity());
    } catch (e) {
      return Left(StorageFailure(message: 'Failed to create document: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, Document?>> getDocumentById(String id) async {
    try {
      final model = await isar.documentModels.filter().documentIdEqualTo(id).findFirst();

      if (model == null) {
        return const Right(null);
      }

      return Right(model.toEntity());
    } catch (e) {
      return Left(StorageFailure(message: 'Failed to get document: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<Document>>> getAllDocuments() async {
    try {
      final models = await isar.documentModels
          .filter()
          .statusEqualTo('active')
          .sortByCreatedAtDesc()
          .findAll();

      final documents = models.map((m) => m.toEntity()).toList();
      return Right(documents);
    } catch (e) {
      return Left(StorageFailure(message: 'Failed to get documents: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<Document>>> getDocumentsByType(DocumentType type) async {
    try {
      final allModels = await isar.documentModels.filter().statusEqualTo('active').findAll();

      // Manual filtering by type (Isar limitation for custom enums)
      final typeString = DocumentModel.documentTypeToString(type);
      final filtered = allModels.where((m) => m.documentType == typeString).toList();

      // Sort by created date descending
      filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      final documents = filtered.map((m) => m.toEntity()).toList();
      return Right(documents);
    } catch (e) {
      return Left(StorageFailure(message: 'Failed to get documents by type: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<Document>>> getDocumentsByStatus(DocumentStatus status) async {
    try {
      final statusString = DocumentModel.documentStatusToString(status);
      final models = await isar.documentModels
          .filter()
          .statusEqualTo(statusString)
          .sortByCreatedAtDesc()
          .findAll();

      final documents = models.map((m) => m.toEntity()).toList();
      return Right(documents);
    } catch (e) {
      return Left(StorageFailure(message: 'Failed to get documents by status: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<Document>>> searchDocuments(String query) async {
    try {
      if (query.trim().isEmpty) {
        return await getAllDocuments();
      }

      final allModels = await isar.documentModels.filter().statusEqualTo('active').findAll();

      // Case-insensitive search in title, description, documentNumber
      final queryLower = query.toLowerCase();
      final filtered = allModels.where((m) {
        final titleMatch = m.title.toLowerCase().contains(queryLower);
        final descMatch = m.description.toLowerCase().contains(queryLower);
        final numMatch = m.documentNumber?.toLowerCase().contains(queryLower) ?? false;
        return titleMatch || descMatch || numMatch;
      }).toList();

      // Sort by relevance (title match first, then created date)
      filtered.sort((a, b) {
        final aTitle = a.title.toLowerCase().contains(queryLower);
        final bTitle = b.title.toLowerCase().contains(queryLower);
        if (aTitle && !bTitle) return -1;
        if (!aTitle && bTitle) return 1;
        return b.createdAt.compareTo(a.createdAt);
      });

      final documents = filtered.map((m) => m.toEntity()).toList();
      return Right(documents);
    } catch (e) {
      return Left(StorageFailure(message: 'Failed to search documents: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<Document>>> getExpiringDocuments(int daysThreshold) async {
    try {
      final now = DateTime.now();
      final threshold = now.add(Duration(days: daysThreshold));

      final allModels = await isar.documentModels.filter().statusEqualTo('active').findAll();

      // Filter documents with expiry date within threshold
      final filtered = allModels.where((m) {
        if (m.expiryDate == null) return false;
        return m.expiryDate!.isAfter(now) && m.expiryDate!.isBefore(threshold);
      }).toList();

      // Sort by expiry date ascending (soonest first)
      filtered.sort((a, b) => a.expiryDate!.compareTo(b.expiryDate!));

      final documents = filtered.map((m) => m.toEntity()).toList();
      return Right(documents);
    } catch (e) {
      return Left(StorageFailure(message: 'Failed to get expiring documents: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, Document>> updateDocument(Document document) async {
    try {
      final existingModel = await isar.documentModels
          .filter()
          .documentIdEqualTo(document.id)
          .findFirst();

      if (existingModel == null) {
        return Left(StorageFailure(message: 'Document not found'));
      }

      final model = DocumentModel.fromEntity(document);
      model.id = existingModel.id; // Preserve Isar ID

      await isar.writeTxn(() async {
        await isar.documentModels.put(model);
      });

      return Right(model.toEntity());
    } catch (e) {
      return Left(StorageFailure(message: 'Failed to update document: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> archiveDocument(String id) async {
    try {
      final model = await isar.documentModels.filter().documentIdEqualTo(id).findFirst();

      if (model == null) {
        return Left(StorageFailure(message: 'Document not found'));
      }

      model.status = 'archived';
      model.updatedAt = DateTime.now();

      await isar.writeTxn(() async {
        await isar.documentModels.put(model);
      });

      return const Right(null);
    } catch (e) {
      return Left(StorageFailure(message: 'Failed to archive document: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> restoreDocument(String id) async {
    try {
      final model = await isar.documentModels.filter().documentIdEqualTo(id).findFirst();

      if (model == null) {
        return Left(StorageFailure(message: 'Document not found'));
      }

      model.status = 'active';
      model.updatedAt = DateTime.now();

      await isar.writeTxn(() async {
        await isar.documentModels.put(model);
      });

      return const Right(null);
    } catch (e) {
      return Left(StorageFailure(message: 'Failed to restore document: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteDocument(String id) async {
    try {
      final model = await isar.documentModels.filter().documentIdEqualTo(id).findFirst();

      if (model == null) {
        return Left(StorageFailure(message: 'Document not found'));
      }

      // Soft delete - mark as deleted
      model.status = 'deleted';
      model.updatedAt = DateTime.now();

      await isar.writeTxn(() async {
        await isar.documentModels.put(model);
      });

      return const Right(null);
    } catch (e) {
      return Left(StorageFailure(message: 'Failed to delete document: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> permanentlyDeleteDocument(String id) async {
    try {
      final model = await isar.documentModels.filter().documentIdEqualTo(id).findFirst();

      if (model == null) {
        return Left(StorageFailure(message: 'Document not found'));
      }

      await isar.writeTxn(() async {
        await isar.documentModels.delete(model.id);
      });

      return const Right(null);
    } catch (e) {
      return Left(StorageFailure(message: 'Failed to permanently delete document: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, bool>> verifyBiometric() async {
    try {
      // Check if biometric hardware is available
      final canCheckBiometrics = await _localAuth.canCheckBiometrics;
      final isDeviceSupported = await _localAuth.isDeviceSupported();

      if (!canCheckBiometrics || !isDeviceSupported) {
        return Left(PermissionFailure(message: 'Biometric authentication not available'));
      }

      // Authenticate
      final authenticated = await _localAuth.authenticate(
        localizedReason: 'Verify your identity to access secure documents',
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );

      return Right(authenticated);
    } catch (e) {
      return Left(AuthFailure(message: 'Biometric verification failed: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> toggleBiometricLock(String id, bool require) async {
    try {
      final model = await isar.documentModels.filter().documentIdEqualTo(id).findFirst();

      if (model == null) {
        return Left(StorageFailure(message: 'Document not found'));
      }

      model.requiresBiometric = require;
      model.updatedAt = DateTime.now();

      await isar.writeTxn(() async {
        await isar.documentModels.put(model);
      });

      return const Right(null);
    } catch (e) {
      return Left(StorageFailure(message: 'Failed to toggle biometric lock: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> enableCloudBackup(String id) async {
    try {
      final model = await isar.documentModels.filter().documentIdEqualTo(id).findFirst();

      if (model == null) {
        return Left(StorageFailure(message: 'Document not found'));
      }

      model.hasCloudBackup = true;
      model.updatedAt = DateTime.now();

      await isar.writeTxn(() async {
        await isar.documentModels.put(model);
      });

      // TODO: Implement actual cloud upload in Phase 5
      return const Right(null);
    } catch (e) {
      return Left(StorageFailure(message: 'Failed to enable cloud backup: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> disableCloudBackup(String id) async {
    try {
      final model = await isar.documentModels.filter().documentIdEqualTo(id).findFirst();

      if (model == null) {
        return Left(StorageFailure(message: 'Document not found'));
      }

      model.hasCloudBackup = false;
      model.cloudStoragePath = null;
      model.updatedAt = DateTime.now();

      await isar.writeTxn(() async {
        await isar.documentModels.put(model);
      });

      // TODO: Implement actual cloud deletion in Phase 5
      return const Right(null);
    } catch (e) {
      return Left(StorageFailure(message: 'Failed to disable cloud backup: ${e.toString()}'));
    }
  }
}
