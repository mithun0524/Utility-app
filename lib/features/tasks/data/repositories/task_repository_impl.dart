import 'package:dartz/dartz.dart' hide Task;
import 'package:isar/isar.dart';
import 'package:life_os/core/errors/failures.dart';
import 'package:life_os/features/tasks/data/models/task_model.dart';
import 'package:life_os/features/tasks/domain/entities/task.dart';
import 'package:life_os/features/tasks/domain/repositories/task_repository.dart';

class TaskRepositoryImpl implements TaskRepository {
  final Isar isar;

  TaskRepositoryImpl({
    required this.isar,
  });

  @override
  Future<Either<Failure, Task>> createTask(Task task) async {
    try {
      final model = TaskModel.fromEntity(task);

      await isar.writeTxn(() async {
        await isar.taskModels.put(model);
      });

      return Right(task);
    } catch (e) {
      return Left(StorageFailure(message: 'Failed to create task: $e'));
    }
  }

  // ============ READ ============

  @override
  Future<Either<Failure, Task?>> getTaskById(String taskId) async {
    try {
      final model = await isar.taskModels.get(taskId.hashCode);

      if (model == null) {

        return const Right(null);
      }

      return Right(model.toEntity());
    } catch (e) {

      return Left(StorageFailure(message: 'Failed to fetch task: $e'));
    }
  }

  @override
  Future<Either<Failure, List<Task>>> getAllTasks() async {
    try {
      final models = await isar.taskModels.where().findAll();
      final tasks = models.map((m) => m.toEntity()).toList();

      // Sort by dueDate ascending (soonest first)
      tasks.sort((a, b) => a.dueDate.compareTo(b.dueDate));


      return Right(tasks);
    } catch (e) {

      return Left(StorageFailure(message: 'Failed to fetch tasks: $e'));
    }
  }

  @override
  Future<Either<Failure, List<Task>>> getTasksByStatus(
      TaskStatus status) async {
    try {
      final statusString = _taskStatusToString(status);
      final models = await isar.taskModels.where().findAll();

      // Manual filtering since Isar doesn't auto-generate filters for custom enums
      final filtered = models
          .where((m) => m.status == statusString)
          .map((m) => m.toEntity())
          .toList();

      filtered.sort((a, b) => a.dueDate.compareTo(b.dueDate));


      return Right(filtered);
    } catch (e) {

      return Left(StorageFailure(message: 'Failed to fetch tasks by status: $e'));
    }
  }

  @override
  Future<Either<Failure, List<Task>>> getTasksDueToday() async {
    try {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final tomorrow =
          DateTime(now.year, now.month, now.day + 1);

      final models = await isar.taskModels.where().findAll();

      // Manual filtering for date range
      final filtered = models
          .where((m) {
            final dueDate = m.dueDate;
            return dueDate.isAfter(today) && dueDate.isBefore(tomorrow);
          })
          .map((m) => m.toEntity())
          .toList();

      filtered.sort((a, b) => a.dueDate.compareTo(b.dueDate));


      return Right(filtered);
    } catch (e) {

      return Left(StorageFailure(
          message: 'Failed to fetch tasks due today: $e'));
    }
  }

  @override
  Future<Either<Failure, List<Task>>> getTasksDueThisWeek() async {
    try {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final nextWeek = today.add(const Duration(days: 7));

      final models = await isar.taskModels.where().findAll();

      // Manual filtering for week range
      final filtered = models
          .where((m) {
            final dueDate = m.dueDate;
            return !dueDate.isBefore(today) && dueDate.isBefore(nextWeek);
          })
          .map((m) => m.toEntity())
          .toList();

      filtered.sort((a, b) => a.dueDate.compareTo(b.dueDate));


      return Right(filtered);
    } catch (e) {

      return Left(StorageFailure(
          message: 'Failed to fetch tasks due this week: $e'));
    }
  }

  @override
  Future<Either<Failure, List<Task>>> getTasksByPriority(
      TaskPriority priority) async {
    try {
      final priorityString = _taskPriorityToString(priority);
      final models = await isar.taskModels.where().findAll();

      // Manual filtering
      final filtered = models
          .where((m) => m.priority == priorityString)
          .map((m) => m.toEntity())
          .toList();

      filtered.sort((a, b) => a.dueDate.compareTo(b.dueDate));


      return Right(filtered);
    } catch (e) {

      return Left(StorageFailure(
          message: 'Failed to fetch tasks by priority: $e'));
    }
  }

  // ============ UPDATE ============

