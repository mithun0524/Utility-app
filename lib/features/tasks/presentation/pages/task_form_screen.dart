import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:life_os/core/theme/app_theme.dart';
import 'package:life_os/features/tasks/domain/entities/task.dart';
import 'package:life_os/features/tasks/domain/usecases/task_usecases.dart';
import 'package:life_os/features/tasks/presentation/providers/task_providers.dart';

class TaskFormScreen extends ConsumerStatefulWidget {
  final Task? editingTask;

  const TaskFormScreen({
    Key? key,
    this.editingTask,
  }) : super(key: key);

  @override
  ConsumerState<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends ConsumerState<TaskFormScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late DateTime _selectedDate;
  late int _selectedPriority;
  late bool _isHabit;
  late HabitFrequency _habitFrequency;
  late bool _hasReminder;
  late List<DateTime> _reminderTimes;
  late List<String> _tags;

  @override
  void initState() {
    super.initState();

    if (widget.editingTask != null) {
      _titleController = TextEditingController(text: widget.editingTask!.title);
      _descriptionController =
          TextEditingController(text: widget.editingTask!.description);
      _selectedDate = widget.editingTask!.dueDate;
      _selectedPriority = _priorityToInt(widget.editingTask!.priority);
      _isHabit = widget.editingTask!.isHabit;
      _habitFrequency = widget.editingTask!.habitFrequency ?? HabitFrequency.daily;
      _hasReminder = widget.editingTask!.hasReminder;
      _reminderTimes = widget.editingTask!.reminderTimes;
      _tags = widget.editingTask!.tags;
    } else {
      _titleController = TextEditingController();
      _descriptionController = TextEditingController();
      _selectedDate = DateTime.now().add(const Duration(days: 1));
      _selectedPriority = 2; // Medium
      _isHabit = false;
      _habitFrequency = HabitFrequency.daily;
      _hasReminder = false;
      _reminderTimes = [];
      _tags = [];
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final creationAsync = ref.watch(taskCreationProvider);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.background,
        elevation: 0,
        title: Text(
          widget.editingTask != null ? 'Edit Task' : 'New Task',
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppTheme.textPrimary,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.close, color: AppTheme.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.spaceMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            _FormSection(
              label: 'Title',
              child: TextField(
                controller: _titleController,
                decoration: _inputDecoration('What do you need to do?'),
                style: const TextStyle(color: AppTheme.textPrimary),
              ),
            ),

            // Description
            _FormSection(
              label: 'Description',
              child: TextField(
                controller: _descriptionController,
                decoration: _inputDecoration('Add details...'),
                style: const TextStyle(color: AppTheme.textPrimary),
                maxLines: 3,
              ),
            ),

            // Due Date
            _FormSection(
              label: 'Due Date',
              child: GestureDetector(
                onTap: () => _selectDate(context),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTheme.spaceMd,
                    vertical: AppTheme.spaceSm,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppTheme.textSecondary.withOpacity(0.2)),
                    borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        DateFormat('EEEE, MMMM d, yyyy').format(_selectedDate),
                        style: const TextStyle(
                          fontSize: 16,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const Icon(Icons.calendar_today,
                          color: AppTheme.accent, size: 20),
                    ],
                  ),
                ),
              ),
            ),

            // Priority
            _FormSection(
              label: 'Priority',
              child: Row(
                children: [
                  Expanded(
                    child: _PriorityButton(
                      label: 'Low',
                      value: 1,
                      selected: _selectedPriority == 1,
                      color: AppTheme.textSecondary,
                      onTap: () {
                        setState(() => _selectedPriority = 1);
                      },
                    ),
                  ),
                  const SizedBox(width: AppTheme.spaceSm),
                  Expanded(
                    child: _PriorityButton(
                      label: 'Medium',
                      value: 2,
                      selected: _selectedPriority == 2,
                      color: AppTheme.warning,
                      onTap: () {
                        setState(() => _selectedPriority = 2);
                      },
                    ),
                  ),
                  const SizedBox(width: AppTheme.spaceSm),
                  Expanded(
                    child: _PriorityButton(
                      label: 'High',
                      value: 3,
                      selected: _selectedPriority == 3,
                      color: AppTheme.error,
                      onTap: () {
                        setState(() => _selectedPriority = 3);
                      },
                    ),
                  ),
                ],
              ),
            ),

            // Habit Toggle
            _FormSection(
              label: 'Make this a habit?',
              child: Switch(
                value: _isHabit,
                onChanged: (value) {
                  setState(() => _isHabit = value);
                },
                activeColor: AppTheme.accent,
              ),
            ),

