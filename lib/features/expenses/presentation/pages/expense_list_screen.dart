import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_os/core/theme/app_theme.dart';
import 'package:life_os/features/expenses/presentation/providers/expense_providers.dart';

class ExpenseListScreen extends ConsumerStatefulWidget {
  final String groupId;

  const ExpenseListScreen({
    Key? key,
    required this.groupId,
  }) : super(key: key);

  @override
  ConsumerState<ExpenseListScreen> createState() => _ExpenseListScreenState();
}

class _ExpenseListScreenState extends ConsumerState<ExpenseListScreen> {
  String _sortBy = 'date'; // 'date' or 'amount'
  bool _ascending = false;

  @override
  Widget build(BuildContext context) {
    final expenses = ref.watch(groupExpensesProvider(widget.groupId));
    final balances = ref.watch(groupBalancesProvider(widget.groupId));

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.background,
        elevation: 0,
        title: const Text(
          'Expenses',
          style: TextStyle(
            color: Colors.black,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              setState(() {
                if (value == 'date' || value == 'amount') {
                  _sortBy = value;
                } else if (value == 'toggle') {
                  _ascending = !_ascending;
                }
              });
            },
            itemBuilder: (context) => <PopupMenuEntry<String>>[
              CheckedPopupMenuItem<String>(
                value: 'date',
                checked: _sortBy == 'date',
                child: const Text('Sort by Date'),
              ),
              CheckedPopupMenuItem<String>(
                value: 'amount',
                checked: _sortBy == 'amount',
                child: const Text('Sort by Amount'),
              ),
              const PopupMenuDivider(),
              CheckedPopupMenuItem<String>(
                value: 'toggle',
                checked: _ascending,
                child: Text(_ascending ? 'Ascending ↑' : 'Descending ↓'),
              ),
            ],
            icon: const Icon(Icons.sort),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: expenses.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppTheme.accent),
        ),
        error: (error, stack) => Center(
          child: Text(
            'Error loading expenses',
            style: TextStyle(color: Colors.red[400], fontSize: 14),
          ),
        ),
        data: (expenseList) {
          if (expenseList.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.receipt_long_outlined,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No expenses yet',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Create one to get started',
                    style: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            );
          }

          // Sort expenses
          final sortedExpenses = _sortExpenses(expenseList);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Balance Summary Card
                balances.when(
                  data: (balanceMap) => _buildBalanceSummary(balanceMap),
                  loading: () => const SizedBox.shrink(),
                  error: (_, __) => const SizedBox.shrink(),
                ),
                const SizedBox(height: 24),

                // Expense List
                ...sortedExpenses.map(
                  (expense) => _buildExpenseCard(context, expense),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppTheme.accent,
        onPressed: () {
          // Navigate to expense creation screen
          // Navigator.of(context).pushNamed(
          //   '/expenses/create',
          //   arguments: widget.groupId,
          // );
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildBalanceSummary(Map<String, double> balances) {
    if (balances.isEmpty) return const SizedBox.shrink();

    return Container(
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Balance Summary',
            style: TextStyle(
              color: Colors.black,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          ...balances.entries.map((entry) {
            final userId = entry.key;
            final balance = entry.value;
            final isPositive = balance >= 0;

            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    userId,
                    style: const TextStyle(
                      color: Colors.black87,
                      fontSize: 13,
                    ),
                  ),
                  Text(
                    '${isPositive ? '+' : ''}${balance.toStringAsFixed(2)}',
                    style: TextStyle(
                      color: isPositive ? Colors.green[600] : Colors.red[600],
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildExpenseCard(BuildContext context, dynamic expense) {
    // Extract expense properties (dynamic type because of repository return)
    final amount = expense['amount'] as double? ?? 0.0;
    final paidBy = expense['paidBy'] as String? ?? 'Unknown';
    final category = expense['category'] as String? ?? 'Other';
    final description = expense['description'] as String? ?? '';
    final createdAt = expense['createdAt'] as DateTime? ?? DateTime.now();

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
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Category Icon
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: _getCategoryColor(category),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Icon(
                _getCategoryIcon(category),
                color: Colors.white,
                size: 24,
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Expense Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  category,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Paid by $paidBy',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
                if (description.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 12,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 6),
                Text(
                  _formatDate(createdAt),
                  style: TextStyle(
                    color: Colors.grey[400],
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),

          // Amount
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '\$${amount.toStringAsFixed(2)}',
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<dynamic> _sortExpenses(List<dynamic> expenses) {
    final sorted = List<dynamic>.from(expenses);

    if (_sortBy == 'date') {
      sorted.sort((a, b) {
        final dateA = a['createdAt'] as DateTime? ?? DateTime.now();
        final dateB = b['createdAt'] as DateTime? ?? DateTime.now();
        return _ascending ? dateA.compareTo(dateB) : dateB.compareTo(dateA);
      });
    } else if (_sortBy == 'amount') {
      sorted.sort((a, b) {
        final amountA = (a['amount'] as num?)?.toDouble() ?? 0.0;
        final amountB = (b['amount'] as num?)?.toDouble() ?? 0.0;
        return _ascending ? amountA.compareTo(amountB) : amountB.compareTo(amountA);
      });
    }

    return sorted;
  }

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'food':
        return const Color(0xFFFF6B6B);
      case 'transport':
        return const Color(0xFF4ECDC4);
      case 'entertainment':
        return const Color(0xFFFFE66D);
      case 'utilities':
        return const Color(0xFF95E1D3);
      case 'shopping':
        return const Color(0xFFC7CEEA);
      case 'health':
        return const Color(0xFFFF8B94);
      default:
        return const Color(0xFFB4A7D6);
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'food':
        return Icons.restaurant;
      case 'transport':
        return Icons.directions_car;
      case 'entertainment':
        return Icons.movie;
      case 'utilities':
        return Icons.bolt;
      case 'shopping':
        return Icons.shopping_bag;
      case 'health':
        return Icons.favorite;
      default:
        return Icons.category;
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    final expenseDay = DateTime(date.year, date.month, date.day);

    if (expenseDay == today) {
      return 'Today';
    } else if (expenseDay == yesterday) {
      return 'Yesterday';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}
