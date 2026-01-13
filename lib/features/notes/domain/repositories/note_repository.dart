import 'package:dartz/dartz.dart';
import 'package:life_os/core/errors/failures.dart';
import 'package:life_os/features/notes/domain/entities/note.dart';

/// Repository interface for Note operations
abstract class NoteRepository {
  // CREATE
  Future<Either<Failure, Note>> createNote(Note note);

  // READ
  Future<Either<Failure, Note?>> getNoteById(String noteId);
  Future<Either<Failure, List<Note>>> getAllNotes();
  Future<Either<Failure, List<Note>>> getNotesByStatus(NoteStatus status);
  Future<Either<Failure, List<Note>>> searchNotes(String query);
  Future<Either<Failure, List<Note>>> getNotesByTag(String tag);
  Future<Either<Failure, List<Note>>> getNotesByType(NoteType type);

  // UPDATE
  Future<Either<Failure, Note>> updateNote(Note note);

  // DELETE
  Future<Either<Failure, void>> deleteNote(String noteId);
  Future<Either<Failure, void>> archiveNote(String noteId);
}
