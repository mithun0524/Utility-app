import 'package:isar/isar.dart';
import 'package:life_os/features/notes/domain/entities/note.dart';

part 'note_model.g.dart';

@collection
class NoteModel {
  Id id = Isar.autoIncrement;

  late String noteId; // UUID for sync
  late String title;
  late String content; // Rich text or plain text
  late DateTime createdAt;
  late DateTime updatedAt;

  // Type
  late String type; // 'text', 'voice'

  // Voice note metadata
  late String? voiceFilePath;
  late String? transcribedText;
  late double? voiceDuration; // in seconds

  // Tags & organization
  late List<String>? tags;
  late String? color; // For note color coding

  // Encryption
  late bool isEncrypted;

  // Sync metadata
  late bool isSynced;
  late DateTime? syncedAt;
  late String? serverNoteId;

  @Index()
  late String status; // 'active', 'archived', 'deleted'

  // Unnamed constructor required by Isar
  NoteModel();

  // ============ CONVERSIONS ============

  /// Convert from Entity to Model
  factory NoteModel.fromEntity(Note note) {
    final model = NoteModel();
    model.noteId = note.id;
    model.title = note.title;
    model.content = note.content;
    model.createdAt = note.createdAt;
    model.updatedAt = note.updatedAt;
    model.type = _noteTypeToString(note.type);
    model.voiceFilePath = note.voiceFilePath;
    model.transcribedText = note.transcribedText;
    model.voiceDuration = note.voiceDuration;
    model.tags = note.tags;
    model.color = note.color;
    model.isEncrypted = note.isEncrypted;
    model.status = _noteStatusToString(note.status);
    model.isSynced = false;
    model.syncedAt = null;
    model.serverNoteId = null;
    return model;
  }

  /// Convert from Model to Entity
  Note toEntity() {
    return Note(
      id: noteId,
      title: title,
      content: content,
      createdAt: createdAt,
      updatedAt: updatedAt,
      type: _stringToNoteType(type),
      voiceFilePath: voiceFilePath,
      transcribedText: transcribedText,
      voiceDuration: voiceDuration,
      tags: tags ?? [],
      color: color,
      isEncrypted: isEncrypted,
      status: _stringToNoteStatus(status),
    );
  }

  /// Convert to JSON for sync
  Map<String, dynamic> toJson() {
    return {
      'noteId': noteId,
      'title': title,
      'content': content,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'type': type,
      'voiceFilePath': voiceFilePath,
      'transcribedText': transcribedText,
      'voiceDuration': voiceDuration,
      'tags': tags,
      'color': color,
      'isEncrypted': isEncrypted,
      'status': status,
    };
  }

  /// Create copy with modifications
  NoteModel copyWith({
    String? noteId,
    String? title,
    String? content,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? type,
    String? voiceFilePath,
    String? transcribedText,
    double? voiceDuration,
    List<String>? tags,
    String? color,
    bool? isEncrypted,
    String? status,
    bool? isSynced,
    DateTime? syncedAt,
    String? serverNoteId,
  }) {
    final model = NoteModel();
    model.noteId = noteId ?? this.noteId;
    model.title = title ?? this.title;
    model.content = content ?? this.content;
    model.createdAt = createdAt ?? this.createdAt;
    model.updatedAt = updatedAt ?? this.updatedAt;
    model.type = type ?? this.type;
    model.voiceFilePath = voiceFilePath ?? this.voiceFilePath;
    model.transcribedText = transcribedText ?? this.transcribedText;
    model.voiceDuration = voiceDuration ?? this.voiceDuration;
    model.tags = tags ?? this.tags;
    model.color = color ?? this.color;
    model.isEncrypted = isEncrypted ?? this.isEncrypted;
    model.status = status ?? this.status;
    model.isSynced = isSynced ?? this.isSynced;
    model.syncedAt = syncedAt ?? this.syncedAt;
    model.serverNoteId = serverNoteId ?? this.serverNoteId;
    return model;
  }

  // ============ HELPER METHODS ============

  static String _noteTypeToString(NoteType type) {
    switch (type) {
      case NoteType.text:
        return 'text';
      case NoteType.voice:
        return 'voice';
    }
  }

  static NoteType _stringToNoteType(String type) {
    switch (type) {
      case 'text':
        return NoteType.text;
      case 'voice':
        return NoteType.voice;
      default:
        return NoteType.text;
    }
  }

  static String _noteStatusToString(NoteStatus status) {
    switch (status) {
      case NoteStatus.active:
        return 'active';
      case NoteStatus.archived:
        return 'archived';
      case NoteStatus.deleted:
        return 'deleted';
    }
  }

  static NoteStatus _stringToNoteStatus(String status) {
    switch (status) {
      case 'active':
        return NoteStatus.active;
      case 'archived':
        return NoteStatus.archived;
      case 'deleted':
        return NoteStatus.deleted;
      default:
        return NoteStatus.active;
    }
  }
}
