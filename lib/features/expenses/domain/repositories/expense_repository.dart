import 'package:dartz/dartz.dart';
import 'package:life_os/core/errors/failures.dart';
import 'package:life_os/features/expenses/domain/entities/expense.dart';
import 'package:life_os/features/expenses/domain/entities/group.dart';
import 'package:life_os/features/expenses/domain/entities/settlement.dart';

/// Repository Interface for Expenses
/// Defines contract for data operations (local DB & API)
abstract class ExpenseRepository {
  // ============ EXPENSE OPERATIONS ============
  
  /// Create a new expense
  Future<Either<Failure, Expense>> createExpense(Expense expense);

  /// Get expense by ID
  Future<Either<Failure, Expense>> getExpenseById(String id);

  /// Get all expenses for a group
  Future<Either<Failure, List<Expense>>> getGroupExpenses(String groupId);

  /// Get all expenses for current user
  Future<Either<Failure, List<Expense>>> getUserExpenses();

  /// Update expense
  Future<Either<Failure, Expense>> updateExpense(Expense expense);

  /// Delete expense
  Future<Either<Failure, void>> deleteExpense(String id);

  // ============ GROUP OPERATIONS ============

  /// Create a new group
  Future<Either<Failure, Group>> createGroup(Group group);

  /// Get group by ID
  Future<Either<Failure, Group>> getGroupById(String id);

  /// Get all groups for user
  Future<Either<Failure, List<Group>>> getUserGroups();

  /// Update group
  Future<Either<Failure, Group>> updateGroup(Group group);

  /// Delete group
  Future<Either<Failure, void>> deleteGroup(String id);

  // ============ SETTLEMENT OPERATIONS ============

  /// Create settlement
  Future<Either<Failure, Settlement>> createSettlement(Settlement settlement);

  /// Get pending settlements for a user
  Future<Either<Failure, List<Settlement>>> getPendingSettlements(String userId);

  /// Mark settlement as completed
  Future<Either<Failure, Settlement>> markSettlementComplete(String id);

  /// Get balance summary for a group
  /// Returns map: {userId: balance} (positive = owed money, negative = owes money)
  Future<Either<Failure, Map<String, double>>> getGroupBalances(String groupId);
}
