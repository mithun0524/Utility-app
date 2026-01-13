import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_os/core/providers/isar_provider.dart';
import 'package:life_os/features/reminders/data/repositories/reminder_repository_impl.dart';
import 'package:life_os/features/reminders/domain/entities/reminder.dart';
import 'package:life_os/features/reminders/domain/repositories/reminder_repository.dart';
import 'package:life_os/features/reminders/domain/usecases/reminder_usecases.dart';

// ===========================
// REPOSITORY PROVIDER
// ===========================

final reminderRepositoryProvider = Provider<ReminderRepository>((ref) {
  final isar = ref.watch(isarProvider);
  return ReminderRepositoryImpl(isar: isar);
});

// ===========================
// USE CASE PROVIDERS
// ===========================

final createReminderUseCaseProvider = Provider<CreateReminderUseCase>((ref) {
  final repository = ref.watch(reminderRepositoryProvider);
  return CreateReminderUseCase(repository);
});

final getRemindersUseCaseProvider = Provider<GetRemindersUseCase>((ref) {
  final repository = ref.watch(reminderRepositoryProvider);
  return GetRemindersUseCase(repository);
});

final getUpcomingRemindersUseCaseProvider = Provider<GetUpcomingRemindersUseCase>((ref) {
  final repository = ref.watch(reminderRepositoryProvider);
  return GetUpcomingRemindersUseCase(repository);
});

final getOverdueRemindersUseCaseProvider = Provider<GetOverdueRemindersUseCase>((ref) {
  final repository = ref.watch(reminderRepositoryProvider);
  return GetOverdueRemindersUseCase(repository);
});

final searchRemindersUseCaseProvider = Provider<SearchRemindersUseCase>((ref) {
  final repository = ref.watch(reminderRepositoryProvider);
  return SearchRemindersUseCase(repository);
});

final updateReminderUseCaseProvider = Provider<UpdateReminderUseCase>((ref) {
  final repository = ref.watch(reminderRepositoryProvider);
  return UpdateReminderUseCase(repository);
});

final deleteReminderUseCaseProvider = Provider<DeleteReminderUseCase>((ref) {
  final repository = ref.watch(reminderRepositoryProvider);
  return DeleteReminderUseCase(repository);
});

final completeReminderUseCaseProvider = Provider<CompleteReminderUseCase>((ref) {
  final repository = ref.watch(reminderRepositoryProvider);
  return CompleteReminderUseCase(repository);
});

final snoozeReminderUseCaseProvider = Provider<SnoozeReminderUseCase>((ref) {
  final repository = ref.watch(reminderRepositoryProvider);
  return SnoozeReminderUseCase(repository);
});

final archiveReminderUseCaseProvider = Provider<ArchiveReminderUseCase>((ref) {
  final repository = ref.watch(reminderRepositoryProvider);
  return ArchiveReminderUseCase(repository);
});

// ===========================
// STATE NOTIFIERS
// ===========================

/// Manages the list of all reminders
class RemindersNotifier extends StateNotifier<AsyncValue<List<Reminder>>> {
  final GetRemindersUseCase _getRemindersUseCase;

  RemindersNotifier(this._getRemindersUseCase) : super(const AsyncValue.loading()) {
    loadReminders();
  }

  Future<void> loadReminders() async {
    state = const AsyncValue.loading();
    final result = await _getRemindersUseCase.call();
    
    result.fold(
      (failure) => state = AsyncValue.error(failure.message, StackTrace.current),
      (reminders) => state = AsyncValue.data(reminders),
    );
  }

  void refresh() => loadReminders();
}

final remindersNotifierProvider = StateNotifierProvider<RemindersNotifier, AsyncValue<List<Reminder>>>((ref) {
  final getRemindersUseCase = ref.watch(getRemindersUseCaseProvider);
  return RemindersNotifier(getRemindersUseCase);
});

/// Manages upcoming reminders (next 24 hours)
class UpcomingRemindersNotifier extends StateNotifier<AsyncValue<List<Reminder>>> {
  final GetUpcomingRemindersUseCase _getUpcomingRemindersUseCase;

  UpcomingRemindersNotifier(this._getUpcomingRemindersUseCase) : super(const AsyncValue.loading()) {
    loadUpcomingReminders();
  }

  Future<void> loadUpcomingReminders() async {
    state = const AsyncValue.loading();
    final result = await _getUpcomingRemindersUseCase.call();
    
    result.fold(
      (failure) => state = AsyncValue.error(failure.message, StackTrace.current),
      (reminders) => state = AsyncValue.data(reminders),
    );
  }

  void refresh() => loadUpcomingReminders();
}

final upcomingRemindersNotifierProvider = StateNotifierProvider<UpcomingRemindersNotifier, AsyncValue<List<Reminder>>>((ref) {
  final getUpcomingRemindersUseCase = ref.watch(getUpcomingRemindersUseCaseProvider);
  return UpcomingRemindersNotifier(getUpcomingRemindersUseCase);
});

/// Manages overdue reminders
class OverdueRemindersNotifier extends StateNotifier<AsyncValue<List<Reminder>>> {
  final GetOverdueRemindersUseCase _getOverdueRemindersUseCase;

  OverdueRemindersNotifier(this._getOverdueRemindersUseCase) : super(const AsyncValue.loading()) {
    loadOverdueReminders();
  }

  Future<void> loadOverdueReminders() async {
    state = const AsyncValue.loading();
    final result = await _getOverdueRemindersUseCase.call();
    
    result.fold(
      (failure) => state = AsyncValue.error(failure.message, StackTrace.current),
      (reminders) => state = AsyncValue.data(reminders),
    );
  }

