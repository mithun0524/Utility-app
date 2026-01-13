import 'package:equatable/equatable.dart';

/// Reminder Types
enum ReminderType {
  timeBased,
  locationBased,
  recurring,
}

/// Reminder Status
enum ReminderStatus {
  active,
  completed,
  snoozed,
  archived,
}

/// Reminder Entity - Domain model for reminders
class Reminder extends Equatable {
  final String id;
  final String title;
  final String description;
  final DateTime reminderTime;
  final DateTime createdAt;
  final DateTime updatedAt;
  final ReminderType type;
  final ReminderStatus status;

  // Time-based fields
  final DateTime? scheduledTime;

  // Location-based fields
  final double? latitude;
  final double? longitude;
  final double? radius; // in meters

  // Recurring fields
  final bool isRecurring;
  final String? recurrenceRule; // RRULE format (e.g., "FREQ=DAILY;INTERVAL=1")

  // Notification settings
  final bool showNotification;
  final String? notificationId;

  // Completion tracking
  final bool isCompleted;
  final DateTime? completedAt;

  const Reminder({
    required this.id,
    required this.title,
    required this.description,
    required this.reminderTime,
    required this.createdAt,
    required this.updatedAt,
    required this.type,
    required this.status,
    this.scheduledTime,
    this.latitude,
    this.longitude,
    this.radius,
    this.isRecurring = false,
    this.recurrenceRule,
    this.showNotification = true,
    this.notificationId,
    this.isCompleted = false,
    this.completedAt,
  });

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        reminderTime,
        createdAt,
        updatedAt,
        type,
        status,
        scheduledTime,
        latitude,
        longitude,
        radius,
        isRecurring,
        recurrenceRule,
        showNotification,
        notificationId,
        isCompleted,
        completedAt,
      ];

  Reminder copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? reminderTime,
    DateTime? createdAt,
    DateTime? updatedAt,
    ReminderType? type,
    ReminderStatus? status,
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
    return Reminder(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      reminderTime: reminderTime ?? this.reminderTime,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      type: type ?? this.type,
      status: status ?? this.status,
      scheduledTime: scheduledTime ?? this.scheduledTime,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      radius: radius ?? this.radius,
      isRecurring: isRecurring ?? this.isRecurring,
      recurrenceRule: recurrenceRule ?? this.recurrenceRule,
      showNotification: showNotification ?? this.showNotification,
      notificationId: notificationId ?? this.notificationId,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt: completedAt ?? this.completedAt,
    );
  }
}
