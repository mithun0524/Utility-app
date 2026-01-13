import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

/// Insights Page - Premium Analytics & Data Visualization
/// Shows: Spending insights, habit streaks, productivity metrics
class InsightsPage extends StatelessWidget {
  const InsightsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Insights'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppTheme.spaceMd),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildInsightCard(
                title: 'Spending Summary',
                subtitle: 'This month',
                icon: Icons.account_balance_wallet_outlined,
                color: AppTheme.warning,
                value: '₹0',
                trend: null,
              ),
              const SizedBox(height: AppTheme.spaceMd),
              _buildInsightCard(
                title: 'Tasks Completed',
                subtitle: 'This week',
                icon: Icons.check_circle_outline,
                color: AppTheme.success,
                value: '0',
                trend: null,
              ),
              const SizedBox(height: AppTheme.spaceMd),
              _buildInsightCard(
                title: 'Habit Streak',
                subtitle: 'Best streak',
                icon: Icons.local_fire_department_outlined,
                color: Colors.orange,
                value: '0 days',
                trend: null,
              ),
              const SizedBox(height: AppTheme.spaceLg),
              _buildEmptyState(),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildInsightCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required String value,
    String? trend,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spaceMd),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(AppTheme.spaceMd),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: AppTheme.spaceMd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppTheme.spaceXs),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (trend != null) ...[
                  const SizedBox(height: AppTheme.spaceXs),
                  Text(
                    trend,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildEmptyState() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spaceLg * 2),
        child: Center(
          child: Column(
            children: [
              Icon(
                Icons.insights_outlined,
                size: 64,
                color: Colors.grey.shade400,
              ),
              const SizedBox(height: AppTheme.spaceMd),
              Text(
                'Start using the app',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: AppTheme.spaceSm),
              Text(
                'Insights will appear here as you use different features',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade500,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
