import 'package:equatable/equatable.dart';

/// Document Type Enum
enum DocumentType {
  aadhaar,
  pan,
  passport,
  drivingLicense,
  voterId,
  birthCertificate,
  insurancePolicy,
  propertyDocument,
  bankStatement,
  other,
}

/// Document Status Enum
enum DocumentStatus {
  active,
  archived,
  deleted,
}

/// Document Entity - Domain model for secure document storage
class Document extends Equatable {
  final String id;
  final String title;
  final DocumentType type;
  final String description;
  final DateTime createdAt;
  final DateTime updatedAt;

  // File metadata
  final String filePath;
  final String mimeType;
  final int fileSize;
  final String fileHash;

  // Document details
  final String? documentNumber;
  final DateTime? issuedDate;
  final DateTime? expiryDate;
  final String? issuer;

  // Security
  final bool isEncrypted;
  final bool requiresBiometric;

  // Cloud backup
  final bool hasCloudBackup;
  final String? cloudStoragePath;

  // Sync metadata
  final bool isSynced;
  final DateTime? syncedAt;
  final String? serverDocumentId;

  final DocumentStatus status;

  const Document({
    required this.id,
    required this.title,
    required this.type,
    required this.description,
    required this.createdAt,
    required this.updatedAt,
    required this.filePath,
    required this.mimeType,
    required this.fileSize,
    required this.fileHash,
    this.documentNumber,
    this.issuedDate,
    this.expiryDate,
    this.issuer,
    required this.isEncrypted,
    required this.requiresBiometric,
    required this.hasCloudBackup,
    this.cloudStoragePath,
    required this.isSynced,
    this.syncedAt,
    this.serverDocumentId,
    required this.status,
  });

  @override
  List<Object?> get props => [
        id,
        title,
        type,
        description,
        createdAt,
        updatedAt,
        filePath,
        mimeType,
        fileSize,
        fileHash,
        documentNumber,
        issuedDate,
        expiryDate,
        issuer,
        isEncrypted,
        requiresBiometric,
        hasCloudBackup,
        cloudStoragePath,
        isSynced,
        syncedAt,
        serverDocumentId,
        status,
      ];

  Document copyWith({
    String? id,
    String? title,
    DocumentType? type,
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
    DocumentStatus? status,
  }) {
    return Document(
      id: id ?? this.id,
      title: title ?? this.title,
      type: type ?? this.type,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      filePath: filePath ?? this.filePath,
      mimeType: mimeType ?? this.mimeType,
      fileSize: fileSize ?? this.fileSize,
      fileHash: fileHash ?? this.fileHash,
      documentNumber: documentNumber ?? this.documentNumber,
      issuedDate: issuedDate ?? this.issuedDate,
      expiryDate: expiryDate ?? this.expiryDate,
      issuer: issuer ?? this.issuer,
      isEncrypted: isEncrypted ?? this.isEncrypted,
      requiresBiometric: requiresBiometric ?? this.requiresBiometric,
      hasCloudBackup: hasCloudBackup ?? this.hasCloudBackup,
      cloudStoragePath: cloudStoragePath ?? this.cloudStoragePath,
      isSynced: isSynced ?? this.isSynced,
      syncedAt: syncedAt ?? this.syncedAt,
      serverDocumentId: serverDocumentId ?? this.serverDocumentId,
      status: status ?? this.status,
    );
  }
}
