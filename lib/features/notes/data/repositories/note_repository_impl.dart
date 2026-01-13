import 'package:dartz/dartz.dart';
import 'package:isar/isar.dart';
import 'package:life_os/core/errors/failures.dart';
import 'package:life_os/features/notes/data/models/note_model.dart';
import 'package:life_os/features/notes/domain/entities/note.dart';
import 'package:life_os/features/notes/domain/repositories/note_repository.dart';

class NoteRepositoryImpl implements NoteRepository {
  final Isar isar;

  NoteRepositoryImpl({
    required this.isar,
  });

  // ============ CREATE ============

  @override
  Future<Either<Failure, Note>> createNote(Note note) async {
    try {
      final model = NoteModel.fromEntity(note);

      await isar.writeTxn(() async {
        await isar.noteModels.put(model);
      });

      return Right(note);
    } catch (e) {
      return Left(StorageFailure(message: 'Failed to create note: $e'));
    }
  }

  // ============ READ ============

  @override
  Future<Either<Failure, Note?>> getNoteById(String noteId) async {
    try {
      final model = await isar.noteModels.get(noteId.hashCode);

      if (model == null) {
        return const Right(null);
      }

      return Right(model.toEntity());
    } catch (e) {
      return Left(StorageFailure(message: 'Failed to fetch note: $e'));
    }
  }

  @override
  Future<Either<Failure, List<Note>>> getAllNotes() async {
    try {
      final models = await isar.noteModels.where().findAll();
      final notes = models.map((m) => m.toEntity()).toList();

      // Sort by updatedAt descending (most recent first)
      notes.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

      return Right(notes);
    } catch (e) {
      return Left(StorageFailure(message: 'Failed to fetch notes: $e'));
    }
  }

  @override
  Future<Either<Failure, List<Note>>> getNotesByStatus(
      NoteStatus status) async {
    try {
      final statusString = _noteStatusToString(status);
      final models = await isar.noteModels.where().findAll();

      final filtered = models
          .where((m) => m.status == statusString)
          .map((m) => m.toEntity())
          .toList();

      filtered.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

      return Right(filtered);
    } catch (e) {
      return Left(
          StorageFailure(message: 'Failed to fetch notes by status: $e'));
    }
  }

  @override
  Future<Either<Failure, List<Note>>> searchNotes(String query) async {
    try {
      final models = await isar.noteModels.where().findAll();

      final lowercaseQuery = query.toLowerCase();
      final filtered = models.where((m) {
        return m.title.toLowerCase().contains(lowercaseQuery) ||
            m.content.toLowerCase().contains(lowercaseQuery) ||
            (m.tags ?? []).any(
                (tag) => tag.toLowerCase().contains(lowercaseQuery));
      }).map((m) => m.toEntity()).toList();

      filtered.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

      return Right(filtered);
    } catch (e) {
      return Left(StorageFailure(message: 'Failed to search notes: $e'));
    }
  }

  @override
  Future<Either<Failure, List<Note>>> getNotesByTag(String tag) async {
    try {
      final models = await isar.noteModels.where().findAll();

      final filtered = models
          .where((m) => (m.tags ?? []).contains(tag))
          .map((m) => m.toEntity())
          .toList();

      filtered.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

      return Right(filtered);
    } catch (e) {
      return Left(StorageFailure(message: 'Failed to fetch notes by tag: $e'));
    }
  }

  @override
  Future<Either<Failure, List<Note>>> getNotesByType(NoteType type) async {
    try {
      final typeString = _noteTypeToString(type);
      final models = await isar.noteModels.where().findAll();

      final filtered = models
          .where((m) => m.type == typeString)
          .map((m) => m.toEntity())
          .toList();

      filtered.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

      return Right(filtered);
    } catch (e) {
      return Left(
          StorageFailure(message: 'Failed to fetch notes by type: $e'));
    }
  }

  // ============ UPDATE ============

  @override
  Future<Either<Failure, Note>> updateNote(Note note) async {
    try {
      final model = NoteModel.fromEntity(note);

      await isar.writeTxn(() async {
        await isar.noteModels.put(model);
      });

      return Right(note);
    } catch (e) {
      return Left(StorageFailure(message: 'Failed to update note: $e'));
    }
  }

  // ============ DELETE ============

  @override
  Future<Either<Failure, void>> deleteNote(String noteId) async {
    try {
      await isar.writeTxn(() async {
        await isar.noteModels.delete(noteId.hashCode);
      });

      return const Right(null);
    } catch (e) {
      return Left(StorageFailure(message: 'Failed to delete note: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> archiveNote(String noteId) async {
    try {
      final model = await isar.noteModels.get(noteId.hashCode);

      if (model == null) {
        return Left(StorageFailure(message: 'Note not found'));
      }

      final updatedModel = model.copyWith(
        status: 'archived',
        updatedAt: DateTime.now(),
      );

      await isar.writeTxn(() async {
        await isar.noteModels.put(updatedModel);
      });

      return const Right(null);
    } catch (e) {
      return Left(StorageFailure(message: 'Failed to archive note: $e'));
    }
  }

  // ============ HELPERS ============

  String _noteStatusToString(NoteStatus status) {
    switch (status) {
      case NoteStatus.active:
        return 'active';
      case NoteStatus.archived:
        return 'archived';
      case NoteStatus.deleted:
        return 'deleted';
    }
  }

  String _noteTypeToString(NoteType type) {
    switch (type) {
      case NoteType.text:
        return 'text';
      case NoteType.voice:
        return 'voice';
    }
  }
}
