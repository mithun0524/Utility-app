/// Core app constants
class AppConstants {
  // App Info
  static const String appName = 'Life OS';
  static const String appVersion = '1.0.0';
  
  // Storage Keys
  static const String userPrefsKey = 'user_preferences';
  static const String themeKey = 'theme_mode';
  static const String isFirstLaunchKey = 'is_first_launch';
  
  // Feature Toggles (Modular)
  static const String expensesModuleKey = 'expenses_module_enabled';
  static const String tasksModuleKey = 'tasks_module_enabled';
  static const String notesModuleKey = 'notes_module_enabled';
  static const String remindersModuleKey = 'reminders_module_enabled';
  static const String vaultModuleKey = 'vault_module_enabled';
  static const String utilitiesModuleKey = 'utilities_module_enabled';
  static const String aiAssistantModuleKey = 'ai_assistant_module_enabled';
  
  // Sync
  static const String lastSyncKey = 'last_sync_timestamp';
  static const int syncIntervalMinutes = 15;
  
  // Database
  static const String isarDbName = 'life_os_db';
  
  // API (Supabase - Free tier)
  static const String supabaseUrl = 'YOUR_SUPABASE_URL';
  static const String supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY';
  
  // Pagination
  static const int defaultPageSize = 20;
  
  // Timeouts
  static const Duration apiTimeout = Duration(seconds: 30);
  static const Duration connectionTimeout = Duration(seconds: 15);
}
