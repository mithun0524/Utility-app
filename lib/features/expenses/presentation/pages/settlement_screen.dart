import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_os/core/theme/app_theme.dart';
import 'package:life_os/features/expenses/presentation/providers/expense_providers.dart';

class SettlementScreen extends ConsumerStatefulWidget {
  final String groupId;

  const SettlementScreen({
    Key? key,
    required this.groupId,
  }) : super(key: key);

  @override
  ConsumerState<SettlementScreen> createState() => _SettlementScreenState();
}

class _SettlementScreenState extends ConsumerState<SettlementScreen> {
  String _userId = ''; // Current user ID - would be set from auth

  @override
  Widget build(BuildContext context) {
    final balances = ref.watch(groupBalancesProvider(widget.groupId));
    final settlements = ref.watch(pendingSettlementsProvider(_userId));

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.background,
        elevation: 0,
        title: const Text(
          'Settlements',
          style: TextStyle(
            color: Colors.black,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Balances Summary
            _buildBalancesSummary(balances),
            const SizedBox(height: 32),

            // Pending Settlements
            _buildSettlementsList(settlements),
          ],
        ),
      ),
    );
  }

  Widget _buildBalancesSummary(AsyncValue<Map<String, double>> balancesAsync) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Balance Summary',
          style: TextStyle(
            color: Colors.black,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        balancesAsync.when(
          loading: () => const Center(
            child: CircularProgressIndicator(color: AppTheme.accent),
          ),
          error: (error, stack) => Center(
            child: Text(
              'Error loading balances',
              style: TextStyle(color: Colors.red[400], fontSize: 13),
            ),
          ),
          data: (balances) {
            if (balances.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    'No balances to display',
                    style: TextStyle(color: Colors.grey[500], fontSize: 13),
                  ),
                ),
              );
            }

            return Column(
              children: balances.entries
                  .map((entry) => _buildBalanceCard(entry.key, entry.value))
                  .toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildBalanceCard(String userId, double balance) {
    final isPositive = balance >= 0;
    final isZero = balance.abs() < 0.01;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isZero
              ? Colors.grey[300]!
              : isPositive
                  ? Colors.green[200]!
                  : Colors.red[200]!,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                userId,
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              if (isPositive && !isZero)
                Text(
                  'Should receive',
                  style: TextStyle(color: Colors.green[600], fontSize: 12),
                )
              else if (!isPositive && !isZero)
                Text(
                  'Should pay',
                  style: TextStyle(color: Colors.red[600], fontSize: 12),
                )
              else
                Text(
                  'All settled',
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: isZero
                  ? Colors.grey[100]
                  : isPositive
                      ? Colors.green[50]
                      : Colors.red[50],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '${isPositive && !isZero ? '+' : ''}${balance.toStringAsFixed(2)}',
              style: TextStyle(
                color: isZero
                    ? Colors.grey[600]
                    : isPositive
                        ? Colors.green[700]
                        : Colors.red[700],
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettlementsList(AsyncValue<List<dynamic>> settlementsAsync) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Pending Settlements',
          style: TextStyle(
            color: Colors.black,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        settlementsAsync.when(
          loading: () => const Center(
            child: CircularProgressIndicator(color: AppTheme.accent),
          ),
          error: (error, stack) => Center(
            child: Text(
              'Error loading settlements',
              style: TextStyle(color: Colors.red[400], fontSize: 13),
            ),
          ),
          data: (settlements) {
            if (settlements.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Column(
                    children: [
                      Icon(
                        Icons.check_circle_outline,
                        size: 48,
                        color: Colors.green[400],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'All settled!',
                        style: TextStyle(
                          color: Colors.green[700],
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'No pending payments',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            return Column(
              children: settlements
                  .map((settlement) => _buildSettlementCard(settlement))
                  .toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildSettlementCard(dynamic settlement) {
    final from = settlement['from'] as String? ?? 'Unknown';
    final to = settlement['to'] as String? ?? 'Unknown';
    final amount = settlement['amount'] as double? ?? 0.0;
    final isSettled = settlement['isSettled'] as bool? ?? false;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      from,
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'owes',
                      style: TextStyle(
                        color: Colors.grey[500],
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    '\$${amount.toStringAsFixed(2)}',
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Icon(
                    Icons.arrow_forward,
                    color: Colors.grey[400],
                    size: 16,
                  ),
                ],
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      to,
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.right,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'to',
                      style: TextStyle(
                        color: Colors.grey[500],
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (!isSettled) ...[
            const Divider(height: 12),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 40,
              child: ElevatedButton(
                onPressed: () => _showMarkSettledDialog(settlement),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green[600],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                child: const Text(
                  'Mark as Settled',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          ] else
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.green[50],
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                '✓ Settled',
                style: TextStyle(
                  color: Colors.green[700],
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _showMarkSettledDialog(dynamic settlement) {
    final from = settlement['from'] as String? ?? 'Unknown';
    final to = settlement['to'] as String? ?? 'Unknown';
    final amount = settlement['amount'] as double? ?? 0.0;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Mark as Settled'),
        content: Text(
          'Confirm that $from has paid \$$amount to $to',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              // TODO: Implement marking settlement as complete
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Settlement marked as complete'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }
}
