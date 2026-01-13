import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_os/core/services/firebase_service.dart';
import 'package:life_os/core/services/firebase_messaging_service.dart';
import 'package:life_os/core/services/firebase_analytics_service.dart';

/// Firebase Service Provider
final firebaseServiceProvider = Provider<FirebaseService>((ref) {
  return FirebaseService();
});

/// Firebase Messaging Service Provider
final firebaseMessagingServiceProvider = Provider<FirebaseMessagingService>((ref) {
  return FirebaseMessagingService();
});

/// Firebase Analytics Service Provider
final firebaseAnalyticsServiceProvider = Provider<FirebaseAnalyticsService>((ref) {
  return FirebaseAnalyticsService();
});

/// Check if Firebase is available (configured and initialized)
final isFirebaseAvailableProvider = Provider<bool>((ref) {
  final firebaseService = ref.watch(firebaseServiceProvider);
  return firebaseService.isAvailable();
});

/// Get FCM Token (for backend registration)
final fcmTokenProvider = Provider<String?>((ref) {
  final messagingService = ref.watch(firebaseMessagingServiceProvider);
  return messagingService.fcmToken;
});
