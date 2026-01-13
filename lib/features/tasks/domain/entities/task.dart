import 'package:equatable/equatable.dart';

/// Task entity representing a to-do item with optional habit tracking
class Task extends Equatable {
  final String id;
  final String title;
  final String description;
  final DateTime dueDate;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isCompleted;
  final DateTime? completedAt;
  final TaskPriority priority;
  final List<DateTime> reminderTimes;
  final bool hasReminder;
  final List<String> tags;
  final TaskStatus status;
  
  // Habit tracking fields
  final bool isHabit;
  final HabitFrequency? habitFrequency;
  final int? currentStreak;
  final int? longestStreak;
  final List<DateTime>? completionHistory;

  const Task({
    required this.id,
    required this.title,
    required this.description,
    required this.dueDate,
    required this.createdAt,
    required this.updatedAt,
    required this.isCompleted,
    this.completedAt,
    required this.priority,
    required this.reminderTimes,
    required this.hasReminder,
    required this.tags,
    required this.status,
    this.isHabit = false,
    this.habitFrequency,
    this.currentStreak,
    this.longestStreak,
    this.completionHistory,
  });

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        dueDate,
        createdAt,
        updatedAt,
        isCompleted,
        completedAt,
        priority,
        reminderTimes,
        hasReminder,
        tags,
        status,
        isHabit,
        habitFrequency,
        currentStreak,
        longestStreak,
        completionHistory,
      ];

  Task copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? dueDate,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isCompleted,
    DateTime? completedAt,
    TaskPriority? priority,
    List<DateTime>? reminderTimes,
    bool? hasReminder,
    List<String>? tags,
    TaskStatus? status,
    bool? isHabit,
    HabitFrequency? habitFrequency,
    int? currentStreak,
    int? longestStreak,
    List<DateTime>? completionHistory,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt: completedAt ?? this.completedAt,
      priority: priority ?? this.priority,
      reminderTimes: reminderTimes ?? this.reminderTimes,
      hasReminder: hasReminder ?? this.hasReminder,
      tags: tags ?? this.tags,
      status: status ?? this.status,
      isHabit: isHabit ?? this.isHabit,
      habitFrequency: habitFrequency ?? this.habitFrequency,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      completionHistory: completionHistory ?? this.completionHistory,
    );
  }
}

enum TaskPriority {
  low,
  medium,
  high,
}

enum TaskStatus {
  active,
  completed,
  archived,
}

enum HabitFrequency {
  daily,
  weekly,
  monthly,
}
