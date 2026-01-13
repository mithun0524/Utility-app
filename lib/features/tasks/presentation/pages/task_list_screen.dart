import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_os/core/theme/app_theme.dart';
import 'package:life_os/features/tasks/domain/entities/task.dart';
import 'package:life_os/features/tasks/presentation/pages/task_form_screen.dart';
import 'package:life_os/features/tasks/presentation/providers/task_providers.dart';
import 'package:intl/intl.dart';

class TaskListScreen extends ConsumerWidget {
  const TaskListScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasksAsync = ref.watch(filteredTasksProvider);
    final filter = ref.watch(taskFilterProvider);
    final streakStats = ref.watch(streakStatsProvider);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.background,
        elevation: 0,
        title: const Text(
          'Tasks',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: AppTheme.textPrimary,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune, color: AppTheme.textPrimary),
            onPressed: () => _showFilterBottomSheet(context, ref),
          ),
        ],
      ),
      body: Column(
        children: [
          // Streak Stats Bar
          streakStats.when(
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
            data: (stats) {
              if (stats['totalHabits'] == 0) return const SizedBox.shrink();

              return Container(
                margin: const EdgeInsets.all(AppTheme.spaceMd),
                padding: const EdgeInsets.all(AppTheme.spaceMd),
                decoration: BoxDecoration(
                  color: AppTheme.accent.withOpacity(0.1),
                  border: Border.all(
                    color: AppTheme.accent.withOpacity(0.3),
                  ),
                  borderRadius:
                      BorderRadius.circular(AppTheme.radiusMd),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _StatItem(
                      label: 'Current Streak',
                      value: stats['totalCurrentStreak'].toString(),
                      icon: Icons.local_fire_department,
                    ),
                    _StatItem(
                      label: 'Max Streak',
                      value: stats['maxStreak'].toString(),
                      icon: Icons.trending_up,
                    ),
                    _StatItem(
                      label: 'Today',
                      value: '${stats['completedToday']}/${stats['totalHabits']}',
                      icon: Icons.check_circle,
                    ),
                  ],
                ),
              );
            },
          ),

          // Tasks List
          Expanded(
            child: tasksAsync.when(
              loading: () => const Center(
                child: CircularProgressIndicator(color: AppTheme.accent),
              ),
              error: (error, stack) => Center(
                child: Text(
                  'Error: $error',
                  style: const TextStyle(color: AppTheme.error),
                ),
              ),
              data: (tasks) {
                if (tasks.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.check_circle_outline,
                          size: 64,
                          color: AppTheme.textSecondary.withOpacity(0.5),
                        ),
                        const SizedBox(height: AppTheme.spaceMd),
                        Text(
                          filter.showHabitsOnly
                              ? 'No habits yet'
                              : 'No ${_statusLabel(filter.status)} tasks',
                          style: const TextStyle(
                            fontSize: 16,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                // Group by due date
                final grouped = _groupTasksByDate(tasks);

                return ListView.builder(
                  padding: const EdgeInsets.all(AppTheme.spaceMd),
                  itemCount: grouped.length,
                  itemBuilder: (context, index) {
                    final entry = grouped.entries.elementAt(index);
                    final dateLabel = entry.key;
                    final dateTasks = entry.value;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppTheme.spaceSm,
                            horizontal: AppTheme.spaceMd,
                          ),
                          child: Text(
                            dateLabel,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.textSecondary,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        ...dateTasks.map((task) {
                          return _TaskCard(
                            task: task,
                            onTap: () {
                              // Navigate to detail/edit
                            },
                            onComplete: () {
                              ref
                                  .read(tasksProvider.notifier)
                                  .completeTask(task.id);
                            },
                            onHabitLog: () {
                              if (task.isHabit) {
                                ref
                                    .read(habitsProvider.notifier)
                                    .logCompletion(task.id);
                              }
                            },
                          );
                        }).toList(),
                        if (index < grouped.length - 1)
                          const SizedBox(height: AppTheme.spaceMd),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppTheme.accent,
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => const TaskFormScreen(),
            ),
          );
        },
      ),
    );
  }

  void _showFilterBottomSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppTheme.radiusLg),
        ),
      ),
      builder: (context) => _FilterBottomSheet(ref: ref),
    );
  }

  Map<String, List<Task>> _groupTasksByDate(List<Task> tasks) {
    final grouped = <String, List<Task>>{};
    final now = DateTime.now();

    for (var task in tasks) {
      final taskDate =
          DateTime(task.dueDate.year, task.dueDate.month, task.dueDate.day);
      final todayDate = DateTime(now.year, now.month, now.day);
      final tomorrowDate = todayDate.add(const Duration(days: 1));

      String label;
      if (taskDate == todayDate) {
        label = 'TODAY';
      } else if (taskDate == tomorrowDate) {
        label = 'TOMORROW';
      } else {
        label = DateFormat('EEE, MMM d').format(task.dueDate);
      }

      grouped.putIfAbsent(label, () => []).add(task);
    }

    return grouped;
  }

  String _statusLabel(TaskStatus status) {
    switch (status) {
      case TaskStatus.active:
        return 'active';
      case TaskStatus.completed:
        return 'completed';
      case TaskStatus.archived:
        return 'archived';
    }
  }
}

