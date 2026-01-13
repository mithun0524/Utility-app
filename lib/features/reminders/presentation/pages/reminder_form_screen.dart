import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_os/core/theme/app_theme.dart';
import 'package:life_os/features/reminders/domain/entities/reminder.dart';
import 'package:life_os/features/reminders/presentation/providers/reminder_providers.dart';

class ReminderFormScreen extends ConsumerStatefulWidget {
  final Reminder? reminder; // For editing existing reminders

  const ReminderFormScreen({super.key, this.reminder});

  @override
  ConsumerState<ReminderFormScreen> createState() => _ReminderFormScreenState();
}

class _ReminderFormScreenState extends ConsumerState<ReminderFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  ReminderType _selectedType = ReminderType.timeBased;
  DateTime? _selectedDateTime;
  bool _showNotification = true;
  
  // Location-based fields (placeholder)
  double? _latitude;
  double? _longitude;
  double _radius = 100.0;

  // Recurring fields (placeholder)
  bool _isRecurring = false;
  String? _recurrenceRule;

  @override
  void initState() {
    super.initState();
    if (widget.reminder != null) {
      _titleController.text = widget.reminder!.title;
      _descriptionController.text = widget.reminder!.description;
      _selectedType = widget.reminder!.type;
      _selectedDateTime = widget.reminder!.scheduledTime;
      _showNotification = widget.reminder!.showNotification;
      _latitude = widget.reminder!.latitude;
      _longitude = widget.reminder!.longitude;
      _radius = widget.reminder!.radius ?? 100.0;
      _isRecurring = widget.reminder!.isRecurring;
      _recurrenceRule = widget.reminder!.recurrenceRule;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    // Pick date
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDateTime ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppTheme.accent,
              surface: AppTheme.surface,
            ),
          ),
          child: child!,
        );
      },
    );

    if (date == null) return;

    // Pick time
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDateTime ?? DateTime.now()),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppTheme.accent,
              surface: AppTheme.surface,
            ),
          ),
          child: child!,
        );
      },
    );

    if (time == null) return;

    setState(() {
      _selectedDateTime = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  Future<void> _saveReminder() async {
    if (!_formKey.currentState!.validate()) return;

    // Validate type-specific fields
    if (_selectedType == ReminderType.timeBased && _selectedDateTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a date and time'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_selectedType == ReminderType.locationBased && (_latitude == null || _longitude == null)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Location-based reminders coming soon!'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (_selectedType == ReminderType.recurring && _recurrenceRule == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Recurring reminders coming soon!'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final formNotifier = ref.read(reminderFormNotifierProvider.notifier);

    final success = widget.reminder == null
        ? await formNotifier.createReminder(
            title: _titleController.text,
            reminderTime: _selectedDateTime ?? DateTime.now(),
            type: _selectedType,
            description: _descriptionController.text.isEmpty ? null : _descriptionController.text,
            scheduledTime: _selectedDateTime,
            latitude: _latitude,
            longitude: _longitude,
            radius: _radius,
            isRecurring: _isRecurring,
            recurrenceRule: _recurrenceRule,
            showNotification: _showNotification,
          )
        : await formNotifier.updateReminder(
            widget.reminder!.copyWith(
              title: _titleController.text,
              description: _descriptionController.text.isEmpty ? null : _descriptionController.text,
              reminderTime: _selectedDateTime ?? widget.reminder!.reminderTime,
              type: _selectedType,
              scheduledTime: _selectedDateTime,
              latitude: _latitude,
              longitude: _longitude,
              radius: _radius,
              isRecurring: _isRecurring,
              recurrenceRule: _recurrenceRule,
              showNotification: _showNotification,
            ),
          );

    if (success && mounted) {
      Navigator.pop(context, true);
    } else {
      final state = ref.read(reminderFormNotifierProvider);
      state.whenOrNull(
        error: (error, _) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(error.toString()),
              backgroundColor: Colors.red,
            ),
          );
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final formState = ref.watch(reminderFormNotifierProvider);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.surface,
        elevation: 0,
        title: Text(
          widget.reminder == null ? 'New Reminder' : 'Edit Reminder',
          style: const TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.close, color: AppTheme.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          TextButton(
            onPressed: formState.isLoading ? null : _saveReminder,
            child: formState.isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text(
                    'Save',
                    style: TextStyle(color: AppTheme.accent, fontSize: 16),
                  ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Type selector
            const Text(
              'Reminder Type',
              style: TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _TypeChip(
                    label: 'Time',
                    icon: Icons.access_time,
                    isSelected: _selectedType == ReminderType.timeBased,
                    onTap: () => setState(() => _selectedType = ReminderType.timeBased),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _TypeChip(
                    label: 'Location',
                    icon: Icons.location_on,
                    isSelected: _selectedType == ReminderType.locationBased,
                    onTap: () => setState(() => _selectedType = ReminderType.locationBased),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _TypeChip(
                    label: 'Recurring',
                    icon: Icons.repeat,
                    isSelected: _selectedType == ReminderType.recurring,
                    onTap: () => setState(() => _selectedType = ReminderType.recurring),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Title
            TextFormField(
              controller: _titleController,
              style: const TextStyle(color: AppTheme.textPrimary),
              decoration: const InputDecoration(
                labelText: 'Title',
                labelStyle: TextStyle(color: AppTheme.textSecondary),
                border: OutlineInputBorder(),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: AppTheme.textSecondary),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: AppTheme.accent),
                ),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Title is required';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Description
            TextFormField(
              controller: _descriptionController,
              style: const TextStyle(color: AppTheme.textPrimary),
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Description (optional)',
                labelStyle: TextStyle(color: AppTheme.textSecondary),
                border: OutlineInputBorder(),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: AppTheme.textSecondary),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: AppTheme.accent),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Type-specific fields
            if (_selectedType == ReminderType.timeBased) ...[
              const Text(
                'Date & Time',
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              InkWell(
                onTap: _pickDateTime,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppTheme.textSecondary),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today, color: AppTheme.accent),
                      const SizedBox(width: 16),
                      Text(
                        _selectedDateTime == null
                            ? 'Select date and time'
                            : '${_selectedDateTime!.toLocal()}'.split('.')[0],
                        style: TextStyle(
                          color: _selectedDateTime == null ? AppTheme.textSecondary : AppTheme.textPrimary,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],

            if (_selectedType == ReminderType.locationBased) ...[
              const Text(
                'Location',
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppTheme.textSecondary),
                ),
                child: const Column(
                  children: [
                    Icon(Icons.location_on, color: AppTheme.accent, size: 48),
                    SizedBox(height: 8),
                    Text(
                      'Location-based reminders',
                      style: TextStyle(color: AppTheme.textPrimary, fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Coming in Phase 5',
                      style: TextStyle(color: AppTheme.textSecondary, fontSize: 14),
                    ),
                  ],
                ),
              ),
            ],

            if (_selectedType == ReminderType.recurring) ...[
              const Text(
                'Recurrence',
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppTheme.textSecondary),
                ),
                child: const Column(
                  children: [
                    Icon(Icons.repeat, color: AppTheme.accent, size: 48),
                    SizedBox(height: 8),
                    Text(
                      'Recurring reminders',
                      style: TextStyle(color: AppTheme.textPrimary, fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Coming in Phase 5',
                      style: TextStyle(color: AppTheme.textSecondary, fontSize: 14),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 24),

            // Notification toggle
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.notifications, color: AppTheme.accent),
                  const SizedBox(width: 16),
                  const Expanded(
                    child: Text(
                      'Show notification',
                      style: TextStyle(color: AppTheme.textPrimary, fontSize: 16),
                    ),
                  ),
                  Switch(
                    value: _showNotification,
                    onChanged: (value) => setState(() => _showNotification = value),
                    activeColor: AppTheme.accent,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ===========================
// TYPE CHIP
// ===========================

class _TypeChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _TypeChip({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.accent : AppTheme.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? AppTheme.accent : AppTheme.textSecondary,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.white : AppTheme.textPrimary,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : AppTheme.textPrimary,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
