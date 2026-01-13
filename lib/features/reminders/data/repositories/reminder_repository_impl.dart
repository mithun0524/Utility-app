import 'package:dartz/dartz.dart';
import 'package:isar/isar.dart';
import 'package:life_os/core/errors/failures.dart';
import 'package:life_os/features/reminders/data/models/reminder_model.dart';
import 'package:life_os/features/reminders/domain/entities/reminder.dart';
import 'package:life_os/features/reminders/domain/repositories/reminder_repository.dart';

/// Reminder Repository Implementation - Manages reminder data with Isar
class ReminderRepositoryImpl implements ReminderRepository {
  final Isar isar;

  ReminderRepositoryImpl({required this.isar});

  @override
  Future<Either<Failure, Reminder>> createReminder(Reminder reminder) async {
    try {
      final model = ReminderModel.fromEntity(reminder);

      await isar.writeTxn(() async {
        await isar.reminderModels.put(model);
      });

      return Right(model.toEntity());
    } catch (e) {
      return Left(StorageFailure(message: 'Failed to create reminder: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, Reminder>> getReminderById(String id) async {
    try {
      final model = await isar.reminderModels
          .filter()
          .reminderIdEqualTo(id)
          .findFirst();

      if (model == null) {
        return Left(StorageFailure(message: 'Reminder not found'));
      }

      return Right(model.toEntity());
    } catch (e) {
      return Left(StorageFailure(message: 'Failed to get reminder: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<Reminder>>> getAllReminders() async {
    try {
      final models = await isar.reminderModels
          .where()
          .sortByReminderTimeDesc()
          .findAll();

      final reminders = models.map((model) => model.toEntity()).toList();
      return Right(reminders);
    } catch (e) {
      return Left(StorageFailure(message: 'Failed to get reminders: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<Reminder>>> getRemindersByStatus(
      ReminderStatus status) async {
    try {
      final statusString = _reminderStatusToString(status);
      final models = await isar.reminderModels.where().findAll();

      // Manual filtering (Isar limitation with custom enums)
      final filtered = models
          .where((model) => model.status == statusString)
          .toList();

      filtered.sort((a, b) => b.reminderTime.compareTo(a.reminderTime));

      final reminders = filtered.map((model) => model.toEntity()).toList();
      return Right(reminders);
    } catch (e) {
      return Left(StorageFailure(message: 'Failed to get reminders by status: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<Reminder>>> getRemindersByType(
      ReminderType type) async {
    try {
      final typeString = _reminderTypeToString(type);
      final models = await isar.reminderModels.where().findAll();

      // Manual filtering
      final filtered = models
          .where((model) => model.type == typeString)
          .toList();

      filtered.sort((a, b) => b.reminderTime.compareTo(a.reminderTime));

      final reminders = filtered.map((model) => model.toEntity()).toList();
      return Right(reminders);
    } catch (e) {
      return Left(StorageFailure(message: 'Failed to get reminders by type: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<Reminder>>> getUpcomingReminders() async {
    try {
      final now = DateTime.now();
      final tomorrow = now.add(const Duration(hours: 24));
      final models = await isar.reminderModels.where().findAll();

      // Filter for active reminders within next 24 hours
      final filtered = models.where((model) {
        return model.status == 'active' &&
            model.reminderTime.isAfter(now) &&
            model.reminderTime.isBefore(tomorrow);
      }).toList();

      filtered.sort((a, b) => a.reminderTime.compareTo(b.reminderTime));

      final reminders = filtered.map((model) => model.toEntity()).toList();
      return Right(reminders);
    } catch (e) {
      return Left(StorageFailure(message: 'Failed to get upcoming reminders: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<Reminder>>> getOverdueReminders() async {
    try {
      final now = DateTime.now();
      final models = await isar.reminderModels.where().findAll();

      // Filter for active reminders that are past due
      final filtered = models.where((model) {
        return model.status == 'active' &&
            model.reminderTime.isBefore(now) &&
            !model.isCompleted;
      }).toList();

      filtered.sort((a, b) => a.reminderTime.compareTo(b.reminderTime));

      final reminders = filtered.map((model) => model.toEntity()).toList();
      return Right(reminders);
    } catch (e) {
      return Left(StorageFailure(message: 'Failed to get overdue reminders: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<Reminder>>> searchReminders(String query) async {
    try {
      final models = await isar.reminderModels.where().findAll();

      final lowerQuery = query.toLowerCase();

      // Search in title and description
      final filtered = models.where((model) {
        return model.title.toLowerCase().contains(lowerQuery) ||
            model.description.toLowerCase().contains(lowerQuery);
      }).toList();

      filtered.sort((a, b) => b.reminderTime.compareTo(a.reminderTime));

      final reminders = filtered.map((model) => model.toEntity()).toList();
      return Right(reminders);
    } catch (e) {
      return Left(StorageFailure(message: 'Failed to search reminders: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, Reminder>> updateReminder(Reminder reminder) async {
    try {
      final existingModel = await isar.reminderModels
          .filter()
          .reminderIdEqualTo(reminder.id)
          .findFirst();

      if (existingModel == null) {
        return Left(StorageFailure(message: 'Reminder not found'));
      }

      final updatedModel = ReminderModel.fromEntity(reminder);
      updatedModel.id = existingModel.id; // Preserve Isar ID

      await isar.writeTxn(() async {
        await isar.reminderModels.put(updatedModel);
      });

      return Right(updatedModel.toEntity());
    } catch (e) {
      return Left(StorageFailure(message: 'Failed to update reminder: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteReminder(String id) async {
    try {
      final model = await isar.reminderModels
          .filter()
          .reminderIdEqualTo(id)
          .findFirst();

      if (model == null) {
        return Left(StorageFailure(message: 'Reminder not found'));
      }

      await isar.writeTxn(() async {
        await isar.reminderModels.delete(model.id);
      });

      return const Right(null);
    } catch (e) {
      return Left(StorageFailure(message: 'Failed to delete reminder: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, Reminder>> completeReminder(String id) async {
    try {
      final model = await isar.reminderModels
          .filter()
          .reminderIdEqualTo(id)
          .findFirst();

      if (model == null) {
        return Left(StorageFailure(message: 'Reminder not found'));
      }

      final updatedModel = model.copyWith(
        isCompleted: true,
        completedAt: DateTime.now(),
        status: 'completed',
      );
      updatedModel.id = model.id;

      await isar.writeTxn(() async {
        await isar.reminderModels.put(updatedModel);
      });

      return Right(updatedModel.toEntity());
    } catch (e) {
      return Left(StorageFailure(message: 'Failed to complete reminder: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, Reminder>> snoozeReminder(
      String id, Duration snoozeDuration) async {
    try {
      final model = await isar.reminderModels
          .filter()
          .reminderIdEqualTo(id)
          .findFirst();

      if (model == null) {
        return Left(StorageFailure(message: 'Reminder not found'));
      }

      final newReminderTime = DateTime.now().add(snoozeDuration);
      final updatedModel = model.copyWith(
        reminderTime: newReminderTime,
        scheduledTime: newReminderTime,
        status: 'snoozed',
        updatedAt: DateTime.now(),
      );
      updatedModel.id = model.id;

      await isar.writeTxn(() async {
        await isar.reminderModels.put(updatedModel);
      });

      return Right(updatedModel.toEntity());
    } catch (e) {
      return Left(StorageFailure(message: 'Failed to snooze reminder: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, Reminder>> archiveReminder(String id) async {
    try {
      final model = await isar.reminderModels
          .filter()
          .reminderIdEqualTo(id)
          .findFirst();

      if (model == null) {
        return Left(StorageFailure(message: 'Reminder not found'));
      }

      final updatedModel = model.copyWith(
        status: 'archived',
        updatedAt: DateTime.now(),
      );
      updatedModel.id = model.id;

      await isar.writeTxn(() async {
        await isar.reminderModels.put(updatedModel);
      });

      return Right(updatedModel.toEntity());
    } catch (e) {
      return Left(StorageFailure(message: 'Failed to archive reminder: ${e.toString()}'));
    }
  }

  // ============ HELPER METHODS ============

  String _reminderTypeToString(ReminderType type) {
    switch (type) {
      case ReminderType.timeBased:
        return 'time_based';
      case ReminderType.locationBased:
        return 'location_based';
      case ReminderType.recurring:
        return 'recurring';
    }
  }

  String _reminderStatusToString(ReminderStatus status) {
    switch (status) {
      case ReminderStatus.active:
        return 'active';
      case ReminderStatus.completed:
        return 'completed';
      case ReminderStatus.snoozed:
        return 'snoozed';
      case ReminderStatus.archived:
        return 'archived';
    }
  }
}
