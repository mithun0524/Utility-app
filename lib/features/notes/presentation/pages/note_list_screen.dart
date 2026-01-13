import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_os/core/theme/app_theme.dart';
import 'package:life_os/features/notes/domain/entities/note.dart';
import 'package:life_os/features/notes/presentation/pages/note_editor_screen.dart';
import 'package:life_os/features/notes/presentation/providers/note_providers.dart';
import 'package:intl/intl.dart';

class NoteListScreen extends ConsumerStatefulWidget {
  const NoteListScreen({super.key});

  @override
  ConsumerState<NoteListScreen> createState() => _NoteListScreenState();
}

class _NoteListScreenState extends ConsumerState<NoteListScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    if (query.isEmpty) {
      ref.read(noteSearchProvider.notifier).clear();
      setState(() {
        _isSearching = false;
      });
    } else {
      ref.read(noteSearchProvider.notifier).search(query);
      setState(() {
        _isSearching = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredNotes = ref.watch(filteredNotesProvider);
    final searchResults = ref.watch(noteSearchProvider);
    final filter = ref.watch(noteFilterProvider);

    final notesToDisplay = _isSearching ? searchResults : filteredNotes;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.surface,
        title: Text(
          'Notes',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
        ),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.read(notesProvider.notifier).loadNotes();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Container(
            padding: const EdgeInsets.all(16),
            color: AppTheme.surface,
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Search notes...',
                hintStyle: const TextStyle(fontSize: 14, color: AppTheme.textPrimary).copyWith(
                  color: AppTheme.textSecondary,
                ),
                prefixIcon: Icon(
                  Icons.search,
                  color: AppTheme.textSecondary,
                ),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: Icon(
                          Icons.clear,
                          color: AppTheme.textSecondary,
                        ),
                        onPressed: () {
                          _searchController.clear();
                          _onSearchChanged('');
                        },
                      )
                    : null,
                filled: true,
                fillColor: AppTheme.background,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              style: const TextStyle(fontSize: 14, color: AppTheme.textPrimary),
            ),
          ),

          // Filter chips
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: AppTheme.surface,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _FilterChip(
                    label: 'Active',
                    isSelected: filter.status == NoteStatus.active,
                    onSelected: (_) {
                      ref
                          .read(noteFilterProvider.notifier)
                          .setStatus(NoteStatus.active);
                    },
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: 'Archived',
                    isSelected: filter.status == NoteStatus.archived,
                    onSelected: (_) {
                      ref
                          .read(noteFilterProvider.notifier)
                          .setStatus(NoteStatus.archived);
                    },
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: 'All Types',
                    isSelected: filter.type == null,
                    onSelected: (_) {
                      ref.read(noteFilterProvider.notifier).setType(null);
                    },
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: 'Text',
                    isSelected: filter.type == NoteType.text,
                    onSelected: (_) {
                      ref
                          .read(noteFilterProvider.notifier)
                          .setType(NoteType.text);
                    },
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: 'Voice',
                    isSelected: filter.type == NoteType.voice,
                    onSelected: (_) {
                      ref
                          .read(noteFilterProvider.notifier)
                          .setType(NoteType.voice);
                    },
                  ),
                ],
              ),
            ),
          ),

          // Notes list
          Expanded(
            child: notesToDisplay.when(
              loading: () => const Center(
                child: CircularProgressIndicator(
                  color: AppTheme.accent,
                ),
              ),
              error: (error, stack) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 48,
                        color: AppTheme.textSecondary,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Error loading notes',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        error.toString(),
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 14, color: AppTheme.textPrimary).copyWith(
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          ref.read(notesProvider.notifier).loadNotes();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.accent,
                        ),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),
              data: (notes) {
                if (notes.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            _isSearching ? Icons.search_off : Icons.note_add,
                            size: 64,
                            color: AppTheme.textSecondary,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _isSearching
                                ? 'No notes found'
                                : 'No notes yet',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _isSearching
                                ? 'Try a different search term'
                                : 'Tap the + button to create your first note',
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 14, color: AppTheme.textPrimary).copyWith(
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: notes.length,
                  itemBuilder: (context, index) {
                    final note = notes[index];
                    return _NoteCard(note: note);
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const NoteEditorScreen(),
            ),
          );
        },
        backgroundColor: AppTheme.accent,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final ValueChanged<bool> onSelected;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: onSelected,
      backgroundColor: AppTheme.background,
      selectedColor: AppTheme.accent.withOpacity(0.2),
      labelStyle: const TextStyle(fontSize: 14, color: AppTheme.textPrimary).copyWith(
        color: isSelected ? AppTheme.accent : AppTheme.textSecondary,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
      ),
      side: BorderSide(
        color: isSelected
            ? AppTheme.accent
            : AppTheme.textSecondary.withOpacity(0.3),
      ),
    );
  }
}

