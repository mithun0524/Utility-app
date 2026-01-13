import 'package:equatable/equatable.dart';

/// Expense Entity - Core business object for the Expenses feature
class Expense extends Equatable {
  final String id; // UUID
  final String groupId;
  final double amount;
  final String paidBy;
  final String category; // Food, Travel, Entertainment, etc.
  final String description;
  final List<String> splitBetween; // User IDs
  final Map<String, double> splitAmounts; // userId -> amount
  final DateTime createdAt;
  final DateTime updatedAt;

  const Expense({
    required this.id,
    required this.groupId,
    required this.amount,
    required this.paidBy,
    required this.category,
    required this.description,
    required this.splitBetween,
    required this.splitAmounts,
    required this.createdAt,
    required this.updatedAt,
  });

  @override
  List<Object?> get props => [
        id,
        groupId,
        amount,
        paidBy,
        category,
        description,
        splitBetween,
        splitAmounts,
        createdAt,
        updatedAt,
      ];

  /// Create a copy with modifications
  Expense copyWith({
    String? id,
    String? groupId,
    double? amount,
    String? paidBy,
    String? category,
    String? description,
    List<String>? splitBetween,
    Map<String, double>? splitAmounts,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Expense(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      amount: amount ?? this.amount,
      paidBy: paidBy ?? this.paidBy,
      category: category ?? this.category,
      description: description ?? this.description,
      splitBetween: splitBetween ?? this.splitBetween,
      splitAmounts: splitAmounts ?? this.splitAmounts,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
