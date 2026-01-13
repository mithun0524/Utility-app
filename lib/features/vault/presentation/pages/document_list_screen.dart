import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:life_os/core/theme/app_theme.dart';
import 'package:life_os/features/vault/domain/entities/document.dart';
import 'package:life_os/features/vault/presentation/pages/document_viewer_screen.dart';
import 'package:life_os/features/vault/presentation/providers/document_providers.dart';

class DocumentListScreen extends ConsumerStatefulWidget {
  const DocumentListScreen({super.key});

  @override
  ConsumerState<DocumentListScreen> createState() => _DocumentListScreenState();
}

class _DocumentListScreenState extends ConsumerState<DocumentListScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    if (query.isEmpty) {
      ref.read(documentSearchNotifierProvider.notifier).clearSearch();
      setState(() {
        _isSearching = false;
      });
    } else {
      ref.read(documentSearchNotifierProvider.notifier).search(query);
      setState(() {
        _isSearching = true;
      });
    }
  }

  Future<void> _archiveDocument(String id) async {
    final archiveUseCase = ref.read(archiveDocumentUseCaseProvider);
    final result = await archiveUseCase.call(id);

    result.fold(
      (failure) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(failure.message), backgroundColor: Colors.red),
        );
      },
      (_) {
        ref.read(documentsNotifierProvider.notifier).refresh();
        ref.read(expiringDocumentsNotifierProvider.notifier).refresh();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Document archived'), backgroundColor: Colors.grey),
        );
      },
    );
  }

  Future<void> _deleteDocument(String id) async {
    final deleteUseCase = ref.read(deleteDocumentUseCaseProvider);
    final result = await deleteUseCase.call(id);

    result.fold(
      (failure) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(failure.message), backgroundColor: Colors.red),
        );
      },
      (_) {
        ref.read(documentsNotifierProvider.notifier).refresh();
        ref.read(expiringDocumentsNotifierProvider.notifier).refresh();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Document deleted')),
        );
      },
    );
  }

  IconData _getDocumentTypeIcon(DocumentType type) {
    switch (type) {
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

  String _getDocumentTypeLabel(DocumentType type) {
    switch (type) {
      case DocumentType.aadhaar:
        return 'Aadhaar';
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
        return 'Insurance';
      case DocumentType.propertyDocument:
        return 'Property';
      case DocumentType.bankStatement:
        return 'Bank Statement';
      case DocumentType.other:
        return 'Other';
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredDocuments = ref.watch(filteredDocumentsProvider);
    final expiringDocuments = ref.watch(expiringDocumentsNotifierProvider);
    final searchResults = ref.watch(documentSearchNotifierProvider);
    final filters = ref.watch(documentFilterNotifierProvider);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.surface,
        elevation: 0,
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                style: const TextStyle(color: AppTheme.textPrimary),
                decoration: const InputDecoration(
                  hintText: 'Search documents...',
                  hintStyle: TextStyle(color: AppTheme.textSecondary),
                  border: InputBorder.none,
                ),
                onChanged: _onSearchChanged,
              )
            : const Text(
                'Secure Vault',
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
        actions: [
          IconButton(
            icon: Icon(_isSearching ? Icons.close : Icons.search),
            color: AppTheme.textPrimary,
            onPressed: () {
              setState(() {
                _isSearching = !_isSearching;
                if (!_isSearching) {
                  _searchController.clear();
                  ref.read(documentSearchNotifierProvider.notifier).clearSearch();
                }
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter chips
          if (!_isSearching) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: AppTheme.surface,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _FilterChip(
                      label: 'Expiring Soon',
                      icon: Icons.warning_amber,
                      isSelected: filters.showExpiring,
                      onTap: () {
                        ref.read(documentFilterNotifierProvider.notifier).toggleShowExpiring();
                      },
                    ),
                    const SizedBox(width: 8),
                    Container(width: 1, height: 24, color: AppTheme.textSecondary),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: 'Aadhaar',
                      isSelected: filters.typeFilter == DocumentType.aadhaar,
                      onTap: () {
                        ref.read(documentFilterNotifierProvider.notifier).setTypeFilter(
                          filters.typeFilter == DocumentType.aadhaar ? null : DocumentType.aadhaar,
                        );
                      },
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: 'PAN',
                      isSelected: filters.typeFilter == DocumentType.pan,
                      onTap: () {
                        ref.read(documentFilterNotifierProvider.notifier).setTypeFilter(
                          filters.typeFilter == DocumentType.pan ? null : DocumentType.pan,
                        );
                      },
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: 'Passport',
                      isSelected: filters.typeFilter == DocumentType.passport,
                      onTap: () {
                        ref.read(documentFilterNotifierProvider.notifier).setTypeFilter(
                          filters.typeFilter == DocumentType.passport ? null : DocumentType.passport,
                        );
                      },
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: 'License',
                      isSelected: filters.typeFilter == DocumentType.drivingLicense,
                      onTap: () {
                        ref.read(documentFilterNotifierProvider.notifier).setTypeFilter(
                          filters.typeFilter == DocumentType.drivingLicense ? null : DocumentType.drivingLicense,
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],

          // Documents list
          Expanded(
            child: _isSearching
                ? _SearchResultsView(
                    searchResults: searchResults,
                    onArchive: _archiveDocument,
                    onDelete: _deleteDocument,
                    getTypeIcon: _getDocumentTypeIcon,
                    getTypeLabel: _getDocumentTypeLabel,
                  )
                : filters.showExpiring
                    ? _ExpiringDocumentsView(
                        documents: expiringDocuments,
                        onArchive: _archiveDocument,
                        onDelete: _deleteDocument,
                        getTypeIcon: _getDocumentTypeIcon,
                        getTypeLabel: _getDocumentTypeLabel,
                      )
                    : _DocumentsGridView(
                        documents: filteredDocuments,
                        onArchive: _archiveDocument,
                        onDelete: _deleteDocument,
                        getTypeIcon: _getDocumentTypeIcon,
                        getTypeLabel: _getDocumentTypeLabel,
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('File upload coming in Phase 5!'),
              backgroundColor: Colors.orange,
            ),
          );
        },
        backgroundColor: AppTheme.accent,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}

// ===========================
// FILTER CHIP
// ===========================

class _FilterChip extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.accent : AppTheme.background,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppTheme.accent : AppTheme.textSecondary,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 16, color: isSelected ? Colors.white : AppTheme.textPrimary),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : AppTheme.textPrimary,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ===========================
// DOCUMENTS GRID VIEW
// ===========================

class _DocumentsGridView extends StatelessWidget {
  final AsyncValue<List<Document>> documents;
  final Future<void> Function(String) onArchive;
  final Future<void> Function(String) onDelete;
  final IconData Function(DocumentType) getTypeIcon;
  final String Function(DocumentType) getTypeLabel;

  const _DocumentsGridView({
    required this.documents,
    required this.onArchive,
    required this.onDelete,
    required this.getTypeIcon,
    required this.getTypeLabel,
  });

  @override
  Widget build(BuildContext context) {
    return documents.when(
      data: (docs) {
        if (docs.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.folder_open, size: 64, color: AppTheme.textSecondary),
                SizedBox(height: 16),
                Text(
                  'No documents yet',
                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 16),
                ),
                SizedBox(height: 8),
                Text(
                  'Tap + to add your first document',
                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 14),
                ),
              ],
            ),
          );
        }
        return GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.85,
          ),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final doc = docs[index];
            return _DocumentCard(
              document: doc,
              onArchive: () => onArchive(doc.id),
              onDelete: () => onDelete(doc.id),
              icon: getTypeIcon(doc.type),
              typeLabel: getTypeLabel(doc.type),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(
        child: Text(
          'Error: $e',
          style: const TextStyle(color: Colors.red),
        ),
      ),
    );
  }
}

// ===========================
// EXPIRING DOCUMENTS VIEW
// ===========================

class _ExpiringDocumentsView extends StatelessWidget {
  final AsyncValue<List<Document>> documents;
  final Future<void> Function(String) onArchive;
  final Future<void> Function(String) onDelete;
  final IconData Function(DocumentType) getTypeIcon;
  final String Function(DocumentType) getTypeLabel;

  const _ExpiringDocumentsView({
    required this.documents,
    required this.onArchive,
    required this.onDelete,
    required this.getTypeIcon,
    required this.getTypeLabel,
  });

  @override
  Widget build(BuildContext context) {
    return documents.when(
      data: (docs) {
        if (docs.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.check_circle, size: 64, color: Colors.green),
                SizedBox(height: 16),
                Text(
                  'No expiring documents',
                  style: TextStyle(color: AppTheme.textPrimary, fontSize: 16),
                ),
                SizedBox(height: 8),
                Text(
                  'All your documents are up to date!',
                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 14),
                ),
              ],
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final doc = docs[index];
            return _ExpiringDocumentCard(
              document: doc,
              onArchive: () => onArchive(doc.id),
              onDelete: () => onDelete(doc.id),
              icon: getTypeIcon(doc.type),
              typeLabel: getTypeLabel(doc.type),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(
        child: Text(
          'Error: $e',
          style: const TextStyle(color: Colors.red),
        ),
      ),
    );
  }
}

// ===========================
// SEARCH RESULTS VIEW
// ===========================

class _SearchResultsView extends StatelessWidget {
  final AsyncValue<List<Document>> searchResults;
  final Future<void> Function(String) onArchive;
  final Future<void> Function(String) onDelete;
  final IconData Function(DocumentType) getTypeIcon;
  final String Function(DocumentType) getTypeLabel;

  const _SearchResultsView({
    required this.searchResults,
    required this.onArchive,
    required this.onDelete,
    required this.getTypeIcon,
    required this.getTypeLabel,
  });

  @override
  Widget build(BuildContext context) {
    return searchResults.when(
      data: (docs) {
        if (docs.isEmpty) {
          return const Center(
            child: Text(
              'No documents found',
              style: TextStyle(color: AppTheme.textSecondary),
            ),
          );
        }
        return GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.85,
          ),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final doc = docs[index];
            return _DocumentCard(
              document: doc,
              onArchive: () => onArchive(doc.id),
              onDelete: () => onDelete(doc.id),
              icon: getTypeIcon(doc.type),
              typeLabel: getTypeLabel(doc.type),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(
        child: Text(
          'Error: $e',
          style: const TextStyle(color: Colors.red),
        ),
      ),
    );
  }
}

// ===========================
// DOCUMENT CARD
// ===========================

class _DocumentCard extends StatelessWidget {
  final Document document;
  final VoidCallback onArchive;
  final VoidCallback onDelete;
  final IconData icon;
  final String typeLabel;

  const _DocumentCard({
    required this.document,
    required this.onArchive,
    required this.onDelete,
    required this.icon,
    required this.typeLabel,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DocumentViewerScreen(document: document),
          ),
        );
      },
      child: Card(
        color: AppTheme.surface,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Document icon
            Container(
              height: 100,
              decoration: const BoxDecoration(
                color: AppTheme.background,
                borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
              ),
              child: Center(
                child: Icon(icon, size: 48, color: AppTheme.accent),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      typeLabel,
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      document.title,
                      style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Spacer(),
                    if (document.isEncrypted)
                      const Row(
                        children: [
                          Icon(Icons.lock, size: 12, color: Colors.green),
                          SizedBox(width: 4),
                          Text(
                            'Encrypted',
                            style: TextStyle(color: Colors.green, fontSize: 10),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
            // Actions
            ButtonBar(
              buttonPadding: EdgeInsets.zero,
              children: [
                IconButton(
                  icon: const Icon(Icons.archive, size: 18),
                  color: AppTheme.textSecondary,
                  onPressed: onArchive,
                ),
                IconButton(
                  icon: const Icon(Icons.delete, size: 18),
                  color: Colors.red,
                  onPressed: onDelete,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ===========================
// EXPIRING DOCUMENT CARD
// ===========================

class _ExpiringDocumentCard extends StatelessWidget {
  final Document document;
  final VoidCallback onArchive;
  final VoidCallback onDelete;
  final IconData icon;
  final String typeLabel;

  const _ExpiringDocumentCard({
    required this.document,
    required this.onArchive,
    required this.onDelete,
    required this.icon,
    required this.typeLabel,
  });

  int _daysUntilExpiry() {
    if (document.expiryDate == null) return 0;
    return document.expiryDate!.difference(DateTime.now()).inDays;
  }

  @override
  Widget build(BuildContext context) {
    final daysLeft = _daysUntilExpiry();

    return Card(
      color: AppTheme.surface,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, color: Colors.orange),
        title: Text(
          document.title,
          style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              typeLabel,
              style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
            ),
            const SizedBox(height: 4),
            Text(
              'Expires: ${DateFormat('MMM d, y').format(document.expiryDate!)} ($daysLeft days left)',
              style: const TextStyle(color: Colors.orange, fontSize: 12),
            ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert, color: AppTheme.textSecondary),
          onSelected: (value) {
            if (value == 'archive') onArchive();
            if (value == 'delete') onDelete();
          },
          itemBuilder: (context) => [
            const PopupMenuItem(value: 'archive', child: Text('Archive')),
            const PopupMenuItem(value: 'delete', child: Text('Delete')),
          ],
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DocumentViewerScreen(document: document),
            ),
          );
        },
      ),
    );
  }
}
