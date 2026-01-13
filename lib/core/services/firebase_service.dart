import 'package:firebase_core/firebase_core.dart';
import 'package:life_os/core/utils/logger.dart';

/// Firebase Service - Handles Firebase initialization
/// 
/// SETUP REQUIRED:
/// 1. Create Firebase project at https://console.firebase.google.com
/// 2. Download google-services.json (Android) → android/app/
/// 3. Download GoogleService-Info.plist (iOS) → ios/Runner/
/// 4. Run: flutterfire configure
/// 
/// This will work without config but features will be disabled.
class FirebaseService {
  static final FirebaseService _instance = FirebaseService._internal();
  factory FirebaseService() => _instance;
  FirebaseService._internal();

  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  /// Initialize Firebase
  /// Returns true if successful, false if no config found (graceful degradation)
  Future<bool> initialize() async {
    try {
      Logger.info('Initializing Firebase...', tag: 'FIREBASE');
      
      // Check if Firebase is already initialized
      try {
        await Firebase.initializeApp();
        _isInitialized = true;
        Logger.info('✅ Firebase initialized successfully', tag: 'FIREBASE');
        return true;
      } on FirebaseException catch (e) {
        if (e.code == 'duplicate-app') {
          _isInitialized = true;
          Logger.info('Firebase already initialized', tag: 'FIREBASE');
          return true;
        }
        rethrow;
      }
    } catch (e) {
      Logger.warning(
        '⚠️  Firebase not configured. App will work offline-only.\n'
        'To enable cloud features:\n'
        '1. Create Firebase project\n'
        '2. Download config files\n'
        '3. Run: flutterfire configure',
        tag: 'FIREBASE',
      );
      _isInitialized = false;
      return false;
    }
  }

  /// Check if Firebase is available and ready
  bool isAvailable() {
    return _isInitialized;
  }
}
