import 'package:equatable/equatable.dart';

/// Note entity representing a text or voice note
class Note extends Equatable {
  final String id;
  final String title;
  final String content;
  final DateTime createdAt;
  final DateTime updatedAt;
  final NoteType type;
  final String? voiceFilePath;
  final String? transcribedText;
  final double? voiceDuration;
  final List<String> tags;
  final String? color;
  final bool isEncrypted;
  final NoteStatus status;

  const Note({
    required this.id,
    required this.title,
    required this.content,
    required this.createdAt,
    required this.updatedAt,
    required this.type,
    this.voiceFilePath,
    this.transcribedText,
    this.voiceDuration,
    required this.tags,
    this.color,
    this.isEncrypted = false,
    this.status = NoteStatus.active,
  });

  @override
  List<Object?> get props => [
        id,
        title,
        content,
        createdAt,
        updatedAt,
        type,
        voiceFilePath,
        transcribedText,
        voiceDuration,
        tags,
        color,
        isEncrypted,
        status,
      ];

  Note copyWith({
    String? id,
    String? title,
    String? content,
    DateTime? createdAt,
    DateTime? updatedAt,
    NoteType? type,
    String? voiceFilePath,
    String? transcribedText,
    double? voiceDuration,
    List<String>? tags,
    String? color,
    bool? isEncrypted,
    NoteStatus? status,
  }) {
    return Note(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      type: type ?? this.type,
      voiceFilePath: voiceFilePath ?? this.voiceFilePath,
      transcribedText: transcribedText ?? this.transcribedText,
      voiceDuration: voiceDuration ?? this.voiceDuration,
      tags: tags ?? this.tags,
      color: color ?? this.color,
      isEncrypted: isEncrypted ?? this.isEncrypted,
      status: status ?? this.status,
    );
  }
}

/// Note type enum
enum NoteType {
  text,
  voice,
}

/// Note status enum
enum NoteStatus {
  active,
  archived,
  deleted,
}
