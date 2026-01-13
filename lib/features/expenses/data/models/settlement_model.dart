import 'package:isar/isar.dart';

part 'settlement_model.g.dart';

@collection
class SettlementModel {
  Id id = Isar.autoIncrement;

  late String settlementId; // UUID for sync
  late String groupId;
  late String from; // Debtor user ID
  late String to; // Creditor user ID
  late double amount;
  late DateTime createdAt;
  late DateTime settledAt;

  // Payment method
  late String? paymentMethod; // 'cash', 'upi', 'bank_transfer'
  late bool isSettled;

  // Sync metadata
  late bool isSynced;
  late DateTime? syncedAt;
  late String? serverSettlementId;

  @Index()
  late String status; // 'pending', 'completed', 'cancelled'
}
