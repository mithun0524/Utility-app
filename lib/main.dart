import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/logger.dart';
import 'core/services/isar_service.dart';
import 'core/services/firebase_service.dart';
import 'core/services/firebase_messaging_service.dart';
import 'core/services/firebase_analytics_service.dart';
import 'features/home/presentation/pages/home_page.dart';
import 'features/utilities/presentation/pages/utilities_page.dart';
import 'features/insights/presentation/pages/insights_page.dart';
import 'features/profile/presentation/pages/profile_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase (graceful degradation if not configured)
  try {
    final firebaseInitialized = await FirebaseService().initialize();
    
    if (firebaseInitialized) {
      // Initialize Firebase Cloud Messaging
      await FirebaseMessagingService().initialize();
      
      // Initialize Firebase Analytics
      await FirebaseAnalyticsService().initialize();
      await FirebaseAnalyticsService().logAppOpened();
    }
  } catch (e) {
    Logger.warning('Firebase initialization skipped: $e', tag: 'MAIN');
  }
  
  // Initialize Isar database (MUST be after Firebase, before app starts)
  try {
    await IsarService().initialize();
    Logger.info('✅ Isar database initialized', tag: 'MAIN');
  } catch (e) {
    Logger.error('❌ Failed to initialize Isar: $e', tag: 'MAIN');
  }
  
  runApp(
    const ProviderScope(
      child: LifeOSApp(),
    ),
  );
}

class LifeOSApp extends StatelessWidget {
  const LifeOSApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Life OS',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const MainNavigationPage(),
    );
  }
}

/// Main navigation with 4-item bottom nav (as per UX requirements)
class MainNavigationPage extends StatefulWidget {
  const MainNavigationPage({super.key});

  @override
  State<MainNavigationPage> createState() => _MainNavigationPageState();
}

class _MainNavigationPageState extends State<MainNavigationPage> {
  int _currentIndex = 0;
  
  final List<Widget> _pages = const [
    HomePage(),
    UtilitiesPage(),
    InsightsPage(),
    ProfilePage(),
  ];
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.apps_outlined),
            activeIcon: Icon(Icons.apps),
            label: 'Utilities',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.insights_outlined),
            activeIcon: Icon(Icons.insights),
            label: 'Insights',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
