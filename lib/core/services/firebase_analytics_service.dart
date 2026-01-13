import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:life_os/core/utils/logger.dart';

/// Firebase Analytics Service
/// Tracks user behavior, feature usage, and app performance
/// 
/// PRIVACY FIRST:
/// - Only tracks anonymous usage data
/// - No personally identifiable information (PII)
/// - User can disable in settings
/// 
/// Events tracked:
/// - Screen views (which features are used most)
/// - Feature interactions (expense created, task completed, etc.)
/// - App lifecycle (sessions, crashes)
class FirebaseAnalyticsService {
  static final FirebaseAnalyticsService _instance = FirebaseAnalyticsService._internal();
  factory FirebaseAnalyticsService() => _instance;
  FirebaseAnalyticsService._internal();

  final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;
  bool _isEnabled = true;

  /// Initialize Firebase Analytics
  Future<bool> initialize() async {
    try {
      Logger.info('Initializing Firebase Analytics...', tag: 'ANALYTICS');

      // Set analytics collection enabled (can be disabled by user)
      await _analytics.setAnalyticsCollectionEnabled(_isEnabled);

      Logger.info('✅ Firebase Analytics initialized', tag: 'ANALYTICS');
      return true;
    } catch (e) {
      Logger.error('❌ Failed to initialize Analytics: $e', tag: 'ANALYTICS');
      return false;
    }
  }

  /// Enable or disable analytics (for privacy settings)
  Future<void> setEnabled(bool enabled) async {
    _isEnabled = enabled;
    await _analytics.setAnalyticsCollectionEnabled(enabled);
    Logger.info('Analytics ${enabled ? 'enabled' : 'disabled'}', tag: 'ANALYTICS');
  }

  /// Log screen view
  Future<void> logScreenView({
    required String screenName,
    String? screenClass,
  }) async {
    if (!_isEnabled) return;

    try {
      await _analytics.logScreenView(
        screenName: screenName,
        screenClass: screenClass ?? screenName,
      );
    } catch (e) {
      Logger.error('Failed to log screen view: $e', tag: 'ANALYTICS');
    }
  }

  /// Log custom event
  Future<void> logEvent({
    required String name,
    Map<String, dynamic>? parameters,
  }) async {
    if (!_isEnabled) return;

    try {
      await _analytics.logEvent(
        name: name,
        parameters: parameters?.cast<String, Object>(),
      );
    } catch (e) {
      Logger.error('Failed to log event $name: $e', tag: 'ANALYTICS');
    }
  }

  // ============ FEATURE-SPECIFIC EVENTS ============

  /// Expense events
  Future<void> logExpenseCreated({required double amount, required String category}) async {
    await logEvent(
      name: 'expense_created',
      parameters: {
        'amount': amount,
        'category': category,
      },
    );
  }

  Future<void> logExpenseSplit({required int memberCount}) async {
    await logEvent(
      name: 'expense_split',
      parameters: {'member_count': memberCount},
    );
  }

  /// Task events
  Future<void> logTaskCreated({required String priority}) async {
    await logEvent(
      name: 'task_created',
      parameters: {'priority': priority},
    );
  }

  Future<void> logTaskCompleted() async {
    await logEvent(name: 'task_completed');
  }

  /// Note events
  Future<void> logNoteCreated({required String type}) async {
    await logEvent(
      name: 'note_created',
      parameters: {'type': type}, // text or voice
    );
  }

  /// Reminder events
  Future<void> logReminderCreated({required String type}) async {
    await logEvent(
      name: 'reminder_created',
      parameters: {'type': type}, // time, location, recurring
    );
  }

  Future<void> logReminderCompleted() async {
    await logEvent(name: 'reminder_completed');
  }

  Future<void> logReminderSnoozed() async {
    await logEvent(name: 'reminder_snoozed');
  }

  /// Vault events
  Future<void> logDocumentAdded({required String documentType}) async {
    await logEvent(
      name: 'document_added',
      parameters: {'document_type': documentType},
    );
  }

  Future<void> logBiometricEnabled() async {
    await logEvent(name: 'biometric_enabled');
  }

  /// App lifecycle events
  Future<void> logAppOpened() async {
    await logEvent(name: 'app_opened');
  }

  Future<void> logFeatureToggled({required String feature, required bool enabled}) async {
    await logEvent(
      name: 'feature_toggled',
      parameters: {
        'feature': feature,
        'enabled': enabled,
      },
    );
  }

  /// Set user properties (anonymous demographics)
  Future<void> setUserProperty({required String name, required String value}) async {
    if (!_isEnabled) return;

    try {
      await _analytics.setUserProperty(name: name, value: value);
    } catch (e) {
      Logger.error('Failed to set user property: $e', tag: 'ANALYTICS');
    }
  }
}
