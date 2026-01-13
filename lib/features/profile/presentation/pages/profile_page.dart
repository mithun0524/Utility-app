import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

/// Profile Page - Settings, Privacy, Modules
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppTheme.spaceMd),
          children: [
            // User Info Section (Anonymous for now)
            _buildUserSection(),
            const SizedBox(height: AppTheme.spaceLg),
            
            // Settings Sections
            _buildSectionHeader('Account'),
            _buildSettingsTile(
              icon: Icons.person_outline,
              title: 'Login / Sign Up',
              subtitle: 'Optional - Enable cloud sync',
              onTap: () {
                // TODO: Implement auth
              },
            ),
            const SizedBox(height: AppTheme.spaceLg),
            
            _buildSectionHeader('Modules'),
            _buildModuleTile(
              title: 'Expenses',
              enabled: true,
              onChanged: (value) {
                // TODO: Toggle module
              },
            ),
            _buildModuleTile(
              title: 'Tasks',
              enabled: true,
              onChanged: (value) {},
            ),
            _buildModuleTile(
              title: 'Notes',
              enabled: true,
              onChanged: (value) {},
            ),
            _buildModuleTile(
              title: 'Reminders',
              enabled: true,
              onChanged: (value) {},
            ),
            _buildModuleTile(
              title: 'Vault',
              enabled: true,
              onChanged: (value) {},
            ),
            _buildModuleTile(
              title: 'AI Assistant',
              enabled: false,
              onChanged: (value) {},
            ),
            const SizedBox(height: AppTheme.spaceLg),
            
            _buildSectionHeader('Privacy & Security'),
            _buildSettingsTile(
              icon: Icons.lock_outline,
              title: 'App Lock',
              subtitle: 'Biometric or PIN',
              onTap: () {},
            ),
            _buildSettingsTile(
              icon: Icons.privacy_tip_outlined,
              title: 'Privacy Center',
              subtitle: 'Data & permissions',
              onTap: () {},
            ),
            const SizedBox(height: AppTheme.spaceLg),
            
            _buildSectionHeader('Data'),
            _buildSettingsTile(
              icon: Icons.sync_outlined,
              title: 'Backup & Sync',
              subtitle: 'Cloud backup settings',
              onTap: () {},
            ),
            _buildSettingsTile(
              icon: Icons.download_outlined,
              title: 'Export Data',
              subtitle: 'Download all your data',
              onTap: () {},
            ),
            const SizedBox(height: AppTheme.spaceLg),
            
            _buildSectionHeader('About'),
            _buildSettingsTile(
              icon: Icons.info_outline,
              title: 'About Life OS',
              subtitle: 'Version 1.0.0',
              onTap: () {},
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildUserSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spaceMd),
        child: Row(
          children: [
            CircleAvatar(
              radius: 32,
              backgroundColor: AppTheme.accent.withValues(alpha: 0.1),
              child: const Icon(
                Icons.person,
                size: 32,
                color: AppTheme.accent,
              ),
            ),
            const SizedBox(width: AppTheme.spaceMd),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Anonymous User',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: AppTheme.spaceXs),
                  Text(
                    'Using offline mode',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTheme.spaceSm),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: AppTheme.textSecondary,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
  
  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppTheme.spaceSm),
      child: ListTile(
        leading: Icon(icon, color: AppTheme.textPrimary),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(fontSize: 12),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
  
  Widget _buildModuleTile({
    required String title,
    required bool enabled,
    required ValueChanged<bool> onChanged,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppTheme.spaceSm),
      child: SwitchListTile(
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        subtitle: Text(
          enabled ? 'Enabled' : 'Disabled',
          style: const TextStyle(fontSize: 12),
        ),
        value: enabled,
        onChanged: onChanged,
        activeTrackColor: AppTheme.accent,
      ),
    );
  }
}
