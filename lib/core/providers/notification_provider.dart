import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:life_os/core/services/firebase_messaging_service.dart';
import 'package:life_os/core/utils/logger.dart';

/// Notification Handler - Manages notification routing to features
/// 
/// Routes notifications to appropriate feature based on type:
/// - expense → Navigate to expense details
/// - task → Navigate to task details
/// - reminder → Show reminder dialog
/// - note → Navigate to note
/// - vault → Navigate to document
class NotificationHandler extends StateNotifier<RemoteMessage?> {
  NotificationHandler() : super(null);

  /// Handle notification tap (when user taps on notification)
  void handleNotificationTap(RemoteMessage message) {
    Logger.info('Notification tapped: ${message.data}', tag: 'NOTIFICATION');
    state = message;

    // Route based on notification type
    final type = message.data['type'] as String?;
    final id = message.data['id'] as String?;

    if (type == null || id == null) {
      Logger.warning('Invalid notification data', tag: 'NOTIFICATION');
      return;
    }

    switch (type) {
      case 'expense':
        Logger.info('Routing to expense: $id', tag: 'NOTIFICATION');
        // TODO: Navigate to expense details screen
        break;
      case 'task':
        Logger.info('Routing to task: $id', tag: 'NOTIFICATION');
        // TODO: Navigate to task details screen
        break;
      case 'reminder':
        Logger.info('Showing reminder: $id', tag: 'NOTIFICATION');
        // TODO: Show reminder dialog
        break;
      case 'note':
        Logger.info('Routing to note: $id', tag: 'NOTIFICATION');
        // TODO: Navigate to note details screen
        break;
      case 'vault':
        Logger.info('Routing to document: $id', tag: 'NOTIFICATION');
        // TODO: Navigate to document viewer
        break;
      default:
        Logger.warning('Unknown notification type: $type', tag: 'NOTIFICATION');
    }
  }

  /// Clear current notification
  void clearNotification() {
    state = null;
  }
}

/// Notification handler provider
final notificationHandlerProvider = StateNotifierProvider<NotificationHandler, RemoteMessage?>((ref) {
  return NotificationHandler();
});

/// Subscribe to notification topics based on user preferences
final notificationTopicsProvider = FutureProvider.family<void, List<String>>((ref, topics) async {
  final messagingService = FirebaseMessagingService();
  
  for (final topic in topics) {
    await messagingService.subscribeToTopic(topic);
  }
});

/// Unsubscribe from notification topics
final unsubscribeTopicsProvider = FutureProvider.family<void, List<String>>((ref, topics) async {
  final messagingService = FirebaseMessagingService();
  
  for (final topic in topics) {
    await messagingService.unsubscribeFromTopic(topic);
  }
});
