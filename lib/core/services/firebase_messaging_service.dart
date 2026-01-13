import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:life_os/core/utils/logger.dart';

/// Firebase Cloud Messaging Service
/// Handles push notifications for reminders, tasks, expense updates
/// 
/// REQUIREMENTS:
/// - Firebase project configured
/// - google-services.json / GoogleService-Info.plist added
/// - Notification permissions granted by user
class FirebaseMessagingService {
  static final FirebaseMessagingService _instance = FirebaseMessagingService._internal();
  factory FirebaseMessagingService() => _instance;
  FirebaseMessagingService._internal();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  String? _fcmToken;
  String? get fcmToken => _fcmToken;

  /// Initialize Firebase Cloud Messaging
  /// Returns true if successful, false if Firebase not available
  Future<bool> initialize() async {
    try {
      Logger.info('Initializing Firebase Cloud Messaging...', tag: 'FCM');

      // Request notification permissions
      final settings = await _messaging.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );

      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        Logger.info('✅ Notification permissions granted', tag: 'FCM');
      } else if (settings.authorizationStatus == AuthorizationStatus.provisional) {
        Logger.info('Provisional notification permissions granted', tag: 'FCM');
      } else {
        Logger.warning('⚠️  Notification permissions denied', tag: 'FCM');
        return false;
      }

      // Get FCM token
      _fcmToken = await _messaging.getToken();
      if (_fcmToken != null) {
        Logger.info('FCM Token: $_fcmToken', tag: 'FCM');
      }

      // Listen for token refresh
      _messaging.onTokenRefresh.listen((newToken) {
        _fcmToken = newToken;
        Logger.info('FCM Token refreshed: $newToken', tag: 'FCM');
        // TODO: Send new token to backend when Supabase is integrated
      });

      // Setup message handlers
      _setupMessageHandlers();

      Logger.info('✅ Firebase Cloud Messaging initialized', tag: 'FCM');
      return true;
    } catch (e) {
      Logger.error('❌ Failed to initialize FCM: $e', tag: 'FCM');
      return false;
    }
  }

  /// Setup handlers for foreground, background, and terminated messages
  void _setupMessageHandlers() {
    // Foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      Logger.info('Foreground message received', tag: 'FCM');
      _handleMessage(message);
    });

    // Background messages (app in background but not terminated)
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      Logger.info('Background message opened', tag: 'FCM');
      _handleMessage(message);
    });

    // Terminated messages (handled in main.dart)
    // FirebaseMessaging.onBackgroundMessage is setup separately
  }

  /// Handle incoming message
  void _handleMessage(RemoteMessage message) {
    Logger.info('Message data: ${message.data}', tag: 'FCM');

    if (message.notification != null) {
      Logger.info(
        'Message notification: ${message.notification!.title} - ${message.notification!.body}',
        tag: 'FCM',
      );
    }

    // TODO: Route to appropriate feature based on message data
    // Example: If message.data['type'] == 'expense', navigate to expenses
    // Example: If message.data['type'] == 'reminder', show reminder
  }

  /// Subscribe to topic (for broadcast notifications)
  Future<void> subscribeToTopic(String topic) async {
    try {
      await _messaging.subscribeToTopic(topic);
      Logger.info('Subscribed to topic: $topic', tag: 'FCM');
    } catch (e) {
      Logger.error('Failed to subscribe to topic $topic: $e', tag: 'FCM');
    }
  }

  /// Unsubscribe from topic
  Future<void> unsubscribeFromTopic(String topic) async {
    try {
      await _messaging.unsubscribeFromTopic(topic);
      Logger.info('Unsubscribed from topic: $topic', tag: 'FCM');
    } catch (e) {
      Logger.error('Failed to unsubscribe from topic $topic: $e', tag: 'FCM');
    }
  }
}

/// Background message handler (must be top-level function)
/// This runs even when app is terminated
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Initialize Firebase if not already done
  // await Firebase.initializeApp();
  
  Logger.info('Background message received: ${message.messageId}', tag: 'FCM_BG');
  
  // Handle background message
  // Note: Can't show UI here, only process data and show local notification
}
