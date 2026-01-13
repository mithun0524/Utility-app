import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../expenses/presentation/pages/group_management_screen.dart';
import '../../../tasks/presentation/pages/task_list_screen.dart';
import '../../../notes/presentation/pages/note_list_screen.dart';
import '../../../reminders/presentation/pages/reminder_list_screen.dart';
import '../../../vault/presentation/pages/document_list_screen.dart';

/// Utilities Page - Modular Grid of All Utility Features
/// Shows: 2-column grid with feature cards that can be enabled/disabled
class UtilitiesPage extends StatelessWidget {
  const UtilitiesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Utilities'),
      ),
      body: SafeArea(
        child: GridView.count(
          crossAxisCount: 2,
          padding: const EdgeInsets.all(AppTheme.spaceMd),
          mainAxisSpacing: AppTheme.spaceMd,
          crossAxisSpacing: AppTheme.spaceMd,
          children: [
            _buildUtilityCard(
              context,
              icon: Icons.receipt_long,
              title: 'Expenses',
              subtitle: 'Track & split',
              color: AppTheme.warning,
              enabled: true,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const GroupManagementScreen(),
                  ),
                );
              },
            ),
            _buildUtilityCard(
              context,
              icon: Icons.task_alt,
              title: 'Tasks',
              subtitle: 'To-do & habits',
              color: AppTheme.accent,
              enabled: true,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const TaskListScreen(),
                  ),
                );
              },
            ),
            _buildUtilityCard(
              context,
              icon: Icons.note,
              title: 'Notes',
              subtitle: 'Quick notes',
              color: AppTheme.success,
              enabled: true,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const NoteListScreen(),
                  ),
                );
              },
            ),
            _buildUtilityCard(
              context,
              icon: Icons.notifications,
              title: 'Reminders',
              subtitle: 'Never forget',
              color: Colors.purple,
              enabled: true,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ReminderListScreen(),
                  ),
                );
              },
            ),
            _buildUtilityCard(
              context,
              icon: Icons.lock,
              title: 'Vault',
              subtitle: 'Secure docs',
              color: Colors.red,
              enabled: true,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const DocumentListScreen(),
                  ),
                );
              },
            ),
            _buildUtilityCard(
              context,
              icon: Icons.qr_code_scanner,
              title: 'QR Scanner',
              subtitle: 'Scan & generate',
              color: Colors.teal,
              enabled: true,
              onTap: () {
                // TODO: Navigate to QR scanner
              },
            ),
            _buildUtilityCard(
              context,
              icon: Icons.picture_as_pdf,
              title: 'PDF Tools',
              subtitle: 'Merge & sign',
              color: Colors.orange,
              enabled: false,
              onTap: () {
                // TODO: Navigate to PDF tools
              },
            ),
            _buildUtilityCard(
              context,
              icon: Icons.smart_toy,
              title: 'AI Assistant',
              subtitle: 'Smart help',
              color: Colors.indigo,
              enabled: false,
              onTap: () {
                // TODO: Navigate to AI assistant
              },
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildUtilityCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required bool enabled,
    required VoidCallback onTap,
  }) {
    return Card(
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spaceMd),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(AppTheme.spaceMd),
                decoration: BoxDecoration(
                  color: enabled ? color.withValues(alpha: 0.1) : Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                ),
                child: Icon(
                  icon,
                  size: 32,
                  color: enabled ? color : Colors.grey.shade400,
                ),
              ),
              const SizedBox(height: AppTheme.spaceMd),
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: enabled ? AppTheme.textPrimary : AppTheme.textSecondary,
                ),
              ),
              const SizedBox(height: AppTheme.spaceXs),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12,
                  color: enabled ? AppTheme.textSecondary : Colors.grey.shade400,
                ),
                textAlign: TextAlign.center,
              ),
              if (!enabled) ...[
                const SizedBox(height: AppTheme.spaceSm),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTheme.spaceSm,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    'Coming Soon',
                    style: TextStyle(
                      fontSize: 10,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