class _FilterBottomSheet extends ConsumerWidget {
  final WidgetRef ref;

  const _FilterBottomSheet({required this.ref});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(taskFilterProvider);

    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceMd),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Filters',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
              TextButton(
                onPressed: () {
                  ref.read(taskFilterProvider.notifier).reset();
                },
                child: const Text(
                  'Reset',
                  style: TextStyle(color: AppTheme.accent),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spaceMd),

          // Status Filter
          const Text(
            'Status',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: AppTheme.spaceSm),
          Wrap(
            spacing: AppTheme.spaceSm,
            children: TaskStatus.values.map((status) {
              final isSelected = filter.status == status;
              return FilterChip(
                label: Text(
                  status == TaskStatus.active
                      ? 'Active'
                      : status == TaskStatus.completed
                          ? 'Completed'
                          : 'Archived',
                ),
                selected: isSelected,
                onSelected: (_) {
                  ref.read(taskFilterProvider.notifier).updateStatus(status);
                },
                backgroundColor: AppTheme.surface,
                selectedColor: AppTheme.accent.withOpacity(0.2),
                labelStyle: TextStyle(
                  color:
                      isSelected ? AppTheme.accent : AppTheme.textPrimary,
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: AppTheme.spaceMd),

          // Priority Filter
          const Text(
            'Priority',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: AppTheme.spaceSm),
          Wrap(
            spacing: AppTheme.spaceSm,
            children: [
              FilterChip(
                label: const Text('All'),
                selected: filter.priority == null,
                onSelected: (_) {
                  ref.read(taskFilterProvider.notifier).updatePriority(null);
                },
                backgroundColor: AppTheme.surface,
                selectedColor: AppTheme.accent.withOpacity(0.2),
                labelStyle: TextStyle(
                  color: filter.priority == null
                      ? AppTheme.accent
                      : AppTheme.textPrimary,
                ),
              ),
              ...TaskPriority.values.map((priority) {
                final isSelected = filter.priority == priority;
                return FilterChip(
                  label: Text(
                    priority == TaskPriority.low
                        ? 'Low'
                        : priority == TaskPriority.medium
                            ? 'Medium'
                            : 'High',
                  ),
                  selected: isSelected,
                  onSelected: (_) {
                    ref
                        .read(taskFilterProvider.notifier)
                        .updatePriority(priority);
                  },
                  backgroundColor: AppTheme.surface,
                  selectedColor: AppTheme.accent.withOpacity(0.2),
                  labelStyle: TextStyle(
                    color: isSelected
                        ? AppTheme.accent
                        : AppTheme.textPrimary,
                  ),
                );
              }).toList(),
            ],
          ),
          const SizedBox(height: AppTheme.spaceMd),

          // Habits Only
          CheckboxListTile(
            value: filter.showHabitsOnly,
            onChanged: (_) {
              ref.read(taskFilterProvider.notifier).toggleHabitsOnly();
            },
            title: const Text(
              'Habits only',
              style: TextStyle(color: AppTheme.textPrimary),
            ),
            activeColor: AppTheme.accent,
            contentPadding: EdgeInsets.zero,
          ),
          const SizedBox(height: AppTheme.spaceMd),
        ],
      ),
    );
  }
}

