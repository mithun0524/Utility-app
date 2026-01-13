import 'package:isar/isar.dart';

part 'group_model.g.dart';

@collection
class GroupModel {
  Id id = Isar.autoIncrement;

  late String groupId; // UUID for sync
  late String name;
  late String description;
  late List<String> members; // List of user IDs
  late String createdBy;
  late DateTime createdAt;
  late DateTime updatedAt;

  // Group settings
  late String currency; // INR, USD, etc.
  late bool isActive;
  
  // Sync metadata
  late bool isSynced;
  late DateTime? syncedAt;
  late String? serverGroupId;

  @Index()
  late String status; // 'active', 'archived', 'deleted'
}
