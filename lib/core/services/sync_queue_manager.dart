import 'package:isar/isar.dart';
import 'package:uuid/uuid.dart';
import 'package:life_os/core/services/isar_service.dart';
import 'package:life_os/core/data/models/sync_queue_model.dart';
import 'package:life_os/core/utils/logger.dart';

/// Sync Queue Manager
/// Manages offline changes queue for syncing with backend
class SyncQueueManager {
  static final SyncQueueManager _instance = SyncQueueManager._internal();
  late Isar _isar;

  factory SyncQueueManager() {
    return _instance;
  }

  SyncQueueManager._internal() {
    _isar = IsarService().isar;
  }

  /// Add operation to sync queue
  Future<String> enqueue({
    required String entityType,
    required String entityId,
    required String operation, // 'create', 'update', 'delete'
    String? payload, // JSON payload for reconstruction
  }) async {
    try {
      final syncId = const Uuid().v4();
      final queueItem = SyncQueueModel()
        ..syncId = syncId
        ..entityType = entityType
        ..entityId = entityId
        ..operation = operation
        ..createdAt = DateTime.now()
        ..retryCount = 0
        ..maxRetries = 3
        ..status = 'pending'
        ..syncStatus = 'pending'
        ..payload = payload;

      await _isar.writeTxn(() async {
        await _isar.syncQueueModels.put(queueItem);
      });

      Logger.info(
        'Queued $operation for $entityType:$entityId',
        tag: 'SyncQueue',
      );

      return syncId;
    } catch (e) {
      Logger.error(
        'Failed to enqueue operation: $e',
        tag: 'SyncQueue',
      );
      rethrow;
    }
  }

  /// Get all pending sync items
  Future<List<SyncQueueModel>> getPendingItems() async {
    try {
      return await _isar.syncQueueModels
          .where()
          .findAll()
          .then((items) => items.where((item) => item.status == 'pending').toList());
    } catch (e) {
      Logger.error('Failed to get pending items: $e', tag: 'SyncQueue');
      return [];
    }
  }

  /// Mark item as processed
  Future<void> markProcessed({
    required String syncId,
    required bool success,
    String? error,
  }) async {
    try {
      final items = await _isar.syncQueueModels
          .where()
          .findAll()
          .then((items) => items.where((item) => item.syncId == syncId).toList());

      if (items.isNotEmpty) {
        final item = items.first;
        await _isar.writeTxn(() async {
          if (success) {
            item.status = 'completed';
            item.processedAt = DateTime.now();
            item.syncStatus = 'completed';
          } else {
            item.retryCount++;
            item.lastError = error;
            if (item.retryCount >= item.maxRetries) {
              item.status = 'failed';
              item.syncStatus = 'failed';
            }
          }
          await _isar.syncQueueModels.put(item);
        });

        Logger.info(
          'Marked $syncId as ${item.status}',
          tag: 'SyncQueue',
        );
      }
    } catch (e) {
      Logger.error(
        'Failed to mark item as processed: $e',
        tag: 'SyncQueue',
      );
      rethrow;
    }
  }

  /// Get sync statistics
  Future<Map<String, int>> getStats() async {
    try {
      final allItems = await _isar.syncQueueModels.where().findAll();
      return {
        'pending': allItems.where((item) => item.status == 'pending').length,
        'processing': allItems.where((item) => item.status == 'processing').length,
        'completed': allItems.where((item) => item.status == 'completed').length,
        'failed': allItems.where((item) => item.status == 'failed').length,
      };
    } catch (e) {
      Logger.error('Failed to get stats: $e', tag: 'SyncQueue');
      return {};
    }
  }

  /// Clear completed items (cleanup)
  Future<void> clearCompleted() async {
    try {
      final completedItems = await _isar.syncQueueModels
          .where()
          .findAll()
          .then((items) => items.where((item) => item.status == 'completed').toList());

      await _isar.writeTxn(() async {
        await _isar.syncQueueModels.deleteAll(
          completedItems.map((item) => item.id).toList(),
        );
      });

      Logger.info(
        'Cleared ${completedItems.length} completed sync items',
        tag: 'SyncQueue',
      );
    } catch (e) {
      Logger.error('Failed to clear completed items: $e', tag: 'SyncQueue');
      rethrow;
    }
  }
}
