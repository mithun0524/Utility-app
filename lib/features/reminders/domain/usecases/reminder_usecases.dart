import 'package:dartz/dartz.dart';
import 'package:life_os/core/errors/failures.dart';
import 'package:life_os/features/reminders/domain/entities/reminder.dart';
import 'package:life_os/features/reminders/domain/repositories/reminder_repository.dart';
import 'package:uuid/uuid.dart';

// ============ CREATE REMINDER USE CASE ============

class CreateReminderParams {
  final String title;
  final String description;
  final DateTime reminderTime;
  final ReminderType type;
  final DateTime? scheduledTime;
  final double? latitude;
  final double? longitude;
  final double? radius;
  final bool isRecurring;
  final String? recurrenceRule;
  final bool showNotification;

  CreateReminderParams({
    required this.title,
    required this.description,
    required this.reminderTime,
    required this.type,
    this.scheduledTime,
    this.latitude,
    this.longitude,
    this.radius,
    this.isRecurring = false,
    this.recurrenceRule,
    this.showNotification = true,
  });
}

class CreateReminderUseCase {
  final ReminderRepository repository;

  CreateReminderUseCase(this.repository);

  Future<Either<Failure, Reminder>> call(CreateReminderParams params) async {
    // Validation
    if (params.title.trim().isEmpty) {
      return Left(ValidationFailure(message: 'Title cannot be empty'));
    }

    if (params.type == ReminderType.timeBased && params.scheduledTime == null) {
      return Left(
          ValidationFailure(message: 'Scheduled time is required for time-based reminders'));
    }

    if (params.type == ReminderType.locationBased) {
      if (params.latitude == null || params.longitude == null) {
        return Left(ValidationFailure(
            message: 'Location coordinates are required for location-based reminders'));
      }
    }

    if (params.type == ReminderType.recurring && params.recurrenceRule == null) {
      return Left(
          ValidationFailure(message: 'Recurrence rule is required for recurring reminders'));
    }

    // Create reminder entity
    final reminder = Reminder(
      id: const Uuid().v4(),
      title: params.title.trim(),
      description: params.description.trim(),
      reminderTime: params.reminderTime,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      type: params.type,
      status: ReminderStatus.active,
      scheduledTime: params.scheduledTime,
      latitude: params.latitude,
      longitude: params.longitude,
      radius: params.radius ?? 100.0, // Default 100 meters
      isRecurring: params.isRecurring,
      recurrenceRule: params.recurrenceRule,
      showNotification: params.showNotification,
    );

    return await repository.createReminder(reminder);
  }
}

// ============ GET REMINDERS USE CASE ============

class GetRemindersUseCase {
  final ReminderRepository repository;

  GetRemindersUseCase(this.repository);

  Future<Either<Failure, List<Reminder>>> call() async {
    return await repository.getAllReminders();
  }
}

// ============ GET UPCOMING REMINDERS USE CASE ============

class GetUpcomingRemindersUseCase {
  final ReminderRepository repository;

  GetUpcomingRemindersUseCase(this.repository);

  Future<Either<Failure, List<Reminder>>> call() async {
    return await repository.getUpcomingReminders();
  }
}

// ============ GET OVERDUE REMINDERS USE CASE ============

class GetOverdueRemindersUseCase {
  final ReminderRepository repository;

  GetOverdueRemindersUseCase(this.repository);

  Future<Either<Failure, List<Reminder>>> call() async {
    return await repository.getOverdueReminders();
  }
}

// ============ SEARCH REMINDERS USE CASE ============

class SearchRemindersUseCase {
  final ReminderRepository repository;

  SearchRemindersUseCase(this.repository);

  Future<Either<Failure, List<Reminder>>> call(String query) async {
    if (query.trim().isEmpty) {
      return await repository.getAllReminders();
    }
    return await repository.searchReminders(query.trim());
  }
}

// ============ UPDATE REMINDER USE CASE ============

class UpdateReminderUseCase {
  final ReminderRepository repository;

  UpdateReminderUseCase(this.repository);

  Future<Either<Failure, Reminder>> call(Reminder reminder) async {
    if (reminder.title.trim().isEmpty) {
      return Left(ValidationFailure(message: 'Title cannot be empty'));
    }

    final updatedReminder = reminder.copyWith(
      updatedAt: DateTime.now(),
    );

    return await repository.updateReminder(updatedReminder);
  }
}

// ============ DELETE REMINDER USE CASE ============

class DeleteReminderUseCase {
  final ReminderRepository repository;

  DeleteReminderUseCase(this.repository);

  Future<Either<Failure, void>> call(String id) async {
    return await repository.deleteReminder(id);
  }
}

// ============ COMPLETE REMINDER USE CASE ============

class CompleteReminderUseCase {
  final ReminderRepository repository;

  CompleteReminderUseCase(this.repository);

  Future<Either<Failure, Reminder>> call(String id) async {
    return await repository.completeReminder(id);
  }
}

// ============ SNOOZE REMINDER USE CASE ============

class SnoozeReminderUseCase {
  final ReminderRepository repository;

  SnoozeReminderUseCase(this.repository);

  Future<Either<Failure, Reminder>> call(String id, Duration snoozeDuration) async {
    return await repository.snoozeReminder(id, snoozeDuration);
  }
}

// ============ ARCHIVE REMINDER USE CASE ============

class ArchiveReminderUseCase {
  final ReminderRepository repository;

  ArchiveReminderUseCase(this.repository);

  Future<Either<Failure, Reminder>> call(String id) async {
    return await repository.archiveReminder(id);
  }
}
