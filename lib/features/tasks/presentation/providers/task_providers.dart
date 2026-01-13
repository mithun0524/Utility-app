import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_os/core/providers/isar_provider.dart';
import 'package:life_os/features/tasks/data/repositories/task_repository_impl.dart';
import 'package:life_os/features/tasks/domain/entities/task.dart';
import 'package:life_os/features/tasks/domain/repositories/task_repository.dart';
import 'package:life_os/features/tasks/domain/usecases/task_usecases.dart';

// ============ REPOSITORY PROVIDERS ============

final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  final isar = ref.watch(isarProvider);

  return TaskRepositoryImpl(
    isar: isar,
  );
});

// ============ USE CASE PROVIDERS ============

final createTaskUseCaseProvider = Provider((ref) {
  return CreateTaskUseCase(ref.watch(taskRepositoryProvider));
});

final getTasksUseCaseProvider = Provider((ref) {
  return GetTasksUseCase(ref.watch(taskRepositoryProvider));
});

final getTasksDueTodayUseCaseProvider = Provider((ref) {
  return GetTasksDueTodayUseCase(ref.watch(taskRepositoryProvider));
});

final completeTaskUseCaseProvider = Provider((ref) {
  return CompleteTaskUseCase(ref.watch(taskRepositoryProvider));
});

final getHabitsUseCaseProvider = Provider((ref) {
  return GetHabitsUseCase(ref.watch(taskRepositoryProvider));
});

final logHabitCompletionUseCaseProvider = Provider((ref) {
  return LogHabitCompletionUseCase(ref.watch(taskRepositoryProvider));
});

final getStreakStatsUseCaseProvider = Provider((ref) {
  return GetStreakStatsUseCase(ref.watch(taskRepositoryProvider));
});

// ============ STATE NOTIFIERS ============

class TasksNotifier extends StateNotifier<AsyncValue<List<Task>>> {
  final GetTasksUseCase getTasksUseCase;
  final GetTasksDueTodayUseCase getTasksDueTodayUseCase;
  final CompleteTaskUseCase completeTaskUseCase;

  TasksNotifier({
    required this.getTasksUseCase,
    required this.getTasksDueTodayUseCase,
    required this.completeTaskUseCase,
  }) : super(const AsyncValue.loading()) {
    loadTasks();
  }

  Future<void> loadTasks() async {
    state = const AsyncValue.loading();
    final result = await getTasksUseCase();

    result.fold(
      (failure) {
        state = AsyncValue.error(failure.message, StackTrace.current);
      },
      (tasks) {
        state = AsyncValue.data(tasks);
      },
    );
  }

  Future<void> loadTasksForToday() async {
    state = const AsyncValue.loading();
    final result = await getTasksDueTodayUseCase();

    result.fold(
      (failure) {
        state = AsyncValue.error(failure.message, StackTrace.current);
      },
      (tasks) {
        state = AsyncValue.data(tasks);
      },
    );
  }

  Future<void> completeTask(String taskId) async {
    final result = await completeTaskUseCase(taskId);

    result.fold(
      (failure) {
        state = AsyncValue.error(failure.message, StackTrace.current);
      },
      (_) {
        // Refresh tasks after completion
        loadTasks();
      },
    );
  }
}

final tasksProvider =
    StateNotifierProvider<TasksNotifier, AsyncValue<List<Task>>>((ref) {
  return TasksNotifier(
    getTasksUseCase: ref.watch(getTasksUseCaseProvider),
    getTasksDueTodayUseCase: ref.watch(getTasksDueTodayUseCaseProvider),
    completeTaskUseCase: ref.watch(completeTaskUseCaseProvider),
  );
});

// ============ CREATION STATE ============

class TaskCreationNotifier extends StateNotifier<AsyncValue<void>> {
  final CreateTaskUseCase createTaskUseCase;
  final Ref ref;

  TaskCreationNotifier({
    required this.createTaskUseCase,
    required this.ref,
  }) : super(const AsyncValue.data(null));

  Future<void> createTask(CreateTaskParams params) async {
    state = const AsyncValue.loading();

    final result = await createTaskUseCase(params);

    result.fold(
      (failure) {
        state = AsyncValue.error(failure.message, StackTrace.current);
      },
      (task) {
        state = const AsyncValue.data(null);
        // Reload tasks after creation
        ref.read(tasksProvider.notifier).loadTasks();
      },
    );
  }
}

