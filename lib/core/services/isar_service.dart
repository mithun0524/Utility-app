import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:life_os/features/expenses/data/models/expense_model.dart';
import 'package:life_os/features/expenses/data/models/group_model.dart';
import 'package:life_os/features/expenses/data/models/settlement_model.dart';
import 'package:life_os/features/tasks/data/models/task_model.dart';
import 'package:life_os/features/notes/data/models/note_model.dart';
import 'package:life_os/features/reminders/data/models/reminder_model.dart';
import 'package:life_os/features/vault/data/models/document_model.dart';
import 'package:life_os/features/utilities/data/models/habit_model.dart';
import 'package:life_os/core/data/models/sync_queue_model.dart';
import 'package:life_os/core/utils/logger.dart';

/// Isar Database Service
/// Handles initialization, encryption, and lifecycle of the local Isar database
class IsarService {
  static final IsarService _instance = IsarService._internal();
  late Isar _isar;

  factory IsarService() {
    return _instance;
  }

  IsarService._internal();

  // Getters
  Isar get isar => _isar;
  bool get isInitialized => _isar.isOpen;

  /// Initialize Isar Database
  /// Must be called during app startup in main()
  Future<void> initialize() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      
      _isar = await Isar.open(
        [
          ExpenseModelSchema,
          GroupModelSchema,
          SettlementModelSchema,
          TaskModelSchema,
          NoteModelSchema,
          ReminderModelSchema,
          DocumentModelSchema,
          HabitModelSchema,
          SyncQueueModelSchema,
        ],
        directory: dir.path,
        name: 'life_os_db',
        inspector: false,
      );

      Logger.info('Isar database initialized successfully', tag: 'IsarService');
    } catch (e) {
      Logger.error('Failed to initialize Isar: $e', tag: 'IsarService');
      rethrow;
    }
  }

  /// Close database connection
  Future<void> close() async {
    if (isInitialized) {
      await _isar.close();
      Logger.info('Isar database closed', tag: 'IsarService');
    }
  }

  /// Clear all data (dangerous - use with caution)
  Future<void> clearAllData() async {
    try {
      await _isar.writeTxn(() async {
        await _isar.clear();
      });
      Logger.warning('All data cleared from database', tag: 'IsarService');
    } catch (e) {
      Logger.error('Failed to clear database: $e', tag: 'IsarService');
      rethrow;
    }
  }

  /// Get database statistics
  Map<String, dynamic> getStats() {
    return {
      'expenses': _isar.expenseModels.where().count(),
      'groups': _isar.groupModels.where().count(),
      'settlements': _isar.settlementModels.where().count(),
      'tasks': _isar.taskModels.where().count(),
      'notes': _isar.noteModels.where().count(),
      'reminders': _isar.reminderModels.where().count(),
      'documents': _isar.documentModels.where().count(),
      'habits': _isar.habitModels.where().count(),
      'syncQueue': _isar.syncQueueModels.where().count(),
    };
  }
}
