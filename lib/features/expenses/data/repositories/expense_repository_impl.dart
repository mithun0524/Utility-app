import 'dart:convert';
import 'package:dartz/dartz.dart';
import 'package:isar/isar.dart';
import 'package:life_os/core/errors/failures.dart';
import 'package:life_os/core/services/sync_queue_manager.dart';
import 'package:life_os/core/utils/logger.dart';
import 'package:life_os/features/expenses/data/models/expense_model.dart';
import 'package:life_os/features/expenses/data/models/group_model.dart';
import 'package:life_os/features/expenses/data/models/settlement_model.dart';
import 'package:life_os/features/expenses/domain/entities/expense.dart';
import 'package:life_os/features/expenses/domain/entities/group.dart';
import 'package:life_os/features/expenses/domain/entities/settlement.dart';
import 'package:life_os/features/expenses/domain/repositories/expense_repository.dart';

/// Implementation of ExpenseRepository
/// Handles all data operations: Local DB (Isar) + Sync Queue
class ExpenseRepositoryImpl implements ExpenseRepository {
  final Isar isar;
  final SyncQueueManager syncQueue;

  ExpenseRepositoryImpl({
    required this.isar,
    required this.syncQueue,
  });

  // ============ EXPENSE OPERATIONS ============

  @override
  Future<Either<Failure, Expense>> createExpense(Expense expense) async {
    try {
      // Convert entity to model
      final model = _expenseToModel(expense);

      // Write to local DB
      await isar.writeTxn(() async {
        await isar.expenseModels.put(model);
      });

      // Add to sync queue
      await syncQueue.enqueue(
        entityType: 'expense',
        entityId: expense.id,
        operation: 'create',
        payload: jsonEncode(_expenseToJson(expense)),
      );

      Logger.info('Expense created: ${expense.id}', tag: 'ExpenseRepository');
      return Right(expense);
    } catch (e) {
      Logger.error('Failed to create expense: $e', tag: 'ExpenseRepository');
      return Left(StorageFailure(message: 'Failed to create expense'));
    }
  }

  @override
  Future<Either<Failure, Expense>> getExpenseById(String id) async {
    try {
      final models = await isar.expenseModels.where().findAll();
      final model = models.firstWhere(
        (item) => item.expenseId == id,
        orElse: () => throw Exception('Not found'),
      );

      return Right(_modelToExpense(model));
    } catch (e) {
      if (e.toString().contains('Not found')) {
        return Left(CacheFailure(message: 'Expense not found'));
      }
      Logger.error('Failed to get expense: $e', tag: 'ExpenseRepository');
      return Left(CacheFailure(message: 'Failed to retrieve expense'));
    }
  }

  @override
  Future<Either<Failure, List<Expense>>> getGroupExpenses(String groupId) async {
    try {
      final models = await isar.expenseModels
          .where()
          .findAll()
          .then((items) => items.where((item) => item.groupId == groupId).toList());

      final expenses = models.map(_modelToExpense).toList();
      return Right(expenses);
    } catch (e) {
      Logger.error('Failed to get group expenses: $e', tag: 'ExpenseRepository');
      return Left(CacheFailure(message: 'Failed to retrieve group expenses'));
    }
  }

  @override
  Future<Either<Failure, List<Expense>>> getUserExpenses() async {
    try {
      final models = await isar.expenseModels.where().findAll();
      final expenses = models.map(_modelToExpense).toList();
      return Right(expenses);
    } catch (e) {
      Logger.error('Failed to get user expenses: $e', tag: 'ExpenseRepository');
      return Left(CacheFailure(message: 'Failed to retrieve user expenses'));
    }
  }

