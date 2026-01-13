import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_os/core/theme/app_theme.dart';
import 'package:life_os/features/expenses/presentation/providers/expense_providers.dart';

class ExpenseFormScreen extends ConsumerStatefulWidget {
  final String groupId;
  final List<String> groupMembers;

  const ExpenseFormScreen({
    Key? key,
    required this.groupId,
    required this.groupMembers,
  }) : super(key: key);

  @override
  ConsumerState<ExpenseFormScreen> createState() => _ExpenseFormScreenState();
}

class _ExpenseFormScreenState extends ConsumerState<ExpenseFormScreen> {
  late final TextEditingController _amountController;
  late final TextEditingController _descriptionController;
  
  String _selectedCategory = 'Food';
  String _selectedPayer = '';
  String _selectedSplitType = 'equal'; // 'equal', 'custom', 'percentage'
  Map<String, double> _customAmounts = {};
  Map<String, double> _percentages = {};
  Set<String> _selectedMembers = {};

  final List<String> _categories = [
    'Food',
    'Transport',
    'Entertainment',
    'Utilities',
    'Shopping',
    'Health',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController();
    _descriptionController = TextEditingController();
    _selectedPayer = widget.groupMembers.isNotEmpty ? widget.groupMembers[0] : '';
    _selectedMembers = Set.from(widget.groupMembers);
    
    // Initialize custom amounts and percentages
    for (var member in widget.groupMembers) {
      _customAmounts[member] = 0;
      _percentages[member] = 0;
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final creationState = ref.watch(expenseCreationProvider);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.background,
        elevation: 0,
        title: const Text(
          'Add Expense',
          style: TextStyle(
            color: Colors.black,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Amount Input
            _buildSectionTitle('Amount'),
            const SizedBox(height: 12),
            TextField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                hintText: 'Enter amount',
                hintStyle: TextStyle(color: Colors.grey[400]),
                prefixText: '\$ ',
                prefixStyle: const TextStyle(
                  color: Colors.black,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: AppTheme.accent),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Category Selection
            _buildSectionTitle('Category'),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _categories.map((category) {
                final isSelected = _selectedCategory == category;
                return FilterChip(
                  label: Text(category),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() => _selectedCategory = category);
                  },
                  backgroundColor: Colors.white,
                  selectedColor: AppTheme.accent.withOpacity(0.2),
                  labelStyle: TextStyle(
                    color: isSelected ? AppTheme.accent : Colors.grey[600],
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            // Description
            _buildSectionTitle('Description (Optional)'),
            const SizedBox(height: 12),
            TextField(
              controller: _descriptionController,
              maxLines: 2,
              decoration: InputDecoration(
                hintText: 'Add notes...',
                hintStyle: TextStyle(color: Colors.grey[400]),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: AppTheme.accent),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Paid By
            _buildSectionTitle('Paid By'),
            const SizedBox(height: 12),
            _buildMemberDropdown(
              value: _selectedPayer,
              onChanged: (value) => setState(() => _selectedPayer = value ?? _selectedPayer),
            ),
            const SizedBox(height: 24),

            // Split Type Selection
            _buildSectionTitle('Split Type'),
            const SizedBox(height: 12),
            _buildSplitTypeSelector(),
            const SizedBox(height: 24),

            // Split Configuration
            _buildSectionTitle('Split Between'),
            const SizedBox(height: 12),
            _buildSplitConfiguration(),
            const SizedBox(height: 32),

            // Submit Button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: creationState.isLoading ? null : _submitExpense,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.accent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  disabledBackgroundColor: Colors.grey[300],
                ),
                child: creationState.isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation(Colors.white),
                        ),
                      )
                    : const Text(
                        'Add Expense',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),

            // Error Message
            if (creationState.error != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red[300]!),
                ),
                child: Text(
                  creationState.error!,
                  style: TextStyle(color: Colors.red[700], fontSize: 13),
                ),
              ),
            ],

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: Colors.black,
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildMemberDropdown({
    required String value,
    required Function(String?) onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: InputDecoration(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppTheme.accent),
        ),
      ),
      items: widget.groupMembers
          .map((member) => DropdownMenuItem(
                value: member,
                child: Text(member),
              ))
          .toList(),
      onChanged: onChanged,
    );
  }

  Widget _buildSplitTypeSelector() {
    return Row(
      children: [
        _buildSplitTypeButton('Equal', 'equal'),
        const SizedBox(width: 8),
        _buildSplitTypeButton('Custom', 'custom'),
        const SizedBox(width: 8),
        _buildSplitTypeButton('Percentage', 'percentage'),
      ],
    );
  }

  Widget _buildSplitTypeButton(String label, String value) {
    final isSelected = _selectedSplitType == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedSplitType = value),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.accent : Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected ? AppTheme.accent : Colors.grey[300]!,
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.grey[600],
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSplitConfiguration() {
    switch (_selectedSplitType) {
      case 'equal':
        return _buildEqualSplit();
      case 'custom':
        return _buildCustomSplit();
      case 'percentage':
        return _buildPercentageSplit();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildEqualSplit() {
    return Column(
      children: [
        Text(
          'Split equally among selected members',
          style: TextStyle(color: Colors.grey[600], fontSize: 13),
        ),
        const SizedBox(height: 12),
        ...widget.groupMembers.map((member) {
          final isSelected = _selectedMembers.contains(member);
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: CheckboxListTile(
              value: isSelected,
              onChanged: (value) {
                setState(() {
                  if (value ?? false) {
                    _selectedMembers.add(member);
                  } else {
                    _selectedMembers.remove(member);
                  }
                });
              },
              title: Text(member),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              activeColor: AppTheme.accent,
            ),
          );
        }).toList(),
      ],
    );
  }

  Widget _buildCustomSplit() {
    final amount = double.tryParse(_amountController.text) ?? 0.0;
    
    return Column(
      children: [
        Text(
          'Enter custom amount for each member',
          style: TextStyle(color: Colors.grey[600], fontSize: 13),
        ),
        const SizedBox(height: 12),
        ...widget.groupMembers.map((member) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Text(
                  member,
                  style: const TextStyle(color: Colors.black87, fontSize: 13),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (value) {
                      setState(() {
                        _customAmounts[member] = double.tryParse(value) ?? 0.0;
                      });
                    },
                    decoration: InputDecoration(
                      hintText: '\$0.00',
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6),
                        borderSide: BorderSide(color: Colors.grey[300]!),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
        const SizedBox(height: 12),
        _buildSplitTotal(amount),
      ],
    );
  }

  Widget _buildPercentageSplit() {
    return Column(
      children: [
        Text(
          'Enter percentage for each member (total should be 100%)',
          style: TextStyle(color: Colors.grey[600], fontSize: 13),
        ),
        const SizedBox(height: 12),
        ...widget.groupMembers.map((member) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Text(
                  member,
                  style: const TextStyle(color: Colors.black87, fontSize: 13),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (value) {
                      setState(() {
                        _percentages[member] = double.tryParse(value) ?? 0.0;
                      });
                    },
                    decoration: InputDecoration(
                      hintText: '0%',
                      suffixText: '%',
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6),
                        borderSide: BorderSide(color: Colors.grey[300]!),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
        const SizedBox(height: 12),
        _buildPercentageTotal(),
      ],
    );
  }

  Widget _buildSplitTotal(double amount) {
    final total = _customAmounts.values.fold(0.0, (a, b) => a + b);
    final isValid = (total - amount).abs() < 0.01;
    
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isValid ? Colors.green[50] : Colors.orange[50],
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Total Split:',
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            '\$${total.toStringAsFixed(2)}',
            style: TextStyle(
              color: isValid ? Colors.green[700] : Colors.orange[700],
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPercentageTotal() {
    final total = _percentages.values.fold(0.0, (a, b) => a + b);
    final isValid = (total - 100).abs() < 0.01;
    
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isValid ? Colors.green[50] : Colors.orange[50],
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Total Percentage:',
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            '${total.toStringAsFixed(1)}%',
            style: TextStyle(
              color: isValid ? Colors.green[700] : Colors.orange[700],
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _submitExpense() async {
    if (_amountController.text.isEmpty || _selectedMembers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields')),
      );
      return;
    }

    await ref.read(expenseCreationProvider.notifier).createExpense(
      groupId: widget.groupId,
      amount: double.parse(_amountController.text),
      paidBy: _selectedPayer,
      category: _selectedCategory,
      description: _descriptionController.text,
      splitBetween: _selectedMembers.toList(),
      splitType: _selectedSplitType,
      customAmounts: _selectedSplitType == 'custom' ? _customAmounts : null,
      percentages: _selectedSplitType == 'percentage' ? _percentages : null,
    );

    if (ref.read(expenseCreationProvider).success) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Expense added successfully'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }
}
