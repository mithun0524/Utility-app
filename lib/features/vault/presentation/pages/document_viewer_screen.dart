import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:life_os/core/theme/app_theme.dart';
import 'package:life_os/features/vault/domain/entities/document.dart';
import 'package:life_os/features/vault/presentation/providers/document_providers.dart';

class DocumentViewerScreen extends ConsumerStatefulWidget {
  final Document document;

  const DocumentViewerScreen({super.key, required this.document});

  @override
  ConsumerState<DocumentViewerScreen> createState() => _DocumentViewerScreenState();
}

class _DocumentViewerScreenState extends ConsumerState<DocumentViewerScreen> {
  bool _isBiometricVerified = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.document.requiresBiometric) {
      _verifyBiometric();
    } else {
      _isBiometricVerified = true;
    }
  }

  Future<void> _verifyBiometric() async {
    setState(() {
      _isLoading = true;
    });

    final verifyUseCase = ref.read(verifyBiometricUseCaseProvider);
    final result = await verifyUseCase.call();

    result.fold(
      (failure) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(failure.message), backgroundColor: Colors.red),
        );
        Navigator.pop(context);
      },
      (verified) {
        setState(() {
          _isBiometricVerified = verified;
          _isLoading = false;
        });
        if (!verified) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Biometric verification failed'),
              backgroundColor: Colors.red,
            ),
          );
          Navigator.pop(context);
        }
      },
    );
  }

  Future<void> _toggleBiometric() async {
    final toggleUseCase = ref.read(toggleBiometricLockUseCaseProvider);
    final newState = !widget.document.requiresBiometric;
    final result = await toggleUseCase.call(widget.document.id, newState);

    result.fold(
      (failure) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(failure.message), backgroundColor: Colors.red),
        );
      },
      (_) {
        ref.read(documentsNotifierProvider.notifier).refresh();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              newState ? 'Biometric lock enabled' : 'Biometric lock disabled',
            ),
          ),
        );
        Navigator.pop(context);
      },
    );
  }

  Future<void> _toggleCloudBackup() async {
    if (widget.document.hasCloudBackup) {
      final disableUseCase = ref.read(disableCloudBackupUseCaseProvider);
      final result = await disableUseCase.call(widget.document.id);

      result.fold(
        (failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(failure.message), backgroundColor: Colors.red),
          );
        },
        (updatedDoc) {
          ref.read(documentsNotifierProvider.notifier).refresh();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Cloud backup disabled'),
              backgroundColor: Colors.orange,
            ),
          );
          Navigator.pop(context);
        },
      );
    } else {
      final enableUseCase = ref.read(enableCloudBackupUseCaseProvider);
      final result = await enableUseCase.call(widget.document.id);

      result.fold(
        (failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(failure.message), backgroundColor: Colors.red),
          );
        },
        (updatedDoc) {
          ref.read(documentsNotifierProvider.notifier).refresh();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Cloud backup enabled (upload coming in Phase 5)'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context);
        },
      );
    }
  }

  Future<void> _archiveDocument() async {
    final archiveUseCase = ref.read(archiveDocumentUseCaseProvider);
    final result = await archiveUseCase.call(widget.document.id);

    result.fold(
      (failure) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(failure.message), backgroundColor: Colors.red),
        );
      },
      (_) {
        ref.read(documentsNotifierProvider.notifier).refresh();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Document archived')),
        );
        Navigator.pop(context);
      },
    );
  }

  Future<void> _deleteDocument() async {
    final deleteUseCase = ref.read(deleteDocumentUseCaseProvider);
    final result = await deleteUseCase.call(widget.document.id);

    result.fold(
      (failure) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(failure.message), backgroundColor: Colors.red),
        );
      },
      (_) {
        ref.read(documentsNotifierProvider.notifier).refresh();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Document deleted')),
        );
        Navigator.pop(context);
      },
    );
  }

  IconData _getDocumentTypeIcon() {
    switch (widget.document.type) {
      case DocumentType.aadhaar:
        return Icons.credit_card;
      case DocumentType.pan:
        return Icons.account_balance;
      case DocumentType.passport:
        return Icons.flight;
      case DocumentType.drivingLicense:
        return Icons.directions_car;
      case DocumentType.voterId:
        return Icons.how_to_vote;
      case DocumentType.birthCertificate:
        return Icons.child_care;
      case DocumentType.insurancePolicy:
        return Icons.health_and_safety;
      case DocumentType.propertyDocument:
        return Icons.home;
      case DocumentType.bankStatement:
        return Icons.account_balance_wallet;
      case DocumentType.other:
        return Icons.description;
    }
  }

  String _getDocumentTypeLabel() {
    switch (widget.document.type) {
      case DocumentType.aadhaar:
        return 'Aadhaar Card';
      case DocumentType.pan:
        return 'PAN Card';
      case DocumentType.passport:
        return 'Passport';
      case DocumentType.drivingLicense:
        return 'Driving License';
      case DocumentType.voterId:
        return 'Voter ID';
      case DocumentType.birthCertificate:
        return 'Birth Certificate';
      case DocumentType.insurancePolicy:
        return 'Insurance Policy';
      case DocumentType.propertyDocument:
        return 'Property Document';
      case DocumentType.bankStatement:
        return 'Bank Statement';
      case DocumentType.other:
        return 'Other Document';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: AppTheme.background,
        appBar: AppBar(
          backgroundColor: AppTheme.surface,
          elevation: 0,
          title: const Text('Verifying Identity...', style: TextStyle(color: AppTheme.textPrimary)),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (!_isBiometricVerified) {
      return Scaffold(
        backgroundColor: AppTheme.background,
        appBar: AppBar(
          backgroundColor: AppTheme.surface,
          elevation: 0,
          title: const Text('Locked', style: TextStyle(color: AppTheme.textPrimary)),
        ),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.lock, size: 64, color: AppTheme.accent),
              SizedBox(height: 16),
              Text(
                'Biometric verification required',
                style: TextStyle(color: AppTheme.textPrimary, fontSize: 16),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.surface,
        elevation: 0,
        title: const Text('Document Details', style: TextStyle(color: AppTheme.textPrimary)),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: AppTheme.textPrimary),
            onSelected: (value) {
              if (value == 'archive') _archiveDocument();
              if (value == 'delete') _deleteDocument();
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'archive', child: Text('Archive')),
              const PopupMenuItem(value: 'delete', child: Text('Delete')),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Document icon header
            Center(
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(_getDocumentTypeIcon(), size: 64, color: AppTheme.accent),
              ),
            ),
            const SizedBox(height: 24),

            // Document type
            Text(
              _getDocumentTypeLabel(),
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 4),

            // Title
            Text(
              widget.document.title,
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 24,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 24),

            // Details card
            Card(
              color: AppTheme.surface,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (widget.document.documentNumber != null) ...[
                      _DetailRow(
                        label: 'Document Number',
                        value: widget.document.documentNumber!,
                      ),
                      const Divider(color: AppTheme.background),
                    ],
                    if (widget.document.issuer != null) ...[
                      _DetailRow(
                        label: 'Issued By',
                        value: widget.document.issuer!,
                      ),
                      const Divider(color: AppTheme.background),
                    ],
                    if (widget.document.issuedDate != null) ...[
                      _DetailRow(
                        label: 'Issued Date',
                        value: DateFormat('MMM d, y').format(widget.document.issuedDate!),
                      ),
                      const Divider(color: AppTheme.background),
                    ],
                    if (widget.document.expiryDate != null) ...[
                      _DetailRow(
                        label: 'Expiry Date',
                        value: DateFormat('MMM d, y').format(widget.document.expiryDate!),
                      ),
                      const Divider(color: AppTheme.background),
                    ],
                    _DetailRow(
                      label: 'Created',
                      value: DateFormat('MMM d, y').format(widget.document.createdAt),
                    ),
                    if (widget.document.description.isNotEmpty) ...[
                      const Divider(color: AppTheme.background),
                      _DetailRow(
                        label: 'Description',
                        value: widget.document.description,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Security card
            Card(
              color: AppTheme.surface,
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text('Encryption', style: TextStyle(color: AppTheme.textPrimary)),
                    subtitle: const Text('AES-256 encryption', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                    value: widget.document.isEncrypted,
                    onChanged: null, // Always encrypted
                    activeColor: Colors.green,
                  ),
                  const Divider(height: 1, color: AppTheme.background),
                  SwitchListTile(
                    title: const Text('Biometric Lock', style: TextStyle(color: AppTheme.textPrimary)),
                    subtitle: const Text('Require fingerprint/face ID', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                    value: widget.document.requiresBiometric,
                    onChanged: (value) => _toggleBiometric(),
                    activeColor: AppTheme.accent,
                  ),
                  const Divider(height: 1, color: AppTheme.background),
                  SwitchListTile(
                    title: const Text('Cloud Backup', style: TextStyle(color: AppTheme.textPrimary)),
                    subtitle: Text(
                      widget.document.hasCloudBackup ? 'Encrypted backup enabled' : 'Local storage only',
                      style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                    ),
                    value: widget.document.hasCloudBackup,
                    onChanged: (value) => _toggleCloudBackup(),
                    activeColor: Colors.blue,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // File preview placeholder
            Card(
              color: AppTheme.surface,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    const Icon(Icons.image, size: 48, color: AppTheme.textSecondary),
                    const SizedBox(height: 16),
                    const Text(
                      'File Preview',
                      style: TextStyle(color: AppTheme.textPrimary, fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Coming in Phase 5',
                      style: TextStyle(color: AppTheme.textSecondary, fontSize: 14),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('File viewer coming in Phase 5!'),
                            backgroundColor: Colors.orange,
                          ),
                        );
                      },
                      icon: const Icon(Icons.open_in_new),
                      label: const Text('Open File'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.accent,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ===========================
// DETAIL ROW
// ===========================

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(color: AppTheme.textPrimary, fontSize: 16),
          ),
        ],
      ),
    );
  }
}
