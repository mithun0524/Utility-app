import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_os/core/providers/isar_provider.dart';
import 'package:life_os/features/vault/data/repositories/document_repository_impl.dart';
import 'package:life_os/features/vault/domain/entities/document.dart';
import 'package:life_os/features/vault/domain/repositories/document_repository.dart';
import 'package:life_os/features/vault/domain/usecases/document_usecases.dart';

// ===========================
// REPOSITORY PROVIDER
// ===========================

final documentRepositoryProvider = Provider<DocumentRepository>((ref) {
  final isar = ref.watch(isarProvider);
  return DocumentRepositoryImpl(isar: isar);
});

// ===========================
// USE CASE PROVIDERS
// ===========================

final createDocumentUseCaseProvider = Provider<CreateDocumentUseCase>((ref) {
  final repository = ref.watch(documentRepositoryProvider);
  return CreateDocumentUseCase(repository);
});

final getDocumentsUseCaseProvider = Provider<GetDocumentsUseCase>((ref) {
  final repository = ref.watch(documentRepositoryProvider);
  return GetDocumentsUseCase(repository);
});

final getDocumentsByTypeUseCaseProvider = Provider<GetDocumentsByTypeUseCase>((ref) {
  final repository = ref.watch(documentRepositoryProvider);
  return GetDocumentsByTypeUseCase(repository);
});

final getExpiringDocumentsUseCaseProvider = Provider<GetExpiringDocumentsUseCase>((ref) {
  final repository = ref.watch(documentRepositoryProvider);
  return GetExpiringDocumentsUseCase(repository);
});

final searchDocumentsUseCaseProvider = Provider<SearchDocumentsUseCase>((ref) {
  final repository = ref.watch(documentRepositoryProvider);
  return SearchDocumentsUseCase(repository);
});

final updateDocumentUseCaseProvider = Provider<UpdateDocumentUseCase>((ref) {
  final repository = ref.watch(documentRepositoryProvider);
  return UpdateDocumentUseCase(repository);
});

final deleteDocumentUseCaseProvider = Provider<DeleteDocumentUseCase>((ref) {
  final repository = ref.watch(documentRepositoryProvider);
  return DeleteDocumentUseCase(repository);
});

final archiveDocumentUseCaseProvider = Provider<ArchiveDocumentUseCase>((ref) {
  final repository = ref.watch(documentRepositoryProvider);
  return ArchiveDocumentUseCase(repository);
});

final restoreDocumentUseCaseProvider = Provider<RestoreDocumentUseCase>((ref) {
  final repository = ref.watch(documentRepositoryProvider);
  return RestoreDocumentUseCase(repository);
});

final verifyBiometricUseCaseProvider = Provider<VerifyBiometricUseCase>((ref) {
  final repository = ref.watch(documentRepositoryProvider);
  return VerifyBiometricUseCase(repository);
});

final toggleBiometricLockUseCaseProvider = Provider<ToggleBiometricLockUseCase>((ref) {
  final repository = ref.watch(documentRepositoryProvider);
  return ToggleBiometricLockUseCase(repository);
});

final enableCloudBackupUseCaseProvider = Provider<EnableCloudBackupUseCase>((ref) {
  final repository = ref.watch(documentRepositoryProvider);
  return EnableCloudBackupUseCase(repository);
});

final disableCloudBackupUseCaseProvider = Provider<DisableCloudBackupUseCase>((ref) {
  final repository = ref.watch(documentRepositoryProvider);
  return DisableCloudBackupUseCase(repository);
});

// ===========================
// STATE NOTIFIERS
// ===========================

/// Manages the list of all documents
class DocumentsNotifier extends StateNotifier<AsyncValue<List<Document>>> {
  final GetDocumentsUseCase _getDocumentsUseCase;

  DocumentsNotifier(this._getDocumentsUseCase) : super(const AsyncValue.loading()) {
    loadDocuments();
  }

  Future<void> loadDocuments() async {
    state = const AsyncValue.loading();
    final result = await _getDocumentsUseCase.call();

    result.fold(
      (failure) => state = AsyncValue.error(failure.message, StackTrace.current),
      (documents) => state = AsyncValue.data(documents),
    );
  }

  void refresh() => loadDocuments();
}

final documentsNotifierProvider = StateNotifierProvider<DocumentsNotifier, AsyncValue<List<Document>>>((ref) {
  final getDocumentsUseCase = ref.watch(getDocumentsUseCaseProvider);
  return DocumentsNotifier(getDocumentsUseCase);
});

/// Manages expiring documents
class ExpiringDocumentsNotifier extends StateNotifier<AsyncValue<List<Document>>> {
  final GetExpiringDocumentsUseCase _getExpiringDocumentsUseCase;

  ExpiringDocumentsNotifier(this._getExpiringDocumentsUseCase) : super(const AsyncValue.loading()) {
    loadExpiringDocuments();
  }

  Future<void> loadExpiringDocuments({int daysThreshold = 30}) async {
    state = const AsyncValue.loading();
    final result = await _getExpiringDocumentsUseCase.call(daysThreshold: daysThreshold);

    result.fold(
      (failure) => state = AsyncValue.error(failure.message, StackTrace.current),
      (documents) => state = AsyncValue.data(documents),
    );
  }