  @override
  Future<Either<Failure, Expense>> updateExpense(Expense expense) async {
    try {
      final model = _expenseToModel(expense);

      await isar.writeTxn(() async {
        await isar.expenseModels.put(model);
      });

      await syncQueue.enqueue(
        entityType: 'expense',
        entityId: expense.id,
        operation: 'update',
        payload: jsonEncode(_expenseToJson(expense)),
      );

      Logger.info('Expense updated: ${expense.id}', tag: 'ExpenseRepository');
      return Right(expense);
    } catch (e) {
      Logger.error('Failed to update expense: $e', tag: 'ExpenseRepository');
      return Left(StorageFailure(message: 'Failed to update expense'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteExpense(String id) async {
    try {
      final models = await isar.expenseModels.where().findAll();
      final model = models.cast<ExpenseModel?>().firstWhere(
        (item) => item?.expenseId == id,
        orElse: () => null,
      );

      if (model != null) {
        await isar.writeTxn(() async {
          await isar.expenseModels.delete(model.id);
        });

        await syncQueue.enqueue(
          entityType: 'expense',
          entityId: id,
          operation: 'delete',
        );

        Logger.info('Expense deleted: $id', tag: 'ExpenseRepository');
      }

      return const Right(null);
    } catch (e) {
      Logger.error('Failed to delete expense: $e', tag: 'ExpenseRepository');
      return Left(StorageFailure(message: 'Failed to delete expense'));
    }
  }

  // ============ GROUP OPERATIONS ============

  @override
  Future<Either<Failure, Group>> createGroup(Group group) async {
    try {
      final model = _groupToModel(group);

      await isar.writeTxn(() async {
        await isar.groupModels.put(model);
      });

      await syncQueue.enqueue(
        entityType: 'group',
        entityId: group.id,
        operation: 'create',
        payload: jsonEncode(_groupToJson(group)),
      );

      Logger.info('Group created: ${group.id}', tag: 'ExpenseRepository');
      return Right(group);
    } catch (e) {
      Logger.error('Failed to create group: $e', tag: 'ExpenseRepository');
      return Left(StorageFailure(message: 'Failed to create group'));
    }
  }

  @override
  Future<Either<Failure, Group>> getGroupById(String id) async {
    try {
      final models = await isar.groupModels.where().findAll();
      final model = models.firstWhere(
        (item) => item.groupId == id,
        orElse: () => throw Exception('Not found'),
      );

      return Right(_modelToGroup(model));
    } catch (e) {
      if (e.toString().contains('Not found')) {
        return Left(CacheFailure(message: 'Group not found'));
      }
      Logger.error('Failed to get group: $e', tag: 'ExpenseRepository');
      return Left(CacheFailure(message: 'Failed to retrieve group'));
    }
  }

  @override
  Future<Either<Failure, List<Group>>> getUserGroups() async {
    try {
      final models = await isar.groupModels.where().findAll();
      final groups = models.map(_modelToGroup).toList();
      return Right(groups);
    } catch (e) {
      Logger.error('Failed to get user groups: $e', tag: 'ExpenseRepository');
      return Left(CacheFailure(message: 'Failed to retrieve groups'));
    }
  }

  @override
  Future<Either<Failure, Group>> updateGroup(Group group) async {
    try {
      final model = _groupToModel(group);

      await isar.writeTxn(() async {
        await isar.groupModels.put(model);
      });

      await syncQueue.enqueue(
        entityType: 'group',
        entityId: group.id,
        operation: 'update',
        payload: jsonEncode(_groupToJson(group)),
      );

      return Right(group);
    } catch (e) {
      Logger.error('Failed to update group: $e', tag: 'ExpenseRepository');
      return Left(StorageFailure(message: 'Failed to update group'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteGroup(String id) async {
    try {
      final models = await isar.groupModels.where().findAll();
      final model = models.cast<GroupModel?>().firstWhere(
        (item) => item?.groupId == id,
        orElse: () => null,
      );

      if (model != null) {
        await isar.writeTxn(() async {
          await isar.groupModels.delete(model.id);
        });

        await syncQueue.enqueue(
          entityType: 'group',
          entityId: id,
          operation: 'delete',
        );
      }

      return const Right(null);
    } catch (e) {
      Logger.error('Failed to delete group: $e', tag: 'ExpenseRepository');
      return Left(StorageFailure(message: 'Failed to delete group'));
    }
  }

  // ============ SETTLEMENT OPERATIONS ============

  @override
  Future<Either<Failure, Settlement>> createSettlement(Settlement settlement) async {
    try {
      final model = _settlementToModel(settlement);

      await isar.writeTxn(() async {
        await isar.settlementModels.put(model);
      });

      await syncQueue.enqueue(
        entityType: 'settlement',
        entityId: settlement.id,
        operation: 'create',
        payload: jsonEncode(_settlementToJson(settlement)),
      );

      return Right(settlement);
    } catch (e) {
      Logger.error('Failed to create settlement: $e', tag: 'ExpenseRepository');
      return Left(StorageFailure(message: 'Failed to create settlement'));
    }
  }

  @override
  Future<Either<Failure, List<Settlement>>> getPendingSettlements(String userId) async {
    try {
      final models = await isar.settlementModels
          .where()
          .findAll()
          .then((items) => items
              .where((item) => (item.from == userId || item.to == userId) && !item.isSettled)
              .toList());

      final settlements = models.map(_modelToSettlement).toList();
      return Right(settlements);
    } catch (e) {
      Logger.error('Failed to get pending settlements: $e', tag: 'ExpenseRepository');
      return Left(CacheFailure(message: 'Failed to retrieve settlements'));
    }
  }

  @override
  Future<Either<Failure, Settlement>> markSettlementComplete(String id) async {
    try {
      final models = await isar.settlementModels.where().findAll();
      final model = models.cast<SettlementModel?>().firstWhere(
        (item) => item?.settlementId == id,
        orElse: () => null,
      );

      if (model != null) {
        model.isSettled = true;
        model.settledAt = DateTime.now();

        await isar.writeTxn(() async {
          await isar.settlementModels.put(model);
        });

        await syncQueue.enqueue(
          entityType: 'settlement',
          entityId: id,
          operation: 'update',
        );

        return Right(_modelToSettlement(model));
      }

      return Left(CacheFailure(message: 'Settlement not found'));
    } catch (e) {
      Logger.error('Failed to mark settlement complete: $e', tag: 'ExpenseRepository');
      return Left(StorageFailure(message: 'Failed to update settlement'));
    }
  }

  @override
  Future<Either<Failure, Map<String, double>>> getGroupBalances(String groupId) async {
    try {
      final expenses = await getGroupExpenses(groupId);
      final balances = <String, double>{};

      // Get all group members first
      final groupResult = await getGroupById(groupId);
      List<String> members = [];
      groupResult.fold(
        (failure) => null,
        (group) => members = group.members,
      );

      // Initialize balances to 0
      for (var member in members) {
        balances[member] = 0;
      }

      // Calculate balances from expenses
      expenses.fold(
        (failure) => null,
        (expenseList) {
          for (var expense in expenseList) {
            // Person who paid gets positive balance
            balances[expense.paidBy] = (balances[expense.paidBy] ?? 0) + expense.amount;

            // Each person in split gets negative balance (owes)
            for (var userId in expense.splitAmounts.keys) {
              final owed = expense.splitAmounts[userId] ?? 0;
              balances[userId] = (balances[userId] ?? 0) - owed;
            }
          }
        },
      );

      return Right(balances);
    } catch (e) {
      Logger.error('Failed to get group balances: $e', tag: 'ExpenseRepository');
      return Left(CacheFailure(message: 'Failed to calculate balances'));
    }
  }

  // ============ CONVERSION HELPERS ============

  ExpenseModel _expenseToModel(Expense expense) {
    return ExpenseModel()
      ..expenseId = expense.id
      ..groupId = expense.groupId
      ..amount = expense.amount
      ..paidBy = expense.paidBy
      ..category = expense.category
      ..description = expense.description
      ..splitBetween = expense.splitBetween
      ..splitData = jsonEncode(expense.splitAmounts)
      ..createdAt = expense.createdAt
      ..updatedAt = expense.updatedAt
      ..isSynced = false
      ..status = 'pending';
  }

  Expense _modelToExpense(ExpenseModel model) {
    final splitAmounts = jsonDecode(model.splitData) as Map<String, dynamic>;
    return Expense(
      id: model.expenseId,
      groupId: model.groupId,
      amount: model.amount,
      paidBy: model.paidBy,
      category: model.category,
      description: model.description,
      splitBetween: model.splitBetween,
      splitAmounts: Map<String, double>.from(
        splitAmounts.map((k, v) => MapEntry(k, (v as num).toDouble())),
      ),
      createdAt: model.createdAt,
      updatedAt: model.updatedAt,
    );
  }

  GroupModel _groupToModel(Group group) {
    return GroupModel()
      ..groupId = group.id
      ..name = group.name
      ..description = group.description
      ..members = group.members
      ..createdBy = group.createdBy
      ..currency = group.currency
      ..isActive = group.isActive
      ..createdAt = group.createdAt
      ..updatedAt = group.updatedAt
      ..isSynced = false
      ..status = 'active';
  }

  Group _modelToGroup(GroupModel model) {
    return Group(
      id: model.groupId,
      name: model.name,
      description: model.description,
      members: model.members,
      createdBy: model.createdBy,
      currency: model.currency,
      isActive: model.isActive,
      createdAt: model.createdAt,
      updatedAt: model.updatedAt,
    );
  }

  SettlementModel _settlementToModel(Settlement settlement) {
    return SettlementModel()
      ..settlementId = settlement.id
      ..groupId = settlement.groupId
      ..from = settlement.from
      ..to = settlement.to
      ..amount = settlement.amount
      ..paymentMethod = settlement.paymentMethod
      ..isSettled = settlement.isSettled
      ..createdAt = settlement.createdAt
      ..settledAt = settlement.settledAt
      ..isSynced = false
      ..status = settlement.isSettled ? 'completed' : 'pending';
  }

  Settlement _modelToSettlement(SettlementModel model) {
    return Settlement(
      id: model.settlementId,
      groupId: model.groupId,
      from: model.from,
      to: model.to,
      amount: model.amount,
      paymentMethod: model.paymentMethod,
      isSettled: model.isSettled,
      createdAt: model.createdAt,
      settledAt: model.settledAt,
    );
  }

  // ============ JSON CONVERSION (for sync queue) ============

  Map<String, dynamic> _expenseToJson(Expense expense) {
    return {
      'id': expense.id,
      'groupId': expense.groupId,
      'amount': expense.amount,
      'paidBy': expense.paidBy,
      'category': expense.category,
      'description': expense.description,
      'splitBetween': expense.splitBetween,
      'splitAmounts': expense.splitAmounts,
      'createdAt': expense.createdAt.toIso8601String(),
      'updatedAt': expense.updatedAt.toIso8601String(),
    };
  }

  Map<String, dynamic> _groupToJson(Group group) {
    return {
      'id': group.id,
      'name': group.name,
      'description': group.description,
      'members': group.members,
      'createdBy': group.createdBy,
      'currency': group.currency,
      'isActive': group.isActive,
      'createdAt': group.createdAt.toIso8601String(),
      'updatedAt': group.updatedAt.toIso8601String(),
    };
  }

  Map<String, dynamic> _settlementToJson(Settlement settlement) {
    return {
      'id': settlement.id,
      'groupId': settlement.groupId,
      'from': settlement.from,
      'to': settlement.to,
      'amount': settlement.amount,
      'paymentMethod': settlement.paymentMethod,
      'isSettled': settlement.isSettled,
      'createdAt': settlement.createdAt.toIso8601String(),
      'settledAt': settlement.settledAt.toIso8601String(),
    };
  }
}
