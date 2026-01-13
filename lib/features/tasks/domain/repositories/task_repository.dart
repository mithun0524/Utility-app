import 'package:dartz/dartz.dart' hide Task;
import 'package:life_os/core/errors/failures.dart';
import 'package:life_os/features/tasks/domain/entities/task.dart';

abstract class TaskRepository {
  // CRUD Operations
  Future<Either<Failure, Task>> createTask(Task task);
  Future<Either<Failure, Task?>> getTaskById(String id);
  Future<Either<Failure, List<Task>>> getAllTasks();
  Future<Either<Failure, List<Task>>> getTasksByStatus(TaskStatus status);
  Future<Either<Failure, Task>> updateTask(Task task);
  Future<Either<Failure, void>> deleteTask(String id);
  Future<Either<Failure, void>> completeTask(String id);

  // Query Operations
  Future<Either<Failure, List<Task>>> getTasksDueToday();
  Future<Either<Failure, List<Task>>> getTasksDueThisWeek();
  Future<Either<Failure, List<Task>>> getTasksByPriority(TaskPriority priority);

  // Habit Operations
  Future<Either<Failure, List<Task>>> getHabits();
  Future<Either<Failure, void>> logHabitCompletion(String habitId);
  Future<Either<Failure, Map<String, int>>> getStreakStats();
}
