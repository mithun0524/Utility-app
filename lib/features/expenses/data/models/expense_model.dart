import 'package:isar/isar.dart';

part 'expense_model.g.dart';

@collection
class ExpenseModel {
  Id id = Isar.autoIncrement;

  late String expenseId; // UUID for sync
  late String groupId; // Group this expense belongs to
  late double amount;
  late String paidBy; // User ID who paid
  late String category; // Food, Travel, Entertainment, etc.
  late String description;
  late DateTime createdAt;
  late DateTime updatedAt;
  
  // Split details (stored as JSON string for flexibility)
  late List<String> splitBetween; // List of user IDs
  late String splitData; // JSON: {"userId": amount, ...}
  
  // Sync metadata
  late bool isSynced;
  late DateTime? syncedAt;
  late String? serverExpenseId; // ID from backend
  
  @Index()
  late String status; // 'pending', 'synced', 'error'
}
