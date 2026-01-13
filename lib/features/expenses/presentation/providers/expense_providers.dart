import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_os/core/providers/isar_provider.dart';
import 'package:life_os/core/services/sync_queue_manager.dart';
import 'package:life_os/features/expenses/data/repositories/expense_repository_impl.dart';
import 'package:life_os/features/expenses/domain/repositories/expense_repository.dart';
import 'package:life_os/features/expenses/domain/usecases/create_expense_usecase.dart';
import 'package:life_os/features/expenses/domain/usecases/expense_usecases.dart';

// ============ REPOSITORY PROVIDER ============

/// Provides the ExpenseRepository implementation
final expenseRepositoryProvider = Provider<ExpenseRepository>((ref) {
  final isar = ref.watch(isarProvider);
  return ExpenseRepositoryImpl(
    isar: isar,
    syncQueue: SyncQueueManager(),
  );
});

// ============ USE CASE PROVIDERS ============

/// Provides CreateExpenseUseCase
final createExpenseUseCaseProvider = Provider<CreateExpenseUseCase>((ref) {
  return CreateExpenseUseCase(CreateExpenseParams(
    groupId: '',
    amount: 0,
    paidBy: '',
    category: '',
    description: '',
    splitBetween: [],
    splitType: 'equal',
  ));
});

/// Provides GetGroupBalancesUseCase
final getGroupBalancesUseCaseProvider = Provider<GetGroupBalancesUseCase>((ref) {
  final repository = ref.watch(expenseRepositoryProvider);
  return GetGroupBalancesUseCase(repository);
});

/// Provides GetGroupExpensesUseCase
final getGroupExpensesUseCaseProvider = Provider<GetGroupExpensesUseCase>((ref) {
  final repository = ref.watch(expenseRepositoryProvider);
  return GetGroupExpensesUseCase(repository);
});

/// Provides GetPendingSettlementsUseCase
final getPendingSettlementsUseCaseProvider = Provider<GetPendingSettlementsUseCase>((ref) {
  final repository = ref.watch(expenseRepositoryProvider);
  return GetPendingSettlementsUseCase(repository);
});

// ============ STATE PROVIDERS ============

/// Provider for fetching all groups for current user
final userGroupsProvider = FutureProvider<List<dynamic>>((ref) async {
  final repository = ref.watch(expenseRepositoryProvider);
  final result = await repository.getUserGroups();
  return result.fold(
    (failure) => [],
    (groups) => groups,
  );
});

/// Provider for fetching expenses of a specific group
final groupExpensesProvider = FutureProvider.family<List<dynamic>, String>((ref, groupId) async {
  final repository = ref.watch(expenseRepositoryProvider);
  final result = await repository.getGroupExpenses(groupId);
  return result.fold(
    (failure) => [],
    (expenses) => expenses,
  );
});

/// Provider for fetching balance summary of a group
final groupBalancesProvider = FutureProvider.family<Map<String, double>, String>((ref, groupId) async {
  final repository = ref.watch(expenseRepositoryProvider);
  final result = await repository.getGroupBalances(groupId);
  return result.fold(
    (failure) => {},
    (balances) => balances,
  );
});

/// Provider for fetching pending settlements
final pendingSettlementsProvider = FutureProvider.family<List<dynamic>, String>((ref, userId) async {
  final repository = ref.watch(expenseRepositoryProvider);
  final result = await repository.getPendingSettlements(userId);
  return result.fold(
    (failure) => [],
    (settlements) => settlements,
  );
});

// ============ STATE NOTIFIER PROVIDERS (for mutations) ============

/// State notifier for managing expense creation
class ExpenseCreationState {
  final bool isLoading;
  final String? error;
  final bool success;

  ExpenseCreationState({
    this.isLoading = false,
    this.error,
    this.success = false,
  });

  ExpenseCreationState copyWith({
    bool? isLoading,
    String? error,
    bool? success,
  }) {
    return ExpenseCreationState(
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      success: success ?? this.success,
    );
  }
}

class ExpenseCreationNotifier extends StateNotifier<ExpenseCreationState> {
  final ExpenseRepository repository;

  ExpenseCreationNotifier(this.repository) : super(ExpenseCreationState());

  /// Create a new expense
  Future<void> createExpense({
    required String groupId,
    required double amount,
    required String paidBy,
    required String category,
    required String description,
    required List<String> splitBetween,
    required String splitType,
    Map<String, double>? customAmounts,
    Map<String, double>? percentages,
  }) async {
    state = state.copyWith(isLoading: true, error: null, success: false);

    try {
      final params = CreateExpenseParams(
        groupId: groupId,
        amount: amount,
        paidBy: paidBy,
        category: category,
        description: description,
        splitBetween: splitBetween,
        splitType: splitType,
        customAmounts: customAmounts,
        percentages: percentages,
      );

      final useCase = CreateExpenseUseCase(params);
      final result = useCase.call();

      result.fold(
        (failure) {
          state = state.copyWith(
            isLoading: false,
            error: failure.message,
            success: false,
          );
        },
        (expense) async {
          final saveResult = await repository.createExpense(expense);
          saveResult.fold(
            (failure) {
              state = state.copyWith(
                isLoading: false,
                error: failure.message,
                success: false,
              );
            },
            (savedExpense) {
              state = state.copyWith(
                isLoading: false,
                error: null,
                success: true,
              );
            },
          );
        },
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Unexpected error: $e',
        success: false,
      );
    }
  }
}

/// Provider for expense creation
final expenseCreationProvider = StateNotifierProvider<ExpenseCreationNotifier, ExpenseCreationState>((ref) {
  final repository = ref.watch(expenseRepositoryProvider);
  return ExpenseCreationNotifier(repository);
});
