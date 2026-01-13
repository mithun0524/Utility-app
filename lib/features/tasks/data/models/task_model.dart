import 'package:isar/isar.dart';
import 'package:life_os/features/tasks/domain/entities/task.dart';

part 'task_model.g.dart';

@collection
class TaskModel {
  Id id = Isar.autoIncrement;

  late String taskId; // UUID for sync
  late String title;
  late String description;
  late DateTime dueDate;
  late DateTime createdAt;
  late DateTime updatedAt;

  // Status
  late bool isCompleted;
  late DateTime? completedAt;

  // Priority
  late String priority; // 'low', 'medium', 'high'

  // Reminders
  late List<DateTime>? reminderTimes;
  late bool hasReminder;

  // Tags
  late List<String>? tags;

  // Habits
  late bool isHabit;
  late String? habitFrequency; // 'daily', 'weekly', 'monthly'
  late int? currentStreak;
  late int? longestStreak;
  late List<DateTime>? completionHistory;

  // Sync metadata
  late bool isSynced;
  late DateTime? syncedAt;
  late String? serverTaskId;

  @Index()
  late String status; // 'active', 'completed', 'archived'

  // Unnamed constructor required by Isar
  TaskModel();

  // ============ CONVERSIONS ============

  /// Convert from Entity to Model
  factory TaskModel.fromEntity(Task task) {
    final model = TaskModel();
    model.taskId = task.id;
    model.title = task.title;
    model.description = task.description;
    model.dueDate = task.dueDate;
    model.createdAt = task.createdAt;
    model.updatedAt = task.updatedAt;
    model.isCompleted = task.isCompleted;
    model.completedAt = task.completedAt;
    model.priority = _taskPriorityToString(task.priority);
    model.reminderTimes = task.reminderTimes;
    model.hasReminder = task.hasReminder;
    model.tags = task.tags;
    model.status = _taskStatusToString(task.status);
    model.isHabit = task.isHabit;
    model.habitFrequency = task.habitFrequency != null
        ? _habitFrequencyToString(task.habitFrequency!)
        : null;
    model.currentStreak = task.currentStreak;
    model.longestStreak = task.longestStreak;
    model.completionHistory = task.completionHistory;
    model.isSynced = false;
    model.syncedAt = null;
    model.serverTaskId = null;
    return model;
  }

  /// Convert from Model to Entity
  Task toEntity() {
    return Task(
      id: taskId,
      title: title,
      description: description,
      dueDate: dueDate,
      createdAt: createdAt,
      updatedAt: updatedAt,
      isCompleted: isCompleted,
      completedAt: completedAt,
      priority: _stringToTaskPriority(priority),
      reminderTimes: reminderTimes ?? [],
      hasReminder: hasReminder,
      tags: tags ?? [],
      status: _stringToTaskStatus(status),
      isHabit: isHabit,
      habitFrequency: habitFrequency != null
          ? _stringToHabitFrequency(habitFrequency!)
          : null,
      currentStreak: currentStreak,
      longestStreak: longestStreak,
      completionHistory: completionHistory,
    );
  }

  /// Convert to JSON for sync
  Map<String, dynamic> toJson() {
    return {
      'taskId': taskId,
      'title': title,
      'description': description,
      'dueDate': dueDate.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'isCompleted': isCompleted,
      'completedAt': completedAt?.toIso8601String(),
      'priority': priority,
      'reminderTimes': reminderTimes?.map((t) => t.toIso8601String()).toList(),
      'hasReminder': hasReminder,
      'tags': tags,
      'status': status,
      'isHabit': isHabit,
      'habitFrequency': habitFrequency,
      'currentStreak': currentStreak,
      'longestStreak': longestStreak,
      'completionHistory':
          completionHistory?.map((t) => t.toIso8601String()).toList(),
    };
  }

  /// Create copy with optional field replacements
  TaskModel copyWith({
    String? taskId,
    String? title,
    String? description,
    DateTime? dueDate,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isCompleted,
    DateTime? completedAt,
    String? priority,
    List<DateTime>? reminderTimes,
    bool? hasReminder,
    List<String>? tags,
    String? status,
    bool? isHabit,
    String? habitFrequency,
    int? currentStreak,
    int? longestStreak,
    List<DateTime>? completionHistory,
    bool? isSynced,
    DateTime? syncedAt,
    String? serverTaskId,
  }) {
    final model = TaskModel();
    model.id = id;
    model.taskId = taskId ?? this.taskId;
    model.title = title ?? this.title;
    model.description = description ?? this.description;
    model.dueDate = dueDate ?? this.dueDate;
    model.createdAt = createdAt ?? this.createdAt;
    model.updatedAt = updatedAt ?? this.updatedAt;
    model.isCompleted = isCompleted ?? this.isCompleted;
    model.completedAt = completedAt ?? this.completedAt;
    model.priority = priority ?? this.priority;
    model.reminderTimes = reminderTimes ?? this.reminderTimes;
    model.hasReminder = hasReminder ?? this.hasReminder;
    model.tags = tags ?? this.tags;
    model.status = status ?? this.status;
    model.isHabit = isHabit ?? this.isHabit;
    model.habitFrequency = habitFrequency ?? this.habitFrequency;
    model.currentStreak = currentStreak ?? this.currentStreak;
    model.longestStreak = longestStreak ?? this.longestStreak;
    model.completionHistory = completionHistory ?? this.completionHistory;
    model.isSynced = isSynced ?? this.isSynced;
    model.syncedAt = syncedAt ?? this.syncedAt;
    model.serverTaskId = serverTaskId ?? this.serverTaskId;
    return model;
  }

  // ============ HELPERS ============

  static String _taskPriorityToString(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.low:
        return 'low';
      case TaskPriority.medium:
        return 'medium';
      case TaskPriority.high:
        return 'high';
    }
  }

  static TaskPriority _stringToTaskPriority(String priority) {
    switch (priority) {
      case 'low':
        return TaskPriority.low;
      case 'medium':
        return TaskPriority.medium;
      case 'high':
        return TaskPriority.high;
      default:
        return TaskPriority.medium;
    }
  }

  static String _taskStatusToString(TaskStatus status) {
    switch (status) {
      case TaskStatus.active:
        return 'active';
      case TaskStatus.completed:
        return 'completed';
      case TaskStatus.archived:
        return 'archived';
    }
  }

  static TaskStatus _stringToTaskStatus(String status) {
    switch (status) {
      case 'active':
        return TaskStatus.active;
      case 'completed':
        return TaskStatus.completed;
      case 'archived':
        return TaskStatus.archived;
      default:
        return TaskStatus.active;
    }
  }

  static String _habitFrequencyToString(HabitFrequency freq) {
    switch (freq) {
      case HabitFrequency.daily:
        return 'daily';
      case HabitFrequency.weekly:
        return 'weekly';
      case HabitFrequency.monthly:
        return 'monthly';
    }
  }

  static HabitFrequency _stringToHabitFrequency(String freq) {
    switch (freq) {
      case 'daily':
        return HabitFrequency.daily;
      case 'weekly':
        return HabitFrequency.weekly;
      case 'monthly':
        return HabitFrequency.monthly;
      default:
        return HabitFrequency.daily;
    }
  }
}

