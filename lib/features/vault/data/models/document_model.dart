import 'package:isar/isar.dart';
import 'package:life_os/features/vault/domain/entities/document.dart';

part 'document_model.g.dart';

@collection
class DocumentModel {
  Id id = Isar.autoIncrement;

  late String documentId; // UUID for sync
  late String title;
  late String documentType; // 'aadhaar', 'pan', 'passport', 'drivingLicense', 'voterId', etc.
  late String description;
  late DateTime createdAt;
  late DateTime updatedAt;

  // File metadata
  late String filePath; // Local file path
  late String mimeType; // 'image/jpeg', 'application/pdf', etc.
  late int fileSize; // in bytes
  late String fileHash; // SHA256 for integrity check

  // Document details
  String? documentNumber; // Aadhaar, PAN, etc.
  DateTime? issuedDate;
  DateTime? expiryDate;
  String? issuer;

  // Security
  late bool isEncrypted;
  late bool requiresBiometric; // Require biometric to view

  // Cloud backup
  late bool hasCloudBackup;
  String? cloudStoragePath;

  // Sync metadata
  late bool isSynced;
  DateTime? syncedAt;
  String? serverDocumentId;

  @Index()
  late String status; // 'active', 'archived', 'deleted'

  // Unnamed constructor for Isar
  DocumentModel();

  // Factory: Domain Entity → Data Model
  factory DocumentModel.fromEntity(Document document) {
    final model = DocumentModel();
    model.documentId = document.id;
    model.title = document.title;
    model.documentType = DocumentModel.documentTypeToString(document.type);
    model.description = document.description;
    model.createdAt = document.createdAt;
    model.updatedAt = document.updatedAt;
    model.filePath = document.filePath;
    model.mimeType = document.mimeType;
    model.fileSize = document.fileSize;
    model.fileHash = document.fileHash;
    model.documentNumber = document.documentNumber;
    model.issuedDate = document.issuedDate;
    model.expiryDate = document.expiryDate;
    model.issuer = document.issuer;
    model.isEncrypted = document.isEncrypted;
    model.requiresBiometric = document.requiresBiometric;
    model.hasCloudBackup = document.hasCloudBackup;
    model.cloudStoragePath = document.cloudStoragePath;
    model.isSynced = document.isSynced;
    model.syncedAt = document.syncedAt;
    model.serverDocumentId = document.serverDocumentId;
    model.status = DocumentModel.documentStatusToString(document.status);
    return model;
  }

  // Method: Data Model → Domain Entity
  Document toEntity() {
    return Document(
      id: documentId,
      title: title,
      type: DocumentModel.stringToDocumentType(documentType),
      description: description,
      createdAt: createdAt,
      updatedAt: updatedAt,
      filePath: filePath,
      mimeType: mimeType,
      fileSize: fileSize,
      fileHash: fileHash,
      documentNumber: documentNumber,
      issuedDate: issuedDate,
      expiryDate: expiryDate,
      issuer: issuer,
      isEncrypted: isEncrypted,
      requiresBiometric: requiresBiometric,
      hasCloudBackup: hasCloudBackup,
      cloudStoragePath: cloudStoragePath,
      isSynced: isSynced,
      syncedAt: syncedAt,
      serverDocumentId: serverDocumentId,
      status: DocumentModel.stringToDocumentStatus(status),
    );
  }

  // JSON serialization for sync
  Map<String, dynamic> toJson() {
    return {
      'documentId': documentId,
      'title': title,
      'documentType': documentType,
      'description': description,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'filePath': filePath,
      'mimeType': mimeType,
      'fileSize': fileSize,
      'fileHash': fileHash,
      'documentNumber': documentNumber,
      'issuedDate': issuedDate?.toIso8601String(),
      'expiryDate': expiryDate?.toIso8601String(),
      'issuer': issuer,
      'isEncrypted': isEncrypted,
      'requiresBiometric': requiresBiometric,
      'hasCloudBackup': hasCloudBackup,
      'cloudStoragePath': cloudStoragePath,
      'isSynced': isSynced,
      'syncedAt': syncedAt?.toIso8601String(),
      'serverDocumentId': serverDocumentId,
      'status': status,
    };
  }

