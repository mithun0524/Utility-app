import 'package:dartz/dartz.dart';
import 'package:life_os/core/errors/failures.dart';
import 'package:life_os/features/reminders/domain/entities/reminder.dart';

/// Reminder Repository Interface - Defines operations for reminder management
abstract class ReminderRepository {
  /// Create a new reminder
  Future<Either<Failure, Reminder>> createReminder(Reminder reminder);

  /// Get reminder by ID
  Future<Either<Failure, Reminder>> getReminderById(String id);

  /// Get all reminders
  Future<Either<Failure, List<Reminder>>> getAllReminders();

  /// Get reminders by status
  Future<Either<Failure, List<Reminder>>> getRemindersByStatus(
      ReminderStatus status);

  /// Get reminders by type
  Future<Either<Failure, List<Reminder>>> getRemindersByType(
      ReminderType type);

  /// Get upcoming reminders (within next 24 hours)
  Future<Either<Failure, List<Reminder>>> getUpcomingReminders();

  /// Get overdue reminders
  Future<Either<Failure, List<Reminder>>> getOverdueReminders();

  /// Search reminders by title or description
  Future<Either<Failure, List<Reminder>>> searchReminders(String query);

  /// Update reminder
  Future<Either<Failure, Reminder>> updateReminder(Reminder reminder);

  /// Delete reminder
  Future<Either<Failure, void>> deleteReminder(String id);

  /// Complete reminder
  Future<Either<Failure, Reminder>> completeReminder(String id);

  /// Snooze reminder (postpone by duration)
  Future<Either<Failure, Reminder>> snoozeReminder(
      String id, Duration snoozeDuration);

  /// Archive reminder
  Future<Either<Failure, Reminder>> archiveReminder(String id);
}