  void refresh() => loadExpiringDocuments();
}

final expiringDocumentsNotifierProvider = StateNotifierProvider<ExpiringDocumentsNotifier, AsyncValue<List<Document>>>((ref) {
  final getExpiringDocumentsUseCase = ref.watch(getExpiringDocumentsUseCaseProvider);
  return ExpiringDocumentsNotifier(getExpiringDocumentsUseCase);
});

/// Manages document search
class DocumentSearchNotifier extends StateNotifier<AsyncValue<List<Document>>> {
  final SearchDocumentsUseCase _searchDocumentsUseCase;
  String _currentQuery = '';

  DocumentSearchNotifier(this._searchDocumentsUseCase) : super(const AsyncValue.data([]));

  Future<void> search(String query) async {
    _currentQuery = query;

    if (query.trim().isEmpty) {
      state = const AsyncValue.data([]);
      return;
    }

    state = const AsyncValue.loading();
    final result = await _searchDocumentsUseCase.call(query);

    result.fold(
      (failure) => state = AsyncValue.error(failure.message, StackTrace.current),
      (documents) => state = AsyncValue.data(documents),
    );
  }

  void clearSearch() {
    _currentQuery = '';
    state = const AsyncValue.data([]);
  }

  String get currentQuery => _currentQuery;
}

final documentSearchNotifierProvider = StateNotifierProvider<DocumentSearchNotifier, AsyncValue<List<Document>>>((ref) {
  final searchDocumentsUseCase = ref.watch(searchDocumentsUseCaseProvider);
  return DocumentSearchNotifier(searchDocumentsUseCase);
});

/// Manages document creation/update state
class DocumentFormNotifier extends StateNotifier<AsyncValue<void>> {
  final CreateDocumentUseCase _createDocumentUseCase;
  final UpdateDocumentUseCase _updateDocumentUseCase;

  DocumentFormNotifier(this._createDocumentUseCase, this._updateDocumentUseCase)
      : super(const AsyncValue.data(null));

  Future<bool> createDocument(CreateDocumentParams params) async {
    state = const AsyncValue.loading();
    final result = await _createDocumentUseCase.call(params);

    return result.fold(
      (failure) {
        state = AsyncValue.error(failure.message, StackTrace.current);
        return false;
      },
      (_) {
        state = const AsyncValue.data(null);
        return true;
      },
    );
  }

  Future<bool> updateDocument(Document document) async {
    state = const AsyncValue.loading();
    final result = await _updateDocumentUseCase.call(document);

    return result.fold(
      (failure) {
        state = AsyncValue.error(failure.message, StackTrace.current);
        return false;
      },
      (_) {
        state = const AsyncValue.data(null);
        return true;
      },
    );
  }
}

final documentFormNotifierProvider = StateNotifierProvider<DocumentFormNotifier, AsyncValue<void>>((ref) {
  final createDocumentUseCase = ref.watch(createDocumentUseCaseProvider);
  final updateDocumentUseCase = ref.watch(updateDocumentUseCaseProvider);
  return DocumentFormNotifier(createDocumentUseCase, updateDocumentUseCase);
});

// ===========================
// FILTER PROVIDERS
// ===========================

/// Document filter state
class DocumentFilterState {
  final DocumentType? typeFilter;
  final bool showExpiring;

  const DocumentFilterState({
    this.typeFilter,
    this.showExpiring = false,
  });

  DocumentFilterState copyWith({
    DocumentType? typeFilter,
    bool? showExpiring,
    bool clearType = false,
  }) {
    return DocumentFilterState(
      typeFilter: clearType ? null : (typeFilter ?? this.typeFilter),
      showExpiring: showExpiring ?? this.showExpiring,
    );
  }
}

class DocumentFilterNotifier extends StateNotifier<DocumentFilterState> {
  DocumentFilterNotifier() : super(const DocumentFilterState());

  void setTypeFilter(DocumentType? type) {
    state = state.copyWith(typeFilter: type, clearType: type == null);
  }

  void toggleShowExpiring() {
    state = state.copyWith(showExpiring: !state.showExpiring);
  }

  void clearFilters() {
    state = const DocumentFilterState();
  }
}

final documentFilterNotifierProvider = StateNotifierProvider<DocumentFilterNotifier, DocumentFilterState>((ref) {
  return DocumentFilterNotifier();
});

/// Filtered documents based on current filters
final filteredDocumentsProvider = Provider<AsyncValue<List<Document>>>((ref) {
  final documentsAsync = ref.watch(documentsNotifierProvider);
  final expiringAsync = ref.watch(expiringDocumentsNotifierProvider);
  final filters = ref.watch(documentFilterNotifierProvider);

  if (filters.showExpiring) {
    return expiringAsync;
  }

  return documentsAsync.whenData((documents) {
    if (filters.typeFilter == null) {
      return documents;
    }

    return documents.where((d) => d.type == filters.typeFilter).toList();
  });
});