class _NoteCard extends ConsumerWidget {
  final Note note;

  const _NoteCard({required this.note});

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return DateFormat('h:mm a').format(date);
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return DateFormat('EEEE').format(date);
    } else {
      return DateFormat('MMM d').format(date);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      color: AppTheme.surface,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => NoteEditorScreen(note: note),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header row
              Row(
                children: [
                  // Note type icon
                  Icon(
                    note.type == NoteType.voice ? Icons.mic : Icons.notes,
                    size: 16,
                    color: AppTheme.accent,
                  ),
                  const SizedBox(width: 8),
                  // Title
                  Expanded(
                    child: Text(
                      note.title,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  // More options
                  PopupMenuButton<String>(
                    icon: Icon(
                      Icons.more_vert,
                      color: AppTheme.textSecondary,
                    ),
                    onSelected: (value) {
                      if (value == 'archive') {
                        ref.read(notesProvider.notifier).archiveNote(note.id);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              note.status == NoteStatus.active
                                  ? 'Note archived'
                                  : 'Note unarchived',
                            ),
                            backgroundColor: AppTheme.accent,
                          ),
                        );
                      } else if (value == 'delete') {
                        _showDeleteConfirmation(context, ref);
                      }
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'archive',
                        child: Row(
                          children: [
                            Icon(
                              note.status == NoteStatus.active
                                  ? Icons.archive
                                  : Icons.unarchive,
                              size: 20,
                              color: AppTheme.textSecondary,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              note.status == NoteStatus.active
                                  ? 'Archive'
                                  : 'Unarchive',
                              style: const TextStyle(fontSize: 14, color: AppTheme.textPrimary),
                            ),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(
                              Icons.delete,
                              size: 20,
                              color: Colors.red.shade400,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'Delete',
                              style: const TextStyle(fontSize: 14, color: AppTheme.textPrimary).copyWith(
                                color: Colors.red.shade400,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // Content preview
              if (note.content.isNotEmpty) ...[
                Text(
                  note.content,
                  style: const TextStyle(fontSize: 14, color: AppTheme.textPrimary).copyWith(
                    color: AppTheme.textSecondary,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),
              ],
              // Voice note info
              if (note.type == NoteType.voice && note.voiceDuration != null) ...[
                Row(
                  children: [
                    Icon(
                      Icons.graphic_eq,
                      size: 16,
                      color: AppTheme.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _formatDuration(note.voiceDuration!.toInt()),
                      style: const TextStyle(fontSize: 14, color: AppTheme.textPrimary).copyWith(
                        color: AppTheme.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
              // Tags
              if (note.tags.isNotEmpty) ...[
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: note.tags.take(3).map((tag) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.accent.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        tag,
                        style: const TextStyle(fontSize: 14, color: AppTheme.textPrimary).copyWith(
                          fontSize: 11,
                          color: AppTheme.accent,
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
              ],
              // Timestamp
              Text(
                _formatDate(note.updatedAt),
                style: const TextStyle(fontSize: 14, color: AppTheme.textPrimary).copyWith(
                  fontSize: 12,
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '$minutes:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  void _showDeleteConfirmation(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: Text(
          'Delete Note',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
        ),
        content: Text(
          'Are you sure you want to delete this note? This action cannot be undone.',
          style: const TextStyle(fontSize: 14, color: AppTheme.textPrimary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: const TextStyle(fontSize: 14, color: AppTheme.textPrimary).copyWith(
                color: AppTheme.textSecondary,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              ref.read(notesProvider.notifier).deleteNote(note.id);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Note deleted'),
                  backgroundColor: Colors.red,
                ),
              );
            },
            child: Text(
              'Delete',
              style: const TextStyle(fontSize: 14, color: AppTheme.textPrimary).copyWith(
                color: Colors.red.shade400,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