  void refresh() => loadOverdueReminders();
}

final overdueRemindersNotifierProvider = StateNotifierProvider<OverdueRemindersNotifier, AsyncValue<List<Reminder>>>((ref) {
  final getOverdueRemindersUseCase = ref.watch(getOverdueRemindersUseCaseProvider);
  return OverdueRemindersNotifier(getOverdueRemindersUseCase);
});

/// Manages reminder search
class ReminderSearchNotifier extends StateNotifier<AsyncValue<List<Reminder>>> {
  final SearchRemindersUseCase _searchRemindersUseCase;
  String _currentQuery = '';

  ReminderSearchNotifier(this._searchRemindersUseCase) : super(const AsyncValue.data([]));

  Future<void> search(String query) async {
    _currentQuery = query;
    
    if (query.trim().isEmpty) {
      state = const AsyncValue.data([]);
      return;
    }

    state = const AsyncValue.loading();
    final result = await _searchRemindersUseCase.call(query);
    
    result.fold(
      (failure) => state = AsyncValue.error(failure.message, StackTrace.current),
      (reminders) => state = AsyncValue.data(reminders),
    );
  }

  void clearSearch() {
    _currentQuery = '';
    state = const AsyncValue.data([]);
  }

  String get currentQuery => _currentQuery;
}

final reminderSearchNotifierProvider = StateNotifierProvider<ReminderSearchNotifier, AsyncValue<List<Reminder>>>((ref) {
  final searchRemindersUseCase = ref.watch(searchRemindersUseCaseProvider);
  return ReminderSearchNotifier(searchRemindersUseCase);
});

/// Manages reminder creation/update state
class ReminderFormNotifier extends StateNotifier<AsyncValue<void>> {
  final CreateReminderUseCase _createReminderUseCase;
  final UpdateReminderUseCase _updateReminderUseCase;

  ReminderFormNotifier(this._createReminderUseCase, this._updateReminderUseCase) : super(const AsyncValue.data(null));

  Future<bool> createReminder({
    required String title,
    required DateTime reminderTime,
    required ReminderType type,
    String? description,
    DateTime? scheduledTime,
    double? latitude,
    double? longitude,
    double? radius,
    bool? isRecurring,
    String? recurrenceRule,
    bool? showNotification,
  }) async {
    state = const AsyncValue.loading();

    final params = CreateReminderParams(
      title: title,
      description: description ?? '',
      reminderTime: reminderTime,
      type: type,
      scheduledTime: scheduledTime,
      latitude: latitude,
      longitude: longitude,
      radius: radius,
      isRecurring: isRecurring ?? false,
      recurrenceRule: recurrenceRule,
      showNotification: showNotification ?? true,
    );

    final result = await _createReminderUseCase.call(params);

    return result.fold(
      (failure) {
        state = AsyncValue.error(failure.message, StackTrace.current);
        return false;
      },
      (_) {
        state = const AsyncValue.data(null);
        return true;
      },
    );
  }

  Future<bool> updateReminder(Reminder reminder) async {
    state = const AsyncValue.loading();
    final result = await _updateReminderUseCase.call(reminder);

    return result.fold(
      (failure) {
        state = AsyncValue.error(failure.message, StackTrace.current);
        return false;
      },
      (_) {
        state = const AsyncValue.data(null);
        return true;
      },
    );
  }
}

final reminderFormNotifierProvider = StateNotifierProvider<ReminderFormNotifier, AsyncValue<void>>((ref) {
  final createReminderUseCase = ref.watch(createReminderUseCaseProvider);
  final updateReminderUseCase = ref.watch(updateReminderUseCaseProvider);
  return ReminderFormNotifier(createReminderUseCase, updateReminderUseCase);
});

// ===========================
// FILTER PROVIDERS
// ===========================

/// Reminder filter state
class ReminderFilterState {
  final ReminderStatus? statusFilter;
  final ReminderType? typeFilter;

  const ReminderFilterState({
    this.statusFilter,
    this.typeFilter,
  });

  ReminderFilterState copyWith({
    ReminderStatus? statusFilter,
    ReminderType? typeFilter,
    bool clearStatus = false,
    bool clearType = false,
  }) {
    return ReminderFilterState(
      statusFilter: clearStatus ? null : (statusFilter ?? this.statusFilter),
      typeFilter: clearType ? null : (typeFilter ?? this.typeFilter),
    );
  }
}

class ReminderFilterNotifier extends StateNotifier<ReminderFilterState> {
  ReminderFilterNotifier() : super(const ReminderFilterState());

  void setStatusFilter(ReminderStatus? status) {
    state = state.copyWith(statusFilter: status, clearStatus: status == null);
  }

  void setTypeFilter(ReminderType? type) {
    state = state.copyWith(typeFilter: type, clearType: type == null);
  }

  void clearFilters() {
    state = const ReminderFilterState();
  }
}

final reminderFilterNotifierProvider = StateNotifierProvider<ReminderFilterNotifier, ReminderFilterState>((ref) {
  return ReminderFilterNotifier();
});

/// Filtered reminders based on current filters
final filteredRemindersProvider = Provider<AsyncValue<List<Reminder>>>((ref) {
  final remindersAsync = ref.watch(remindersNotifierProvider);
  final filters = ref.watch(reminderFilterNotifierProvider);

  return remindersAsync.whenData((reminders) {
    var filtered = reminders;

    // Apply status filter
    if (filters.statusFilter != null) {
      filtered = filtered.where((r) => r.status == filters.statusFilter).toList();
    }

    // Apply type filter
    if (filters.typeFilter != null) {
      filtered = filtered.where((r) => r.type == filters.typeFilter).toList();
    }

    return filtered;
  });
});
