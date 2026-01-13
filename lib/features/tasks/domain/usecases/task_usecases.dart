import 'package:dartz/dartz.dart' hide Task;
import 'package:equatable/equatable.dart';
import 'package:life_os/core/errors/failures.dart';
import 'package:life_os/features/tasks/domain/entities/task.dart';
import 'package:life_os/features/tasks/domain/repositories/task_repository.dart';

// ============ CREATE TASK USE CASE ============

class CreateTaskParams extends Equatable {
  final String title;
  final String description;
  final DateTime dueDate;
  final int priority;
  final bool hasReminder;
  final List<DateTime> reminderTimes;
  final List<String> tags;
  final bool isHabit;

  const CreateTaskParams({
    required this.title,
    required this.description,
    required this.dueDate,
    required this.priority,
    this.hasReminder = false,
    this.reminderTimes = const [],
    this.tags = const [],
    this.isHabit = false,
  });

  @override
  List<Object?> get props => [
        title,
        description,
        dueDate,
        priority,
        hasReminder,
        reminderTimes,
        tags,
        isHabit,
      ];
}

class CreateTaskUseCase {
  final TaskRepository repository;

  CreateTaskUseCase(this.repository);

  Future<Either<Failure, Task>> call(CreateTaskParams params) async {
    // Validation
    if (params.title.isEmpty) {
      return Left(ValidationFailure(message: 'Task title cannot be empty'));
    }

    if (params.dueDate.isBefore(DateTime.now())) {
      return Left(ValidationFailure(message: 'Due date must be in the future'));
    }

    if (params.priority < 1 || params.priority > 3) {
      return Left(ValidationFailure(message: 'Priority must be 1, 2, or 3'));
    }

    try {
      final now = DateTime.now();
      final task = Task(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: params.title,
        description: params.description,
        dueDate: params.dueDate,
        createdAt: now,
        updatedAt: now,
        isCompleted: false,
        completedAt: null,
        priority: _priorityToEnum(params.priority),
        reminderTimes: params.reminderTimes,
        hasReminder: params.hasReminder,
        tags: params.tags,
        status: TaskStatus.active,
        isHabit: params.isHabit,
        habitFrequency: params.isHabit ? HabitFrequency.daily : null,
        currentStreak: params.isHabit ? 0 : null,
        longestStreak: params.isHabit ? 0 : null,
        completionHistory: params.isHabit ? [] : null,
      );

      return await repository.createTask(task);
    } catch (e) {
      return Left(
          ValidationFailure(message: 'Error creating task: ${e.toString()}'));
    }
  }

  TaskPriority _priorityToEnum(int priority) {
    switch (priority) {
      case 1:
        return TaskPriority.low;
      case 2:
        return TaskPriority.medium;
      case 3:
        return TaskPriority.high;
      default:
        return TaskPriority.medium;
    }
  }
}

// ============ GET TASKS USE CASE ============

class GetTasksUseCase {
  final TaskRepository repository;

  GetTasksUseCase(this.repository);

  Future<Either<Failure, List<Task>>> call() async {
    return await repository.getAllTasks();
  }
}

// ============ GET TASKS DUE TODAY USE CASE ============

class GetTasksDueTodayUseCase {
  final TaskRepository repository;

  GetTasksDueTodayUseCase(this.repository);

  Future<Either<Failure, List<Task>>> call() async {
    return await repository.getTasksDueToday();
  }
}

// ============ COMPLETE TASK USE CASE ============

class CompleteTaskUseCase {
  final TaskRepository repository;

  CompleteTaskUseCase(this.repository);

  Future<Either<Failure, void>> call(String taskId) async {
    if (taskId.isEmpty) {
      return Left(ValidationFailure(message: 'Task ID cannot be empty'));
    }

    return await repository.completeTask(taskId);
  }
}

// ============ GET HABITS USE CASE ============

class GetHabitsUseCase {
  final TaskRepository repository;

  GetHabitsUseCase(this.repository);

  Future<Either<Failure, List<Task>>> call() async {
    return await repository.getHabits();
  }
}

// ============ LOG HABIT COMPLETION USE CASE ============

class LogHabitCompletionUseCase {
  final TaskRepository repository;

  LogHabitCompletionUseCase(this.repository);

  Future<Either<Failure, void>> call(String habitId) async {
    if (habitId.isEmpty) {
      return Left(ValidationFailure(message: 'Habit ID cannot be empty'));
    }

    return await repository.logHabitCompletion(habitId);
  }
}

// ============ GET STREAK STATS USE CASE ============

class GetStreakStatsUseCase {
  final TaskRepository repository;

  GetStreakStatsUseCase(this.repository);

  Future<Either<Failure, Map<String, int>>> call() async {
    return await repository.getStreakStats();
  }
}
