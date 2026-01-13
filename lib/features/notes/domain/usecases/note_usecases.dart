import 'package:dartz/dartz.dart';
import 'package:life_os/core/errors/failures.dart';
import 'package:life_os/features/notes/domain/entities/note.dart';
import 'package:life_os/features/notes/domain/repositories/note_repository.dart';
import 'package:uuid/uuid.dart';

// ============ CREATE NOTE USE CASE ============

class CreateNoteParams {
  final String title;
  final String content;
  final NoteType type;
  final String? voiceFilePath;
  final String? transcribedText;
  final double? voiceDuration;
  final List<String> tags;
  final String? color;
  final bool isEncrypted;

  CreateNoteParams({
    required this.title,
    required this.content,
    this.type = NoteType.text,
    this.voiceFilePath,
    this.transcribedText,
    this.voiceDuration,
    this.tags = const [],
    this.color,
    this.isEncrypted = false,
  });
}

class CreateNoteUseCase {
  final NoteRepository repository;

  CreateNoteUseCase(this.repository);

  Future<Either<Failure, Note>> call(CreateNoteParams params) async {
    // Validation
    if (params.title.trim().isEmpty) {
      return Left(ValidationFailure(message: 'Title cannot be empty'));
    }

    if (params.content.trim().isEmpty && params.type == NoteType.text) {
      return Left(ValidationFailure(message: 'Content cannot be empty'));
    }

    if (params.type == NoteType.voice && params.voiceFilePath == null) {
      return Left(ValidationFailure(message: 'Voice file path required for voice notes'));
    }

    final now = DateTime.now();
    final note = Note(
      id: const Uuid().v4(),
      title: params.title.trim(),
      content: params.content.trim(),
      createdAt: now,
      updatedAt: now,
      type: params.type,
      voiceFilePath: params.voiceFilePath,
      transcribedText: params.transcribedText,
      voiceDuration: params.voiceDuration,
      tags: params.tags,
      color: params.color,
      isEncrypted: params.isEncrypted,
      status: NoteStatus.active,
    );

    return await repository.createNote(note);
  }
}

// ============ GET NOTES USE CASE ============

class GetNotesUseCase {
  final NoteRepository repository;

  GetNotesUseCase(this.repository);

  Future<Either<Failure, List<Note>>> call() async {
    return await repository.getAllNotes();
  }
}

// ============ SEARCH NOTES USE CASE ============

class SearchNotesUseCase {
  final NoteRepository repository;

  SearchNotesUseCase(this.repository);

  Future<Either<Failure, List<Note>>> call(String query) async {
    if (query.trim().isEmpty) {
      return await repository.getAllNotes();
    }
    return await repository.searchNotes(query);
  }
}

// ============ UPDATE NOTE USE CASE ============

class UpdateNoteUseCase {
  final NoteRepository repository;

  UpdateNoteUseCase(this.repository);

  Future<Either<Failure, Note>> call(Note note) async {
    if (note.title.trim().isEmpty) {
      return Left(ValidationFailure(message: 'Title cannot be empty'));
    }

    final updatedNote = note.copyWith(
      updatedAt: DateTime.now(),
    );

    return await repository.updateNote(updatedNote);
  }
}

// ============ DELETE NOTE USE CASE ============

class DeleteNoteUseCase {
  final NoteRepository repository;

  DeleteNoteUseCase(this.repository);

  Future<Either<Failure, void>> call(String noteId) async {
    return await repository.deleteNote(noteId);
  }
}

// ============ ARCHIVE NOTE USE CASE ============

class ArchiveNoteUseCase {
  final NoteRepository repository;

  ArchiveNoteUseCase(this.repository);

  Future<Either<Failure, void>> call(String noteId) async {
    return await repository.archiveNote(noteId);
  }
}

// ============ GET NOTES BY TAG USE CASE ============

class GetNotesByTagUseCase {
  final NoteRepository repository;

  GetNotesByTagUseCase(this.repository);

  Future<Either<Failure, List<Note>>> call(String tag) async {
    return await repository.getNotesByTag(tag);
  }
}
