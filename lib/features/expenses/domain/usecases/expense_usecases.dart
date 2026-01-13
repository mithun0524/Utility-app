import 'package:dartz/dartz.dart';
import 'package:life_os/core/errors/failures.dart';
import 'package:life_os/features/expenses/domain/repositories/expense_repository.dart';

/// Get balance summary for a group
/// Shows who owes whom and how much
class GetGroupBalancesUseCase {
  final ExpenseRepository repository;

  GetGroupBalancesUseCase(this.repository);

  /// Execute: Get balance summary
  /// Returns: Map<userId, balance>
  /// Positive balance = user is owed money
  /// Negative balance = user owes money
  Future<Either<Failure, Map<String, double>>> call(String groupId) {
    return repository.getGroupBalances(groupId);
  }
}

/// Get all expenses for a group
class GetGroupExpensesUseCase {
  final ExpenseRepository repository;

  GetGroupExpensesUseCase(this.repository);

  Future<Either<Failure, List<dynamic>>> call(String groupId) {
    return repository.getGroupExpenses(groupId).then(
      (either) => either.fold(
        (failure) => Left(failure),
        (expenses) => Right(expenses),
      ),
    );
  }
}

/// Get pending settlements for current user
class GetPendingSettlementsUseCase {
  final ExpenseRepository repository;

  GetPendingSettlementsUseCase(this.repository);

  Future<Either<Failure, List<dynamic>>> call(String userId) {
    return repository.getPendingSettlements(userId).then(
      (either) => either.fold(
        (failure) => Left(failure),
        (settlements) => Right(settlements),
      ),
    );
  }
}
