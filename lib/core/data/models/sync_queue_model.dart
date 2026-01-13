import 'package:isar/isar.dart';

part 'sync_queue_model.g.dart';

@collection
class SyncQueueModel {
  Id id = Isar.autoIncrement;

  late String syncId; // UUID
  late String entityType; // 'expense', 'task', 'note', 'reminder', 'document', 'habit', 'group', 'settlement'
  late String entityId; // The ID of the entity to sync
  late String operation; // 'create', 'update', 'delete'
  late DateTime createdAt;
  late DateTime? processedAt;

  // Retry mechanism
  late int retryCount;
  late int maxRetries; // Default: 3
  late String? lastError;

  // Status
  late String status; // 'pending', 'processing', 'completed', 'failed'

  // Payload (if needed for reconstruction)
  late String? payload; // JSON string of the entity

  @Index()
  late String syncStatus; // For querying pending syncs
}