            // Habit Frequency (shown if habit)
            if (_isHabit)
              _FormSection(
                label: 'Habit Frequency',
                child: DropdownButton<HabitFrequency>(
                  value: _habitFrequency,
                  isExpanded: true,
                  dropdownColor: AppTheme.surface,
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _habitFrequency = value);
                    }
                  },
                  items: HabitFrequency.values.map((freq) {
                    return DropdownMenuItem(
                      value: freq,
                      child: Text(
                        _habitFrequencyLabel(freq),
                        style: const TextStyle(color: AppTheme.textPrimary),
                      ),
                    );
                  }).toList(),
                ),
              ),

            // Reminder Toggle
            _FormSection(
              label: 'Add reminder?',
              child: Switch(
                value: _hasReminder,
                onChanged: (value) {
                  setState(() => _hasReminder = value);
                },
                activeColor: AppTheme.accent,
              ),
            ),

            // Reminder Times (shown if reminder enabled)
            if (_hasReminder)
              _FormSection(
                label: 'Reminder Time',
                child: Column(
                  children: [
                    if (_reminderTimes.isEmpty)
                      ElevatedButton.icon(
                        onPressed: () => _selectReminderTime(context),
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Add reminder time'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.accent,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(double.infinity, 40),
                          elevation: 0,
                        ),
                      ),
                    ..._reminderTimes.map((time) {
                      return Padding(
                        padding: const EdgeInsets.only(top: AppTheme.spaceSm),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                DateFormat('h:mm a').format(time),
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete,
                                  color: AppTheme.error, size: 20),
                              onPressed: () {
                                setState(() {
                                  _reminderTimes.removeAt(
                                      _reminderTimes.indexOf(time));
                                });
                              },
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ],
                ),
              ),

            const SizedBox(height: AppTheme.spaceLg),

            // Submit Button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: creationAsync.isLoading
                    ? null
                    : () => _submitForm(context, ref),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.accent,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor:
                      AppTheme.accent.withOpacity(0.5),
                  elevation: 0,
                ),
                child: creationAsync.isLoading
                    ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        'Create Task',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _submitForm(BuildContext context, WidgetRef ref) {
    if (_titleController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a task title')),
      );
      return;
    }

    final params = CreateTaskParams(
      title: _titleController.text,
      description: _descriptionController.text,
      dueDate: _selectedDate,
      priority: _selectedPriority,
      hasReminder: _hasReminder,
      reminderTimes: _reminderTimes,
      tags: _tags,
      isHabit: _isHabit,
    );

    ref.read(taskCreationProvider.notifier).createTask(params).then((_) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Task created successfully')),
      );
    });
  }

  Future<void> _selectDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppTheme.accent,
              surface: AppTheme.surface,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _selectReminderTime(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppTheme.accent,
              surface: AppTheme.surface,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      final now = DateTime.now();
      final reminderDateTime = DateTime(
        now.year,
        now.month,
        now.day,
        picked.hour,
        picked.minute,
      );

      setState(() {
        _reminderTimes.add(reminderDateTime);
      });
    }
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: AppTheme.textSecondary),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
        borderSide: const BorderSide(
          color: AppTheme.textSecondary,
          width: 0.5,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
        borderSide: BorderSide(
          color: AppTheme.textSecondary.withOpacity(0.2),
          width: 0.5,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
        borderSide: const BorderSide(
          color: AppTheme.accent,
          width: 1,
        ),
      ),
      contentPadding: const EdgeInsets.all(AppTheme.spaceMd),
      filled: true,
      fillColor: AppTheme.surface,
    );
  }

  int _priorityToInt(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.low:
        return 1;
      case TaskPriority.medium:
        return 2;
      case TaskPriority.high:
        return 3;
    }
  }

  String _habitFrequencyLabel(HabitFrequency freq) {
    switch (freq) {
      case HabitFrequency.daily:
        return 'Daily';
      case HabitFrequency.weekly:
        return 'Weekly';
      case HabitFrequency.monthly:
        return 'Monthly';
    }
  }
}

class _FormSection extends StatelessWidget {
  final String label;
  final Widget child;

  const _FormSection({
    required this.label,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: AppTheme.spaceSm),
        child,
        const SizedBox(height: AppTheme.spaceMd),
      ],
    );
  }
}

class _PriorityButton extends StatelessWidget {
  final String label;
  final int value;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const _PriorityButton({
    required this.label,
    required this.value,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: AppTheme.spaceSm,
        ),
        decoration: BoxDecoration(
          border: Border.all(
            color: selected ? color : AppTheme.textSecondary.withOpacity(0.2),
            width: selected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(AppTheme.radiusSm),
          color: selected ? color.withOpacity(0.1) : Colors.transparent,
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: selected ? color : AppTheme.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