class _TaskCard extends ConsumerWidget {
  final Task task;
  final VoidCallback onTap;
  final VoidCallback onComplete;
  final VoidCallback onHabitLog;

  const _TaskCard({
    required this.task,
    required this.onTap,
    required this.onComplete,
    required this.onHabitLog,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final priorityColor = _getPriorityColor(task.priority);
    final daysUntil = task.dueDate.difference(DateTime.now()).inDays;

    return Card(
      margin: const EdgeInsets.only(bottom: AppTheme.spaceMd),
      color: AppTheme.surface,
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spaceMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title and checkbox
            Row(
              children: [
                Checkbox(
                  value: task.isCompleted,
                  onChanged: (_) => onComplete(),
                  activeColor: AppTheme.accent,
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: onTap,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          task.title,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textPrimary,
                            decoration: task.isCompleted
                                ? TextDecoration.lineThrough
                                : TextDecoration.none,
                            decorationColor: AppTheme.textSecondary,
                          ),
                        ),
                        if (task.description.isNotEmpty)
                          Padding(
                            padding:
                                const EdgeInsets.only(top: AppTheme.spaceSm),
                            child: Text(
                              task.description,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: AppTheme.spaceMd),

            // Tags and metadata
            Wrap(
              spacing: AppTheme.spaceSm,
              runSpacing: AppTheme.spaceSm,
              children: [
                // Priority tag
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTheme.spaceSm,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: priorityColor.withOpacity(0.1),
                    border: Border.all(color: priorityColor.withOpacity(0.3)),
                    borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                  ),
                  child: Text(
                    _priorityLabel(task.priority),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: priorityColor,
                    ),
                  ),
                ),

                // Due date tag
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTheme.spaceSm,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: daysUntil < 0
                        ? AppTheme.error.withOpacity(0.1)
                        : AppTheme.textSecondary.withOpacity(0.1),
                    border: Border.all(
                      color: daysUntil < 0
                          ? AppTheme.error.withOpacity(0.3)
                          : AppTheme.textSecondary.withOpacity(0.3),
                    ),
                    borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                  ),
                  child: Text(
                    daysUntil < 0
                        ? 'Overdue'
                        : daysUntil == 0
                            ? 'Today'
                            : '$daysUntil days left',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: daysUntil < 0
                          ? AppTheme.error
                          : AppTheme.textSecondary,
                    ),
                  ),
                ),

                // Habit badge
                if (task.isHabit)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppTheme.spaceSm,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.success.withOpacity(0.1),
                      border: Border.all(
                        color: AppTheme.success.withOpacity(0.3),
                      ),
                      borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.local_fire_department,
                          size: 12,
                          color: AppTheme.success,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${task.currentStreak ?? 0} streak',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppTheme.success,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),

            // Habit action button
            if (task.isHabit && !task.isCompleted)
              Padding(
                padding: const EdgeInsets.only(top: AppTheme.spaceMd),
                child: ElevatedButton.icon(
                  onPressed: onHabitLog,
                  icon: const Icon(Icons.check_circle, size: 18),
                  label: const Text('Log Completion'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.success,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 36),
                    elevation: 0,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Color _getPriorityColor(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.low:
        return AppTheme.textSecondary;
      case TaskPriority.medium:
        return AppTheme.warning;
      case TaskPriority.high:
        return AppTheme.error;
    }
  }

  String _priorityLabel(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.low:
        return 'Low';
      case TaskPriority.medium:
        return 'Medium';
      case TaskPriority.high:
        return 'High';
    }
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _StatItem({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: AppTheme.accent, size: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: AppTheme.textSecondary,
          ),
        ),
      ],
    );
  }
}