  // Copy with method
  DocumentModel copyWith({
    String? documentId,
    String? title,
    String? documentType,
    String? description,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? filePath,
    String? mimeType,
    int? fileSize,
    String? fileHash,
    String? documentNumber,
    DateTime? issuedDate,
    DateTime? expiryDate,
    String? issuer,
    bool? isEncrypted,
    bool? requiresBiometric,
    bool? hasCloudBackup,
    String? cloudStoragePath,
    bool? isSynced,
    DateTime? syncedAt,
    String? serverDocumentId,
    String? status,
  }) {
    final model = DocumentModel();
    model.id = id;
    model.documentId = documentId ?? this.documentId;
    model.title = title ?? this.title;
    model.documentType = documentType ?? this.documentType;
    model.description = description ?? this.description;
    model.createdAt = createdAt ?? this.createdAt;
    model.updatedAt = updatedAt ?? this.updatedAt;
    model.filePath = filePath ?? this.filePath;
    model.mimeType = mimeType ?? this.mimeType;
    model.fileSize = fileSize ?? this.fileSize;
    model.fileHash = fileHash ?? this.fileHash;
    model.documentNumber = documentNumber ?? this.documentNumber;
    model.issuedDate = issuedDate ?? this.issuedDate;
    model.expiryDate = expiryDate ?? this.expiryDate;
    model.issuer = issuer ?? this.issuer;
    model.isEncrypted = isEncrypted ?? this.isEncrypted;
    model.requiresBiometric = requiresBiometric ?? this.requiresBiometric;
    model.hasCloudBackup = hasCloudBackup ?? this.hasCloudBackup;
    model.cloudStoragePath = cloudStoragePath ?? this.cloudStoragePath;
    model.isSynced = isSynced ?? this.isSynced;
    model.syncedAt = syncedAt ?? this.syncedAt;
    model.serverDocumentId = serverDocumentId ?? this.serverDocumentId;
    model.status = status ?? this.status;
    return model;
  }

  // Helper: DocumentType enum → String (PUBLIC for repository use)
  static String documentTypeToString(DocumentType type) {
    switch (type) {
      case DocumentType.aadhaar:
        return 'aadhaar';
      case DocumentType.pan:
        return 'pan';
      case DocumentType.passport:
        return 'passport';
      case DocumentType.drivingLicense:
        return 'driving_license';
      case DocumentType.voterId:
        return 'voter_id';
      case DocumentType.birthCertificate:
        return 'birth_certificate';
      case DocumentType.insurancePolicy:
        return 'insurance_policy';
      case DocumentType.propertyDocument:
        return 'property_document';
      case DocumentType.bankStatement:
        return 'bank_statement';
      case DocumentType.other:
        return 'other';
    }
  }

  // Helper: String → DocumentType enum (PUBLIC for repository use)
  static DocumentType stringToDocumentType(String type) {
    switch (type) {
      case 'aadhaar':
        return DocumentType.aadhaar;
      case 'pan':
        return DocumentType.pan;
      case 'passport':
        return DocumentType.passport;
      case 'driving_license':
        return DocumentType.drivingLicense;
      case 'voter_id':
        return DocumentType.voterId;
      case 'birth_certificate':
        return DocumentType.birthCertificate;
      case 'insurance_policy':
        return DocumentType.insurancePolicy;
      case 'property_document':
        return DocumentType.propertyDocument;
      case 'bank_statement':
        return DocumentType.bankStatement;
      case 'other':
      default:
        return DocumentType.other;
    }
  }

  // Helper: DocumentStatus enum → String (PUBLIC for repository use)
  static String documentStatusToString(DocumentStatus status) {
    switch (status) {
      case DocumentStatus.active:
        return 'active';
      case DocumentStatus.archived:
        return 'archived';
      case DocumentStatus.deleted:
        return 'deleted';
    }
  }

  // Helper: String → DocumentStatus enum (PUBLIC for repository use)
  static DocumentStatus stringToDocumentStatus(String status) {
    switch (status) {
      case 'active':
        return DocumentStatus.active;
      case 'archived':
        return DocumentStatus.archived;
      case 'deleted':
        return DocumentStatus.deleted;
      default:
        return DocumentStatus.active;
    }
  }
}

