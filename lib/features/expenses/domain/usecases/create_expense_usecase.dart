import 'package:dartz/dartz.dart';
import 'package:uuid/uuid.dart';
import 'package:life_os/core/errors/failures.dart';
import 'package:life_os/features/expenses/domain/entities/expense.dart';

/// Business logic for creating an expense with split calculation
class CreateExpenseUseCase {
  /// Input parameters for creating expense
  CreateExpenseParams params;

  CreateExpenseUseCase(this.params);

  /// Execute: Create expense with validated split
  /// Returns: Expense entity ready for repository
  Either<Failure, Expense> call() {
    try {
      // Validate
      if (params.amount <= 0) {
        return Left(ValidationFailure(message: 'Amount must be greater than 0'));
      }
      if (params.splitBetween.isEmpty) {
        return Left(ValidationFailure(message: 'At least one person must be in the split'));
      }
      if (!params.splitBetween.contains(params.paidBy)) {
        return Left(ValidationFailure(message: 'Person who paid must be in the split'));
      }

      // Calculate split amounts
      final splitAmounts = _calculateSplit(
        amount: params.amount,
        splitBetween: params.splitBetween,
        splitType: params.splitType,
        customAmounts: params.customAmounts,
        percentages: params.percentages,
      );

      if (splitAmounts.isEmpty) {
        return Left(ValidationFailure(message: 'Failed to calculate split amounts'));
      }

      // Create expense entity
      final now = DateTime.now();
      final expense = Expense(
        id: const Uuid().v4(),
        groupId: params.groupId,
        amount: params.amount,
        paidBy: params.paidBy,
        category: params.category,
        description: params.description,
        splitBetween: params.splitBetween,
        splitAmounts: splitAmounts,
        createdAt: now,
        updatedAt: now,
      );

      return Right(expense);
    } catch (e) {
      return Left(ValidationFailure(message: 'Error creating expense: $e'));
    }
  }

  /// Calculate split amounts based on split type
  Map<String, double> _calculateSplit({
    required double amount,
    required List<String> splitBetween,
    required String splitType, // 'equal', 'custom', 'percentage'
    Map<String, double>? customAmounts,
    Map<String, double>? percentages,
  }) {
    final result = <String, double>{};

    switch (splitType) {
      case 'equal':
        final perPerson = amount / splitBetween.length;
        for (var userId in splitBetween) {
          result[userId] = double.parse(perPerson.toStringAsFixed(2));
        }
        break;

      case 'custom':
        if (customAmounts == null) return {};
        // Validate total
        final total = customAmounts.values.fold<double>(0, (a, b) => a + b);
        if ((total - amount).abs() > 0.01) {
          return {}; // Total doesn't match
        }
        result.addAll(customAmounts);
        break;

      case 'percentage':
        if (percentages == null) return {};
        // Validate total percentage
        final totalPercent = percentages.values.fold<double>(0, (a, b) => a + b);
        if ((totalPercent - 100).abs() > 0.01) {
          return {}; // Total percentage not 100
        }
        for (var userId in percentages.keys) {
          final share = (amount * percentages[userId]!) / 100;
          result[userId] = double.parse(share.toStringAsFixed(2));
        }
        break;

      default:
        return {};
    }

    return result;
  }
}

/// Parameters for CreateExpenseUseCase
class CreateExpenseParams {
  final String groupId;
  final double amount;
  final String paidBy;
  final String category;
  final String description;
  final List<String> splitBetween;
  final String splitType; // 'equal', 'custom', 'percentage'
  final Map<String, double>? customAmounts; // For 'custom' split
  final Map<String, double>? percentages; // For 'percentage' split

  CreateExpenseParams({
    required this.groupId,
    required this.amount,
    required this.paidBy,
    required this.category,
    required this.description,
    required this.splitBetween,
    required this.splitType,
    this.customAmounts,
    this.percentages,
  });
}
