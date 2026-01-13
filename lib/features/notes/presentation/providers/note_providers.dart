import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_os/core/providers/isar_provider.dart';
import 'package:life_os/features/notes/data/repositories/note_repository_impl.dart';
import 'package:life_os/features/notes/domain/entities/note.dart';
import 'package:life_os/features/notes/domain/repositories/note_repository.dart';
import 'package:life_os/features/notes/domain/usecases/note_usecases.dart';

// ============ REPOSITORY PROVIDERS ============

final noteRepositoryProvider = Provider<NoteRepository>((ref) {
  final isar = ref.watch(isarProvider);
  return NoteRepositoryImpl(isar: isar);
});

// ============ USE CASE PROVIDERS ============

final createNoteUseCaseProvider = Provider((ref) {
  final repository = ref.watch(noteRepositoryProvider);
  return CreateNoteUseCase(repository);
});

final getNotesUseCaseProvider = Provider((ref) {
  final repository = ref.watch(noteRepositoryProvider);
  return GetNotesUseCase(repository);
});

final searchNotesUseCaseProvider = Provider((ref) {
  final repository = ref.watch(noteRepositoryProvider);
  return SearchNotesUseCase(repository);
});

final updateNoteUseCaseProvider = Provider((ref) {
  final repository = ref.watch(noteRepositoryProvider);
  return UpdateNoteUseCase(repository);
});

final deleteNoteUseCaseProvider = Provider((ref) {
  final repository = ref.watch(noteRepositoryProvider);
  return DeleteNoteUseCase(repository);
});

final archiveNoteUseCaseProvider = Provider((ref) {
  final repository = ref.watch(noteRepositoryProvider);
  return ArchiveNoteUseCase(repository);
});

final getNotesByTagUseCaseProvider = Provider((ref) {
  final repository = ref.watch(noteRepositoryProvider);
  return GetNotesByTagUseCase(repository);
});

// ============ STATE NOTIFIERS ============

class NotesNotifier extends StateNotifier<AsyncValue<List<Note>>> {
  final GetNotesUseCase getNotesUseCase;
  final DeleteNoteUseCase deleteNoteUseCase;
  final ArchiveNoteUseCase archiveNoteUseCase;

  NotesNotifier({
    required this.getNotesUseCase,
    required this.deleteNoteUseCase,
    required this.archiveNoteUseCase,
  }) : super(const AsyncValue.loading()) {
    loadNotes();
  }

  Future<void> loadNotes() async {
    state = const AsyncValue.loading();

    final result = await getNotesUseCase();

    result.fold(
      (failure) {
        state = AsyncValue.error(failure.message, StackTrace.current);
      },
      (notes) {
        state = AsyncValue.data(notes);
      },
    );
  }

  Future<void> deleteNote(String noteId) async {
    final result = await deleteNoteUseCase(noteId);

    result.fold(
      (failure) {
        // Handle error but don't update state
      },
      (_) {
        // Reload notes after deletion
        loadNotes();
      },
    );
  }

  Future<void> archiveNote(String noteId) async {
    final result = await archiveNoteUseCase(noteId);

    result.fold(
      (failure) {
        // Handle error
      },
      (_) {
        // Reload notes after archiving
        loadNotes();
      },
    );
  }
}

final notesProvider =
    StateNotifierProvider<NotesNotifier, AsyncValue<List<Note>>>((ref) {
  return NotesNotifier(
    getNotesUseCase: ref.watch(getNotesUseCaseProvider),
    deleteNoteUseCase: ref.watch(deleteNoteUseCaseProvider),
    archiveNoteUseCase: ref.watch(archiveNoteUseCaseProvider),
  );
});

// ============ NOTE CREATION STATE ============

class NoteCreationNotifier extends StateNotifier<AsyncValue<void>> {
  final Ref ref;
  final CreateNoteUseCase createNoteUseCase;

  NoteCreationNotifier({
    required this.ref,
    required this.createNoteUseCase,
  }) : super(const AsyncValue.data(null));

  Future<void> createNote(CreateNoteParams params) async {
    state = const AsyncValue.loading();

    final result = await createNoteUseCase(params);

    result.fold(
      (failure) {
        state = AsyncValue.error(failure.message, StackTrace.current);
      },
      (note) {
        state = const AsyncValue.data(null);
        // Reload notes after creation
        ref.read(notesProvider.notifier).loadNotes();
      },
    );
  }
}

final noteCreationProvider =
    StateNotifierProvider<NoteCreationNotifier, AsyncValue<void>>((ref) {
  return NoteCreationNotifier(
    ref: ref,
    createNoteUseCase: ref.watch(createNoteUseCaseProvider),
  );
});

// ============ SEARCH STATE ============

class NoteSearchNotifier extends StateNotifier<AsyncValue<List<Note>>> {
  final SearchNotesUseCase searchNotesUseCase;

  NoteSearchNotifier({
    required this.searchNotesUseCase,
  }) : super(const AsyncValue.data([]));

  Future<void> search(String query) async {
    state = const AsyncValue.loading();

    final result = await searchNotesUseCase(query);

    result.fold(
      (failure) {
        state = AsyncValue.error(failure.message, StackTrace.current);
      },
      (notes) {
        state = AsyncValue.data(notes);
      },
    );
  }

  void clear() {
    state = const AsyncValue.data([]);
  }
}

final noteSearchProvider =
    StateNotifierProvider<NoteSearchNotifier, AsyncValue<List<Note>>>((ref) {
  return NoteSearchNotifier(
    searchNotesUseCase: ref.watch(searchNotesUseCaseProvider),
  );
});

// ============ FILTER STATE ============

class NoteFilterNotifier extends StateNotifier<NoteFilterState> {
  NoteFilterNotifier()
      : super(NoteFilterState(
          status: NoteStatus.active,
          type: null,
          selectedTag: null,
        ));

  void setStatus(NoteStatus status) {
    state = state.copyWith(status: status);
  }

  void setType(NoteType? type) {
    state = state.copyWith(type: type);
  }

  void setTag(String? tag) {
    state = state.copyWith(selectedTag: tag);
  }

  void reset() {
    state = NoteFilterState(
      status: NoteStatus.active,
      type: null,
      selectedTag: null,
    );
  }
}

class NoteFilterState {
  final NoteStatus status;
  final NoteType? type;
  final String? selectedTag;

  NoteFilterState({
    required this.status,
    this.type,
    this.selectedTag,
  });

  NoteFilterState copyWith({
    NoteStatus? status,
    NoteType? type,
    String? selectedTag,
  }) {
    return NoteFilterState(
      status: status ?? this.status,
      type: type,
      selectedTag: selectedTag,
    );
  }
}

final noteFilterProvider =
    StateNotifierProvider<NoteFilterNotifier, NoteFilterState>((ref) {
  return NoteFilterNotifier();
});

// ============ FILTERED NOTES PROVIDER ============

final filteredNotesProvider = Provider<AsyncValue<List<Note>>>((ref) {
  final notes = ref.watch(notesProvider);
  final filter = ref.watch(noteFilterProvider);

  return notes.whenData((noteList) {
    var filtered = noteList.where((note) => note.status == filter.status);

    if (filter.type != null) {
      filtered = filtered.where((note) => note.type == filter.type);
    }

    if (filter.selectedTag != null) {
      filtered =
          filtered.where((note) => note.tags.contains(filter.selectedTag));
    }

    return filtered.toList();
  });
});
