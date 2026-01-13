import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_os/core/theme/app_theme.dart';
import 'package:life_os/features/notes/domain/entities/note.dart';
import 'package:life_os/features/notes/domain/usecases/note_usecases.dart';
import 'package:life_os/features/notes/presentation/providers/note_providers.dart';

class NoteEditorScreen extends ConsumerStatefulWidget {
  final Note? note;

  const NoteEditorScreen({super.key, this.note});

  @override
  ConsumerState<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends ConsumerState<NoteEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final _tagController = TextEditingController();

  NoteType _selectedType = NoteType.text;
  final List<String> _tags = [];
  String? _voiceFilePath;
  double? _voiceDuration;

  bool get _isEditing => widget.note != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      _titleController.text = widget.note!.title;
      _contentController.text = widget.note!.content;
      _selectedType = widget.note!.type;
      _tags.addAll(widget.note!.tags);
      _voiceFilePath = widget.note!.voiceFilePath;
      _voiceDuration = widget.note!.voiceDuration;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _tagController.dispose();
    super.dispose();
  }

  void _addTag() {
    final tag = _tagController.text.trim();
    if (tag.isNotEmpty && !_tags.contains(tag)) {
      setState(() {
        _tags.add(tag);
        _tagController.clear();
      });
    }
  }

  void _removeTag(String tag) {
    setState(() {
      _tags.remove(tag);
    });
  }

  Future<void> _saveNote() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // For text notes, content is required
    if (_selectedType == NoteType.text && _contentController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter some content'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // For voice notes, voice file is required
    if (_selectedType == NoteType.voice && _voiceFilePath == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please record a voice note'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_isEditing) {
      await _updateNote();
    } else {
      await _createNote();
    }
  }

  Future<void> _createNote() async {
    final params = CreateNoteParams(
      title: _titleController.text.trim(),
      content: _contentController.text.trim(),
      type: _selectedType,
      tags: _tags,
      voiceFilePath: _voiceFilePath,
      voiceDuration: _voiceDuration,
    );

    await ref.read(noteCreationProvider.notifier).createNote(params);

    final creationState = ref.read(noteCreationProvider);

    if (!mounted) return;

    creationState.when(
      data: (_) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Note created successfully'),
            backgroundColor: AppTheme.accent,
          ),
        );
        Navigator.pop(context);
      },
      loading: () {},
      error: (error, stack) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error.toString()),
            backgroundColor: Colors.red,
          ),
        );
      },
    );
  }

  Future<void> _updateNote() async {
    final updatedNote = widget.note!.copyWith(
      title: _titleController.text.trim(),
      content: _contentController.text.trim(),
      type: _selectedType,
      tags: _tags,
      voiceFilePath: _voiceFilePath,
      voiceDuration: _voiceDuration,
    );

    final result = await ref.read(updateNoteUseCaseProvider)(updatedNote);

    if (!mounted) return;

    result.fold(
      (failure) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(failure.message),
            backgroundColor: Colors.red,
          ),
        );
      },
      (_) {
        ref.read(notesProvider.notifier).loadNotes();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Note updated successfully'),
            backgroundColor: AppTheme.accent,
          ),
        );
        Navigator.pop(context);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.surface,
        title: Text(
          _isEditing ? 'Edit Note' : 'New Note',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
        ),
        elevation: 0,
        actions: [
          TextButton(
            onPressed: _saveNote,
            child: Text(
              'Save',
              style: const TextStyle(fontSize: 14, color: AppTheme.textPrimary).copyWith(
                color: AppTheme.accent,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Note type selector
              Card(
                color: AppTheme.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Note Type',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _TypeButton(
                              label: 'Text',
                              icon: Icons.notes,
                              isSelected: _selectedType == NoteType.text,
                              onTap: () {
                                setState(() {
                                  _selectedType = NoteType.text;
                                });
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _TypeButton(
                              label: 'Voice',
                              icon: Icons.mic,
                              isSelected: _selectedType == NoteType.voice,
                              onTap: () {
                                setState(() {
                                  _selectedType = NoteType.voice;
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Title field
              Card(
                color: AppTheme.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: TextFormField(
                    controller: _titleController,
                    decoration: InputDecoration(
                      labelText: 'Title',
                      labelStyle: const TextStyle(fontSize: 14, color: AppTheme.textPrimary).copyWith(
                        color: AppTheme.textSecondary,
                      ),
                      border: InputBorder.none,
                    ),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter a title';
                      }
                      return null;
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Content field (for text notes)
              if (_selectedType == NoteType.text) ...[
                Card(
                  color: AppTheme.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: TextFormField(
                      controller: _contentController,
                      decoration: InputDecoration(
                        labelText: 'Content',
                        labelStyle: const TextStyle(fontSize: 14, color: AppTheme.textPrimary).copyWith(
                          color: AppTheme.textSecondary,
                        ),
                        border: InputBorder.none,
                      ),
                      style: const TextStyle(fontSize: 14, color: AppTheme.textPrimary),
                      maxLines: 10,
                      minLines: 5,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Voice recording (for voice notes)
              if (_selectedType == NoteType.voice) ...[
                Card(
                  color: AppTheme.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Voice Recording',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
                        ),
                        const SizedBox(height: 16),
                        if (_voiceFilePath != null) ...[
                          // Voice player placeholder
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppTheme.background,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.graphic_eq,
                                  color: AppTheme.accent,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    _voiceDuration != null
                                        ? _formatDuration(_voiceDuration!)
                                        : 'Voice recording',
                                    style: const TextStyle(fontSize: 14, color: AppTheme.textPrimary),
                                  ),
                                ),
                                IconButton(
                                  icon: Icon(
                                    Icons.delete,
                                    color: Colors.red.shade400,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _voiceFilePath = null;
                                      _voiceDuration = null;
                                    });
                                  },
                                ),
                              ],
                            ),
                          ),
                        ] else ...[
                          // Record button
                          Center(
                            child: ElevatedButton.icon(
                              onPressed: () {
                                // TODO: Implement voice recording
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Voice recording will be implemented in Phase 4',
                                    ),
                                    backgroundColor: AppTheme.accent,
                                  ),
                                );
                              },
                              icon: const Icon(Icons.mic),
                              label: const Text('Record Voice Note'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.accent,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                  vertical: 12,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Tags section
              Card(
                color: AppTheme.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Tags',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
                      ),
                      const SizedBox(height: 12),
                      // Tag input
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _tagController,
                              decoration: InputDecoration(
                                hintText: 'Add a tag',
                                hintStyle: const TextStyle(fontSize: 14, color: AppTheme.textPrimary).copyWith(
                                  color: AppTheme.textSecondary,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide(
                                    color: AppTheme.textSecondary
                                        .withOpacity(0.3),
                                  ),
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                              ),
                              style: const TextStyle(fontSize: 14, color: AppTheme.textPrimary),
                              onSubmitted: (_) => _addTag(),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            icon: const Icon(Icons.add),
                            onPressed: _addTag,
                            color: AppTheme.accent,
                          ),
                        ],
                      ),
                      // Tag chips
                      if (_tags.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _tags.map((tag) {
                            return Chip(
                              label: Text(tag),
                              labelStyle: const TextStyle(fontSize: 14, color: AppTheme.textPrimary).copyWith(
                                color: AppTheme.accent,
                                fontSize: 12,
                              ),
                              backgroundColor:
                                  AppTheme.accent.withOpacity(0.1),
                              deleteIcon: Icon(
                                Icons.close,
                                size: 16,
                                color: AppTheme.accent,
                              ),
                              onDeleted: () => _removeTag(tag),
                            );
                          }).toList(),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDuration(double seconds) {
    final minutes = seconds.toInt() ~/ 60;
    final remainingSeconds = seconds.toInt() % 60;
    return '$minutes:${remainingSeconds.toString().padLeft(2, '0')}';
  }
}

class _TypeButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _TypeButton({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.accent.withOpacity(0.1)
              : AppTheme.background,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected
                ? AppTheme.accent
                : AppTheme.textSecondary.withOpacity(0.3),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color:
                  isSelected ? AppTheme.accent : AppTheme.textSecondary,
              size: 28,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(fontSize: 14, color: AppTheme.textPrimary).copyWith(
                color: isSelected
                    ? AppTheme.accent
                    : AppTheme.textSecondary,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
