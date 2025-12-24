import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod_todo_app/config/config.dart';
import 'package:flutter_riverpod_todo_app/data/data.dart';
import 'package:flutter_riverpod_todo_app/providers/providers.dart';
import 'package:flutter_riverpod_todo_app/utils/utils.dart';
import 'package:flutter_riverpod_todo_app/widgets/widgets.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

class CreateTaskScreen extends ConsumerStatefulWidget {
  static CreateTaskScreen builder(
    BuildContext context,
    GoRouterState state,
  ) {
    final taskJson = state.extra as Map<String, dynamic>?;
    return CreateTaskScreen(taskJson: taskJson);
  }
  
  final Map<String, dynamic>? taskJson;
  
  const CreateTaskScreen({super.key, this.taskJson});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _CreateTaskScreenState();
}

class _CreateTaskScreenState extends ConsumerState<CreateTaskScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  final _sleepModeService = SleepModeService();
  final _voiceService = VoiceService();
  Task? _existingTask;
  RecurrenceType _selectedRecurrence = RecurrenceType.none;
  List<int> _selectedCustomDays = [];
  TimeOfDay? _endTime;
  bool _isListening = false;

  @override
  void initState() {
    super.initState();
    if (widget.taskJson != null) {
      _existingTask = Task.fromJson(widget.taskJson!);
      _titleController.text = _existingTask!.title;
      _noteController.text = _existingTask!.note;
      _selectedRecurrence = _existingTask!.recurrenceType;
      _selectedCustomDays = _existingTask!.customDays ?? [];
      
      if (_existingTask!.endTime != null) {
        _endTime = Helpers.stringToTimeOfDay(_existingTask!.endTime!);
      }
      
      // Set the providers with existing task data
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(categoryProvider.notifier).state = _existingTask!.category;
        ref.read(dateProvider.notifier).state = DateFormat('MMM dd, yyyy').parse(_existingTask!.date);
        ref.read(timeProvider.notifier).state = Helpers.stringToTimeOfDay(_existingTask!.time);
      });
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    _voiceService.stopListening();
    _voiceService.stopSpeaking();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final isEditing = _existingTask != null;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: colors.primary,
        title: DisplayWhiteText(
          text: isEditing ? 'Edit Task' : 'Add New Task',
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: CommonTextField(
                      hintText: 'Task Title',
                      title: 'Task Title',
                      controller: _titleController,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Padding(
                    padding: const EdgeInsets.only(top: 28),
                    child: Container(
                      decoration: BoxDecoration(
                        color: _isListening ? Colors.red.shade50 : colors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _isListening ? Colors.red.shade400 : colors.primary,
                          width: 2,
                        ),
                      ),
                      child: IconButton(
                        icon: Icon(
                          _isListening ? Icons.mic : Icons.mic_none,
                          color: _isListening ? Colors.red.shade600 : colors.primary,
                          size: 28,
                        ),
                        onPressed: _toggleVoiceInput,
                        tooltip: _isListening ? 'Stop listening' : 'Voice input',
                      ),
                    ),
                  ),
                ],
              ),
              const Gap(30),
              const CategoriesSelection(),
              const Gap(30),
              const SelectDateTime(),
              const Gap(16),
              // End Time Picker
              CommonContainer(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'End Time (Optional)',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Row(
                      children: [
                        if (_endTime != null)
                          Text(
                            Helpers.timeToString(_endTime!),
                            style: TextStyle(
                              fontSize: 16,
                              color: colors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        const Gap(8),
                        if (_endTime != null)
                          IconButton(
                            icon: const Icon(Icons.clear, size: 20),
                            onPressed: () => setState(() => _endTime = null),
                            tooltip: 'Remove end time',
                          ),
                        IconButton(
                          icon: Icon(
                            _endTime == null ? Icons.add_circle_outline : Icons.edit,
                            color: colors.primary,
                          ),
                          onPressed: () => _selectEndTime(context, ref),
                          tooltip: _endTime == null ? 'Add end time' : 'Edit end time',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Gap(30),
              RecurrenceSelection(
                selectedRecurrence: _selectedRecurrence,
                selectedCustomDays: _selectedCustomDays,
                onRecurrenceChanged: (type) {
                  setState(() {
                    _selectedRecurrence = type;
                    if (type != RecurrenceType.custom) {
                      _selectedCustomDays = [];
                    }
                  });
                },
                onCustomDaysChanged: (days) {
                  setState(() {
                    _selectedCustomDays = days;
                  });
                },
              ),
              const Gap(30),
              CommonTextField(
                hintText: 'Notes',
                title: 'Notes',
                maxLines: 6,
                controller: _noteController,
              ),
              const Gap(30),
              ElevatedButton(
                onPressed: _saveTask,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: DisplayWhiteText(
                    text: isEditing ? 'Update' : 'Save',
                  ),
                ),
              ),
              const Gap(30),
            ],
          ),
        ),
      ),
    );
  }

  void _saveTask() async {
    final title = _titleController.text.trim();
    final note = _noteController.text.trim();
    final time = ref.watch(timeProvider);
    final date = ref.watch(dateProvider);
    final category = ref.watch(categoryProvider);
    
    if (title.isEmpty) {
      AppAlerts.displaySnackbar(context, 'Title cannot be empty');
      return;
    }

    // Validate sleep mode
    final isInSleepTime = await _sleepModeService.isInSleepTime(time);
    if (isInSleepTime) {
      final start = await _sleepModeService.getSleepStartTime();
      final end = await _sleepModeService.getSleepEndTime();
      final sleepRange = _sleepModeService.formatSleepTime(start, end);
      
      if (!mounted) return;
      _showSleepModeDialog(sleepRange);
      return;
    }

    // Validate end time if provided
    if (_endTime != null) {
      final startMinutes = time.hour * 60 + time.minute;
      final endMinutes = _endTime!.hour * 60 + _endTime!.minute;
      
      if (endMinutes <= startMinutes) {
        AppAlerts.displaySnackbar(context, 'End time must be after start time');
        return;
      }
    }
    
    final task = Task(
      id: _existingTask?.id,
      title: title,
      category: category,
      time: Helpers.timeToString(time),
      endTime: _endTime != null ? Helpers.timeToString(_endTime!) : null,
      date: DateFormat.yMMMd().format(date),
      note: note,
      recurrenceType: _selectedRecurrence,
      customDays: _selectedRecurrence == RecurrenceType.custom ? _selectedCustomDays : null,
    );

    // Check for overlapping tasks
    final allTasks = ref.read(tasksProvider).tasks;
    final hasOverlap = TaskValidationService.hasTimeOverlap(
      task,
      allTasks,
      excludeTaskId: _existingTask?.id,
    );

    if (hasOverlap) {
      final conflictingTask = TaskValidationService.getConflictingTask(
        task,
        allTasks,
        excludeTaskId: _existingTask?.id,
      );
      
      if (!mounted) return;
      _showOverlapDialog(conflictingTask!);
      return;
    }

    if (_existingTask != null) {
      // Edit existing task
      await ref.read(tasksProvider.notifier).editTask(task).then((value) {
        AppAlerts.displaySnackbar(context, 'Task updated successfully');
        context.go(RouteLocation.home);
      });
    } else {
      // Create new task
      await ref.read(tasksProvider.notifier).createTask(task).then((value) {
        AppAlerts.displaySnackbar(context, 'Task created successfully');
        context.go(RouteLocation.home);
      });
    }
  }

  void _selectEndTime(BuildContext context, WidgetRef ref) async {
    final startTime = ref.read(timeProvider);
    final initialTime = _endTime ?? TimeOfDay(
      hour: (startTime.hour + 1) % 24,
      minute: startTime.minute,
    );

    final time = await showTimePicker(
      context: context,
      initialTime: initialTime,
    );

    if (time != null) {
      setState(() => _endTime = time);
    }
  }

  void _showSleepModeDialog(String sleepRange) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.bedtime, size: 48, color: Colors.orange),
        title: const Text('Sleep Mode Active'),
        content: Text(
          'This time is reserved for sleep ($sleepRange).\n\n'
          'Please choose a different time or adjust your sleep settings.',
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Change Time'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.push(RouteLocation.settings);
            },
            child: const Text('Go to Settings'),
          ),
        ],
      ),
    );
  }

  void _showOverlapDialog(Task conflictingTask) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.warning_amber_rounded, size: 48, color: Colors.red),
        title: const Text('Time Slot Conflict'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'This time slot is already occupied by:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const Gap(12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: conflictingTask.category.color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: conflictingTask.category.color.withOpacity(0.3),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    conflictingTask.title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Gap(4),
                  Text(
                    TaskValidationService.formatTimeRange(
                      conflictingTask.time,
                      conflictingTask.endTime,
                    ),
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            const Gap(12),
            const Text(
              'Please choose a different time slot.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _toggleVoiceInput() async {
    if (_isListening) {
      // Stop listening
      await _voiceService.stopListening();
      setState(() {
        _isListening = false;
      });
    } else {
      // Start listening
      setState(() {
        _isListening = true;
      });

      await _voiceService.startListening(
        onResult: (recognizedText) {
          setState(() {
            _titleController.text = recognizedText;
          });
        },
        onError: (error) {
          setState(() {
            _isListening = false;
          });
          AppAlerts.displaySnackbar(context, error);
        },
        timeout: const Duration(seconds: 10),
      );

      // Auto-stop after timeout
      await Future.delayed(const Duration(seconds: 10));
      if (mounted && _isListening) {
        setState(() {
          _isListening = false;
        });
      }
    }
  }
}