  @override
  Future<Either<Failure, Task>> updateTask(Task task) async {
    try {
      final model = TaskModel.fromEntity(task);

      await isar.writeTxn(() async {
        await isar.taskModels.put(model);
      });

      return Right(task);
    } catch (e) {

      return Left(StorageFailure(message: 'Failed to update task: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> completeTask(String taskId) async {
    try {
      final model = await isar.taskModels.get(taskId.hashCode);

      if (model == null) {
        return Left(StorageFailure(message: 'Task not found'));
      }

      final now = DateTime.now();
      final updatedModel = model.copyWith(
        isCompleted: true,
        completedAt: now,
        status: 'completed',
        updatedAt: now,
      );

      await isar.writeTxn(() async {
        await isar.taskModels.put(updatedModel);
      });

      return const Right(null);
    } catch (e) {

      return Left(StorageFailure(message: 'Failed to complete task: $e'));
    }
  }

  // ============ DELETE ============

  @override
  Future<Either<Failure, void>> deleteTask(String taskId) async {
    try {
      await isar.writeTxn(() async {
        await isar.taskModels.delete(taskId.hashCode);
      });

      return const Right(null);
    } catch (e) {

      return Left(StorageFailure(message: 'Failed to delete task: $e'));
    }
  }

  // ============ HABITS ============

  @override
  Future<Either<Failure, List<Task>>> getHabits() async {
    try {
      final models = await isar.taskModels.where().findAll();

      // Filter for habits
      final habits = models
          .where((m) => m.isHabit == true)
          .map((m) => m.toEntity())
          .toList();


      return Right(habits);
    } catch (e) {

      return Left(StorageFailure(message: 'Failed to fetch habits: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> logHabitCompletion(String habitId) async {
    try {
      final model = await isar.taskModels.get(habitId.hashCode);

      if (model == null) {
        return Left(StorageFailure(message: 'Habit not found'));
      }

      if (model.isHabit != true) {
        return Left(StorageFailure(message: 'Task is not a habit'));
      }

      final now = DateTime.now();
      final completionHistory = List<DateTime>.from(model.completionHistory ?? []);

      // Check if already completed today
      if (completionHistory.isNotEmpty) {
        final lastCompletion = completionHistory.last;
        final today = DateTime(now.year, now.month, now.day);
        final lastCompletionDate = DateTime(
          lastCompletion.year,
          lastCompletion.month,
          lastCompletion.day,
        );

        if (lastCompletionDate == today) {

          return const Right(null);
        }
      }

      // Add completion
      completionHistory.add(now);

      // Calculate streak
      final currentStreak = _calculateStreak(completionHistory);
      final longestStreak =
          (model.longestStreak ?? 0) > currentStreak ? model.longestStreak : currentStreak;

      final updatedModel = model.copyWith(
        completionHistory: completionHistory,
        currentStreak: currentStreak,
        longestStreak: longestStreak,
        updatedAt: now,
      );

      await isar.writeTxn(() async {
        await isar.taskModels.put(updatedModel);
      });

      return const Right(null);
    } catch (e) {

      return Left(StorageFailure(
          message: 'Failed to log habit completion: $e'));
    }
  }

  @override
  Future<Either<Failure, Map<String, int>>> getStreakStats() async {
    try {
      final models = await isar.taskModels.where().findAll();
      final habits = models.where((m) => m.isHabit == true).toList();

      int totalCurrentStreak = 0;
      int maxStreak = 0;
      int completedToday = 0;

      final today = DateTime.now();
      final todayDate = DateTime(today.year, today.month, today.day);

      for (var habit in habits) {
        totalCurrentStreak += habit.currentStreak ?? 0;
        maxStreak = maxStreak > (habit.longestStreak ?? 0)
            ? maxStreak
            : habit.longestStreak ?? 0;

        if ((habit.completionHistory ?? []).isNotEmpty) {
          final lastCompletion = habit.completionHistory!.last;
          final lastCompletionDate = DateTime(
            lastCompletion.year,
            lastCompletion.month,
            lastCompletion.day,
          );

          if (lastCompletionDate == todayDate) {
            completedToday++;
          }
        }
      }


      return Right({
        'totalCurrentStreak': totalCurrentStreak,
        'maxStreak': maxStreak,
        'completedToday': completedToday,
        'totalHabits': habits.length,
      });
    } catch (e) {

      return Left(StorageFailure(message: 'Failed to fetch streak stats: $e'));
    }
  }

  // ============ HELPERS ============

  int _calculateStreak(List<DateTime> completionHistory) {
    if (completionHistory.isEmpty) return 0;

    int streak = 1;

    for (int i = completionHistory.length - 1; i > 0; i--) {
      final current = DateTime(
        completionHistory[i].year,
        completionHistory[i].month,
        completionHistory[i].day,
      );
      final previous = DateTime(
        completionHistory[i - 1].year,
        completionHistory[i - 1].month,
        completionHistory[i - 1].day,
      );

      final diff = current.difference(previous).inDays;

      if (diff == 1) {
        streak++;
      } else {
        break;
      }
    }

    return streak;
  }

  String _taskStatusToString(TaskStatus status) {
    switch (status) {
      case TaskStatus.active:
        return 'active';
      case TaskStatus.completed:
        return 'completed';
      case TaskStatus.archived:
        return 'archived';
    }
  }

  String _taskPriorityToString(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.low:
        return 'low';
      case TaskPriority.medium:
        return 'medium';
      case TaskPriority.high:
        return 'high';
    }
  }
}
