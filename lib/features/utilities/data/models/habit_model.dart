import 'package:isar/isar.dart';

part 'habit_model.g.dart';

@collection
class HabitModel {
  Id id = Isar.autoIncrement;

  late String habitId; // UUID for sync
  late String name;
  late String description;
  late DateTime createdAt;
  late DateTime updatedAt;

  // Habit settings
  late String frequency; // 'daily', 'weekly', 'custom'
  late List<String>? daysOfWeek; // ['Mon', 'Tue', ...] for weekly
  late String goal; // e.g., "Do exercise", "Read book"
  late int goalFrequency; // e.g., 1 (times per day)

  // Tracking
  late int currentStreak; // Current consecutive days
  late int longestStreak; // All-time longest streak
  late List<DateTime>? completedDates; // Dates when completed
  late DateTime? lastCompletedDate;

  // Motivation
  late String? category; // 'health', 'learning', 'productivity', 'wellness'
  late String? color; // UI color coding

  // Status
  late bool isActive;
  late bool isPaused;

  // Sync metadata
  late bool isSynced;
  late DateTime? syncedAt;
  late String? serverHabitId;

  @Index()
  late String status; // 'active', 'paused', 'completed', 'archived'
}
