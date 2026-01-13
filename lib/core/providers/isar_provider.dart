import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import 'package:life_os/core/services/isar_service.dart';

/// Isar database provider
/// Access the Isar instance throughout the app
final isarProvider = Provider<Isar>((ref) {
  return IsarService().isar;
});

/// Database initialization provider
/// Ensures database is initialized before app starts
final dbInitializationProvider = FutureProvider<void>((ref) async {
  final service = IsarService();
  if (!service.isInitialized) {
    await service.initialize();
  }
});
