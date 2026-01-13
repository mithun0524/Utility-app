import 'package:equatable/equatable.dart';

/// Settlement Entity - Track who owes whom
class Settlement extends Equatable {
  final String id; // UUID
  final String groupId;
  final String from; // Debtor user ID
  final String to; // Creditor user ID
  final double amount;
  final String? paymentMethod; // cash, upi, bank_transfer, etc.
  final bool isSettled;
  final DateTime createdAt;
  final DateTime settledAt;

  const Settlement({
    required this.id,
    required this.groupId,
    required this.from,
    required this.to,
    required this.amount,
    this.paymentMethod,
    required this.isSettled,
    required this.createdAt,
    required this.settledAt,
  });

  @override
  List<Object?> get props => [
        id,
        groupId,
        from,
        to,
        amount,
        paymentMethod,
        isSettled,
        createdAt,
        settledAt,
      ];

  Settlement copyWith({
    String? id,
    String? groupId,
    String? from,
    String? to,
    double? amount,
    String? paymentMethod,
    bool? isSettled,
    DateTime? createdAt,
    DateTime? settledAt,
  }) {
    return Settlement(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      from: from ?? this.from,
      to: to ?? this.to,
      amount: amount ?? this.amount,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      isSettled: isSettled ?? this.isSettled,
      createdAt: createdAt ?? this.createdAt,
      settledAt: settledAt ?? this.settledAt,
    );
  }
}
