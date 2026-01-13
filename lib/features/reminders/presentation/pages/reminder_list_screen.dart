import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:life_os/core/theme/app_theme.dart';
import 'package:life_os/features/reminders/domain/entities/reminder.dart';
import 'package:life_os/features/reminders/presentation/pages/reminder_form_screen.dart';
import 'package:life_os/features/reminders/presentation/providers/reminder_providers.dart';

class ReminderListScreen extends ConsumerStatefulWidget {
  const ReminderListScreen({super.key});

  @override
  ConsumerState<ReminderListScreen> createState() => _ReminderListScreenState();
}

class _ReminderListScreenState extends ConsumerState<ReminderListScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    if (query.isEmpty) {
      ref.read(reminderSearchNotifierProvider.notifier).clearSearch();
      setState(() {
        _isSearching = false;
      });
    } else {
      ref.read(reminderSearchNotifierProvider.notifier).search(query);
      setState(() {
        _isSearching = true;
      });
    }
  }

  Future<void> _completeReminder(String id) async {
    final completeUseCase = ref.read(completeReminderUseCaseProvider);
    final result = await completeUseCase.call(id);

    result.fold(
      (failure) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(failure.message), backgroundColor: Colors.red),
        );
      },
      (_) {
        ref.read(remindersNotifierProvider.notifier).refresh();
        ref.read(upcomingRemindersNotifierProvider.notifier).refresh();
        ref.read(overdueRemindersNotifierProvider.notifier).refresh();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Reminder completed'), backgroundColor: Colors.green),
        );
      },
    );
  }

  Future<void> _snoozeReminder(String id, Duration duration) async {
    final snoozeUseCase = ref.read(snoozeReminderUseCaseProvider);
    final result = await snoozeUseCase.call(id, duration);

    result.fold(
      (failure) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(failure.message), backgroundColor: Colors.red),
        );
      },
      (_) {
        ref.read(remindersNotifierProvider.notifier).refresh();
        ref.read(upcomingRemindersNotifierProvider.notifier).refresh();
        ref.read(overdueRemindersNotifierProvider.notifier).refresh();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Reminder snoozed for ${_formatDuration(duration)}'),
            backgroundColor: Colors.blue,
          ),
        );
      },
    );
  }

  Future<void> _archiveReminder(String id) async {
    final archiveUseCase = ref.read(archiveReminderUseCaseProvider);
    final result = await archiveUseCase.call(id);

    result.fold(
      (failure) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(failure.message), backgroundColor: Colors.red),
        );
      },
      (_) {
        ref.read(remindersNotifierProvider.notifier).refresh();
        ref.read(upcomingRemindersNotifierProvider.notifier).refresh();
        ref.read(overdueRemindersNotifierProvider.notifier).refresh();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Reminder archived'), backgroundColor: Colors.grey),
        );
      },
    );
  }

  Future<void> _deleteReminder(String id) async {
    final deleteUseCase = ref.read(deleteReminderUseCaseProvider);
    final result = await deleteUseCase.call(id);

    result.fold(
      (failure) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(failure.message), backgroundColor: Colors.red),
        );
      },
      (_) {
        ref.read(remindersNotifierProvider.notifier).refresh();
        ref.read(upcomingRemindersNotifierProvider.notifier).refresh();
        ref.read(overdueRemindersNotifierProvider.notifier).refresh();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Reminder deleted')),
        );
      },
    );
  }

  String _formatDuration(Duration duration) {
    if (duration.inDays > 0) return '${duration.inDays}d';
    if (duration.inHours > 0) return '${duration.inHours}h';
    return '${duration.inMinutes}m';
  }

  @override
  Widget build(BuildContext context) {
    final filteredReminders = ref.watch(filteredRemindersProvider);
    final upcomingReminders = ref.watch(upcomingRemindersNotifierProvider);
    final overdueReminders = ref.watch(overdueRemindersNotifierProvider);
    final searchResults = ref.watch(reminderSearchNotifierProvider);
    final filters = ref.watch(reminderFilterNotifierProvider);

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
                  hintText: 'Search reminders...',
                  hintStyle: TextStyle(color: AppTheme.textSecondary),
                  border: InputBorder.none,
                ),
                onChanged: _onSearchChanged,
              )
            : const Text(
                'Reminders',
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
                  ref.read(reminderSearchNotifierProvider.notifier).clearSearch();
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
                    // Status filters
                    _FilterChip(
                      label: 'Active',
                      isSelected: filters.statusFilter == ReminderStatus.active,
                      onTap: () {
                        ref.read(reminderFilterNotifierProvider.notifier).setStatusFilter(
                          filters.statusFilter == ReminderStatus.active ? null : ReminderStatus.active,
                        );
                      },
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: 'Completed',
                      isSelected: filters.statusFilter == ReminderStatus.completed,
                      onTap: () {
                        ref.read(reminderFilterNotifierProvider.notifier).setStatusFilter(
                          filters.statusFilter == ReminderStatus.completed ? null : ReminderStatus.completed,
                        );
                      },
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: 'Snoozed',
                      isSelected: filters.statusFilter == ReminderStatus.snoozed,
                      onTap: () {
                        ref.read(reminderFilterNotifierProvider.notifier).setStatusFilter(
                          filters.statusFilter == ReminderStatus.snoozed ? null : ReminderStatus.snoozed,
                        );
                      },
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: 'Archived',
                      isSelected: filters.statusFilter == ReminderStatus.archived,
                      onTap: () {
                        ref.read(reminderFilterNotifierProvider.notifier).setStatusFilter(
                          filters.statusFilter == ReminderStatus.archived ? null : ReminderStatus.archived,
                        );
                      },
                    ),
                    const SizedBox(width: 16),
                    Container(width: 1, height: 24, color: AppTheme.textSecondary),
                    const SizedBox(width: 16),
                    // Type filters
                    _FilterChip(
                      label: 'Time',
                      isSelected: filters.typeFilter == ReminderType.timeBased,
                      onTap: () {
                        ref.read(reminderFilterNotifierProvider.notifier).setTypeFilter(
                          filters.typeFilter == ReminderType.timeBased ? null : ReminderType.timeBased,
                        );
                      },
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: 'Location',
                      isSelected: filters.typeFilter == ReminderType.locationBased,
                      onTap: () {
                        ref.read(reminderFilterNotifierProvider.notifier).setTypeFilter(
                          filters.typeFilter == ReminderType.locationBased ? null : ReminderType.locationBased,
                        );
                      },
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: 'Recurring',
                      isSelected: filters.typeFilter == ReminderType.recurring,
                      onTap: () {
                        ref.read(reminderFilterNotifierProvider.notifier).setTypeFilter(
                          filters.typeFilter == ReminderType.recurring ? null : ReminderType.recurring,
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],

          // Reminders list
          Expanded(
            child: _isSearching
                ? _SearchResultsView(
                    searchResults: searchResults,
                    onComplete: _completeReminder,
                    onSnooze: _snoozeReminder,
                    onArchive: _archiveReminder,
                    onDelete: _deleteReminder,
                  )
                : filters.statusFilter != null || filters.typeFilter != null
                    ? _FilteredRemindersView(
                        reminders: filteredReminders,
                        onComplete: _completeReminder,
                        onSnooze: _snoozeReminder,
                        onArchive: _archiveReminder,
                        onDelete: _deleteReminder,
                      )
                    : _SectionedRemindersView(
                        overdueReminders: overdueReminders,
                        upcomingReminders: upcomingReminders,
                        allReminders: filteredReminders,
                        onComplete: _completeReminder,
                        onSnooze: _snoozeReminder,
                        onArchive: _archiveReminder,
                        onDelete: _deleteReminder,
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const ReminderFormScreen()),
          );
          if (result == true) {
            ref.read(remindersNotifierProvider.notifier).refresh();
            ref.read(upcomingRemindersNotifierProvider.notifier).refresh();
            ref.read(overdueRemindersNotifierProvider.notifier).refresh();
          }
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
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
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
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : AppTheme.textPrimary,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}

// ===========================
// SECTIONED VIEW (Overdue/Upcoming/All)
// ===========================

class _SectionedRemindersView extends StatelessWidget {
  final AsyncValue<List<Reminder>> overdueReminders;
  final AsyncValue<List<Reminder>> upcomingReminders;
  final AsyncValue<List<Reminder>> allReminders;
  final Future<void> Function(String) onComplete;
  final Future<void> Function(String, Duration) onSnooze;
  final Future<void> Function(String) onArchive;
  final Future<void> Function(String) onDelete;

  const _SectionedRemindersView({
    required this.overdueReminders,
    required this.upcomingReminders,
    required this.allReminders,
    required this.onComplete,
    required this.onSnooze,
    required this.onArchive,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Overdue section
        overdueReminders.when(
          data: (reminders) {
            if (reminders.isEmpty) return const SizedBox.shrink();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Overdue',
                  style: TextStyle(
                    color: Colors.red,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                ...reminders.map((r) => _ReminderCard(
                  reminder: r,
                  onComplete: () => onComplete(r.id),
                  onSnooze: (duration) => onSnooze(r.id, duration),
                  onArchive: () => onArchive(r.id),
                  onDelete: () => onDelete(r.id),
                )),
                const SizedBox(height: 24),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => const SizedBox.shrink(),
        ),

        // Upcoming section (next 24h)
        upcomingReminders.when(
          data: (reminders) {
            if (reminders.isEmpty) return const SizedBox.shrink();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Upcoming (Next 24 hours)',
                  style: TextStyle(
                    color: AppTheme.accent,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                ...reminders.map((r) => _ReminderCard(
                  reminder: r,
                  onComplete: () => onComplete(r.id),
                  onSnooze: (duration) => onSnooze(r.id, duration),
                  onArchive: () => onArchive(r.id),
                  onDelete: () => onDelete(r.id),
                )),
                const SizedBox(height: 24),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => const SizedBox.shrink(),
        ),

        // All active reminders
        allReminders.when(
          data: (reminders) {
            final activeReminders = reminders.where((r) => r.status == ReminderStatus.active).toList();
            if (activeReminders.isEmpty) {
              return const Center(
                child: Text(
                  'No active reminders',
                  style: TextStyle(color: AppTheme.textSecondary),
                ),
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'All Active Reminders',
                  style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                ...activeReminders.map((r) => _ReminderCard(
                  reminder: r,
                  onComplete: () => onComplete(r.id),
                  onSnooze: (duration) => onSnooze(r.id, duration),
                  onArchive: () => onArchive(r.id),
                  onDelete: () => onDelete(r.id),
                )),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(
            child: Text(
              'Error: $e',
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ),
      ],
    );
  }
}

// ===========================
// FILTERED VIEW
// ===========================

class _FilteredRemindersView extends StatelessWidget {
  final AsyncValue<List<Reminder>> reminders;
  final Future<void> Function(String) onComplete;
  final Future<void> Function(String, Duration) onSnooze;
  final Future<void> Function(String) onArchive;
  final Future<void> Function(String) onDelete;

  const _FilteredRemindersView({
    required this.reminders,
    required this.onComplete,
    required this.onSnooze,
    required this.onArchive,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return reminders.when(
      data: (reminders) {
        if (reminders.isEmpty) {
          return const Center(
            child: Text(
              'No reminders match filters',
              style: TextStyle(color: AppTheme.textSecondary),
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: reminders.length,
          itemBuilder: (context, index) {
            final reminder = reminders[index];
            return _ReminderCard(
              reminder: reminder,
              onComplete: () => onComplete(reminder.id),
              onSnooze: (duration) => onSnooze(reminder.id, duration),
              onArchive: () => onArchive(reminder.id),
              onDelete: () => onDelete(reminder.id),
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
  final AsyncValue<List<Reminder>> searchResults;
  final Future<void> Function(String) onComplete;
  final Future<void> Function(String, Duration) onSnooze;
  final Future<void> Function(String) onArchive;
  final Future<void> Function(String) onDelete;

  const _SearchResultsView({
    required this.searchResults,
    required this.onComplete,
    required this.onSnooze,
    required this.onArchive,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return searchResults.when(
      data: (reminders) {
        if (reminders.isEmpty) {
          return const Center(
            child: Text(
              'No reminders found',
              style: TextStyle(color: AppTheme.textSecondary),
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: reminders.length,
          itemBuilder: (context, index) {
            final reminder = reminders[index];
            return _ReminderCard(
              reminder: reminder,
              onComplete: () => onComplete(reminder.id),
              onSnooze: (duration) => onSnooze(reminder.id, duration),
              onArchive: () => onArchive(reminder.id),
              onDelete: () => onDelete(reminder.id),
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
// REMINDER CARD
// ===========================

class _ReminderCard extends StatelessWidget {
  final Reminder reminder;
  final VoidCallback onComplete;
  final Function(Duration) onSnooze;
  final VoidCallback onArchive;
  final VoidCallback onDelete;

  const _ReminderCard({
    required this.reminder,
    required this.onComplete,
    required this.onSnooze,
    required this.onArchive,
    required this.onDelete,
  });

  IconData _getTypeIcon() {
    switch (reminder.type) {
      case ReminderType.timeBased:
        return Icons.access_time;
      case ReminderType.locationBased:
        return Icons.location_on;
      case ReminderType.recurring:
        return Icons.repeat;
    }
  }

  Color _getStatusColor() {
    switch (reminder.status) {
      case ReminderStatus.active:
        return AppTheme.accent;
      case ReminderStatus.completed:
        return Colors.green;
      case ReminderStatus.snoozed:
        return Colors.blue;
      case ReminderStatus.archived:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppTheme.surface,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(_getTypeIcon(), color: _getStatusColor()),
        title: Text(
          reminder.title,
          style: TextStyle(
            color: AppTheme.textPrimary,
            fontWeight: FontWeight.w600,
            decoration: reminder.isCompleted ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (reminder.description.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                reminder.description,
                style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            const SizedBox(height: 4),
            Text(
              DateFormat('MMM d, y - h:mm a').format(reminder.reminderTime),
              style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
            ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert, color: AppTheme.textSecondary),
          onSelected: (value) {
            switch (value) {
              case 'complete':
                onComplete();
                break;
              case 'snooze_15m':
                onSnooze(const Duration(minutes: 15));
                break;
              case 'snooze_1h':
                onSnooze(const Duration(hours: 1));
                break;
              case 'snooze_1d':
                onSnooze(const Duration(days: 1));
                break;
              case 'archive':
                onArchive();
                break;
              case 'delete':
                onDelete();
                break;
            }
          },
          itemBuilder: (context) => [
            if (reminder.status == ReminderStatus.active) ...[
              const PopupMenuItem(value: 'complete', child: Text('Complete')),
              const PopupMenuItem(value: 'snooze_15m', child: Text('Snooze 15m')),
              const PopupMenuItem(value: 'snooze_1h', child: Text('Snooze 1h')),
              const PopupMenuItem(value: 'snooze_1d', child: Text('Snooze 1 day')),
            ],
            const PopupMenuItem(value: 'archive', child: Text('Archive')),
            const PopupMenuItem(value: 'delete', child: Text('Delete')),
          ],
        ),
      ),
    );
  }
}
