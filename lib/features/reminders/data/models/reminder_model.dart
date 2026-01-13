import 'package:isar/isar.dart';
import 'package:life_os/features/reminders/domain/entities/reminder.dart';

part 'reminder_model.g.dart';

@collection
class ReminderModel {
  // Unnamed constructor for Isar
  ReminderModel();

  Id id = Isar.autoIncrement;

  late String reminderId; // UUID for sync
  late String title;
  late String description;
  late DateTime reminderTime;
  late DateTime createdAt;
  late DateTime updatedAt;

  // Type
  late String type; // 'time_based', 'location_based', 'recurring'

  // Time-based
  DateTime? scheduledTime;

  // Location-based
  double? latitude;
  double? longitude;
  double? radius; // in meters

  // Recurring
  String? recurrenceRule; // RRULE format
  late bool isRecurring;

  // Status
  late bool isActive;
  late bool isCompleted;
  DateTime? completedAt;

  // Notifications
  late bool showNotification;
  String? notificationId; // Local notification ID

  // Sync metadata
  late bool isSynced;
  DateTime? syncedAt;
  String? serverReminderId;

  @Index()
  late String status; // 'active', 'completed', 'snoozed', 'archived'

  // ============ CONVERSIONS ============

  /// Create model from domain entity
  factory ReminderModel.fromEntity(Reminder reminder) {
    final model = ReminderModel();
    model.reminderId = reminder.id;
    model.title = reminder.title;
    model.description = reminder.description;
    model.reminderTime = reminder.reminderTime;
    model.createdAt = reminder.createdAt;
    model.updatedAt = reminder.updatedAt;
    model.type = _reminderTypeToString(reminder.type);
    model.status = _reminderStatusToString(reminder.status);
    model.scheduledTime = reminder.scheduledTime;
    model.latitude = reminder.latitude;
    model.longitude = reminder.longitude;
    model.radius = reminder.radius;
    model.isRecurring = reminder.isRecurring;
    model.recurrenceRule = reminder.recurrenceRule;
    model.showNotification = reminder.showNotification;
    model.notificationId = reminder.notificationId;
    model.isCompleted = reminder.isCompleted;
    model.completedAt = reminder.completedAt;
    model.isActive = reminder.status == ReminderStatus.active;
    model.isSynced = false;
    model.syncedAt = null;
    model.serverReminderId = null;
    return model;
  }

  /// Convert model to domain entity
  Reminder toEntity() {
    return Reminder(
      id: reminderId,
      title: title,
      description: description,
      reminderTime: reminderTime,
      createdAt: createdAt,
      updatedAt: updatedAt,
      type: _stringToReminderType(type),
      status: _stringToReminderStatus(status),
      scheduledTime: scheduledTime,
      latitude: latitude,
      longitude: longitude,
      radius: radius,
      isRecurring: isRecurring,
      recurrenceRule: recurrenceRule,
      showNotification: showNotification,
      notificationId: notificationId,
      isCompleted: isCompleted,
      completedAt: completedAt,
    );
  }

  /// Convert to JSON for sync
  Map<String, dynamic> toJson() {
    return {
      'reminderId': reminderId,
      'title': title,
      'description': description,
      'reminderTime': reminderTime.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'type': type,
      'status': status,
      'scheduledTime': scheduledTime?.toIso8601String(),
      'latitude': latitude,
      'longitude': longitude,
      'radius': radius,
      'isRecurring': isRecurring,
      'recurrenceRule': recurrenceRule,
      'showNotification': showNotification,
      'notificationId': notificationId,
      'isCompleted': isCompleted,
      'completedAt': completedAt?.toIso8601String(),
    };
  }

  /// Create copy with updated fields
  ReminderModel copyWith({
    String? reminderId,
    String? title,
    String? description,
    DateTime? reminderTime,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? type,
    String? status,
    DateTime? scheduledTime,
    double? latitude,
    double? longitude,
    double? radius,
    bool? isRecurring,
    String? recurrenceRule,
    bool? showNotification,
    String? notificationId,
    bool? isCompleted,
    DateTime? completedAt,
  }) {
    final model = ReminderModel();
    model.reminderId = reminderId ?? this.reminderId;
    model.title = title ?? this.title;
    model.description = description ?? this.description;
    model.reminderTime = reminderTime ?? this.reminderTime;
    model.createdAt = createdAt ?? this.createdAt;
    model.updatedAt = updatedAt ?? this.updatedAt;
    model.type = type ?? this.type;
    model.status = status ?? this.status;
    model.scheduledTime = scheduledTime ?? this.scheduledTime;
    model.latitude = latitude ?? this.latitude;
    model.longitude = longitude ?? this.longitude;
    model.radius = radius ?? this.radius;
    model.isRecurring = isRecurring ?? this.isRecurring;
    model.recurrenceRule = recurrenceRule ?? this.recurrenceRule;
    model.showNotification = showNotification ?? this.showNotification;
    model.notificationId = notificationId ?? this.notificationId;
    model.isCompleted = isCompleted ?? this.isCompleted;
    model.completedAt = completedAt ?? this.completedAt;
    model.isActive = this.isActive;
    model.isSynced = this.isSynced;
    model.syncedAt = this.syncedAt;
    model.serverReminderId = this.serverReminderId;
    return model;
  }

  // ============ HELPER METHODS ============

  static String _reminderTypeToString(ReminderType type) {
    switch (type) {
      case ReminderType.timeBased:
        return 'time_based';
      case ReminderType.locationBased:
        return 'location_based';
      case ReminderType.recurring:
        return 'recurring';
    }
  }

  static ReminderType _stringToReminderType(String type) {
    switch (type) {
      case 'time_based':
        return ReminderType.timeBased;
      case 'location_based':
        return ReminderType.locationBased;
      case 'recurring':
        return ReminderType.recurring;
      default:
        return ReminderType.timeBased;
    }
  }

  static String _reminderStatusToString(ReminderStatus status) {
    switch (status) {
      case ReminderStatus.active:
        return 'active';
      case ReminderStatus.completed:
        return 'completed';
      case ReminderStatus.snoozed:
        return 'snoozed';
      case ReminderStatus.archived:
        return 'archived';
    }
  }

  static ReminderStatus _stringToReminderStatus(String status) {
    switch (status) {
      case 'active':
        return ReminderStatus.active;
      case 'completed':
        return ReminderStatus.completed;
      case 'snoozed':
        return ReminderStatus.snoozed;
      case 'archived':
        return ReminderStatus.archived;
      default:
        return ReminderStatus.active;
    }
  }
}