final taskCreationProvider =
    StateNotifierProvider<TaskCreationNotifier, AsyncValue<void>>((ref) {
  return TaskCreationNotifier(
    createTaskUseCase: ref.watch(createTaskUseCaseProvider),
    ref: ref,
  );
});

// ============ HABITS STATE ============

class HabitsNotifier extends StateNotifier<AsyncValue<List<Task>>> {
  final GetHabitsUseCase getHabitsUseCase;
  final LogHabitCompletionUseCase logHabitCompletionUseCase;

  HabitsNotifier({
    required this.getHabitsUseCase,
    required this.logHabitCompletionUseCase,
  }) : super(const AsyncValue.loading()) {
    loadHabits();
  }

  Future<void> loadHabits() async {
    state = const AsyncValue.loading();
    final result = await getHabitsUseCase();

    result.fold(
      (failure) {
        state = AsyncValue.error(failure.message, StackTrace.current);
      },
      (habits) {
        state = AsyncValue.data(habits);
      },
    );
  }

  Future<void> logCompletion(String habitId) async {
    final result = await logHabitCompletionUseCase(habitId);

    result.fold(
      (failure) {
        state = AsyncValue.error(failure.message, StackTrace.current);
      },
      (_) {
        // Refresh habits after logging
        loadHabits();
      },
    );
  }
}

final habitsProvider =
    StateNotifierProvider<HabitsNotifier, AsyncValue<List<Task>>>((ref) {
  return HabitsNotifier(
    getHabitsUseCase: ref.watch(getHabitsUseCaseProvider),
    logHabitCompletionUseCase: ref.watch(logHabitCompletionUseCaseProvider),
  );
});

// ============ STREAK STATS ============

final streakStatsProvider = FutureProvider<Map<String, int>>((ref) async {
  final result = await ref.watch(getStreakStatsUseCaseProvider)();

  return result.fold(
    (failure) => {
      'totalCurrentStreak': 0,
      'maxStreak': 0,
      'completedToday': 0,
      'totalHabits': 0,
    },
    (stats) => stats,
  );
});

// ============ FILTERS ============

class TaskFilterNotifier extends StateNotifier<TaskFilter> {
  TaskFilterNotifier()
      : super(TaskFilter(
          status: TaskStatus.active,
          priority: null,
          showHabitsOnly: false,
        ));

  void updateStatus(TaskStatus status) {
    state = state.copyWith(status: status);
  }

  void updatePriority(TaskPriority? priority) {
    state = state.copyWith(priority: priority);
  }

  void toggleHabitsOnly() {
    state = state.copyWith(showHabitsOnly: !state.showHabitsOnly);
  }

  void reset() {
    state = TaskFilter(
      status: TaskStatus.active,
      priority: null,
      showHabitsOnly: false,
    );
  }
}

class TaskFilter {
  final TaskStatus status;
  final TaskPriority? priority;
  final bool showHabitsOnly;

  TaskFilter({
    required this.status,
    this.priority,
    required this.showHabitsOnly,
  });

  TaskFilter copyWith({
    TaskStatus? status,
    TaskPriority? priority,
    bool? showHabitsOnly,
  }) {
    return TaskFilter(
      status: status ?? this.status,
      priority: priority ?? this.priority,
      showHabitsOnly: showHabitsOnly ?? this.showHabitsOnly,
    );
  }
}

final taskFilterProvider =
    StateNotifierProvider<TaskFilterNotifier, TaskFilter>((ref) {
  return TaskFilterNotifier();
});

// ============ FILTERED TASKS ============

final filteredTasksProvider =
    Provider<AsyncValue<List<Task>>>((ref) {
  final tasksAsync = ref.watch(tasksProvider);
  final filter = ref.watch(taskFilterProvider);

  return tasksAsync.when(
    loading: () => const AsyncValue.loading(),
    error: (err, st) => AsyncValue.error(err, st),
    data: (tasks) {
      var filtered = tasks.where((task) {
        // Filter by status
        if (task.status != filter.status) return false;

        // Filter by priority
        if (filter.priority != null && task.priority != filter.priority) {
          return false;
        }

        // Filter by habits
        if (filter.showHabitsOnly && !task.isHabit) return false;

        return true;
      }).toList();

      // Sort by due date
      filtered.sort((a, b) => a.dueDate.compareTo(b.dueDate));

      return AsyncValue.data(filtered);
    },
  );
});
