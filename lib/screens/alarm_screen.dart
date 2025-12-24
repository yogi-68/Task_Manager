import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod_todo_app/utils/utils.dart';
import 'package:flutter_riverpod_todo_app/providers/providers.dart';
import 'package:go_router/go_router.dart';

class AlarmScreen extends ConsumerStatefulWidget {
  final int taskId;
  final String title;
  final String body;
  final String payloadType;

  const AlarmScreen({
    super.key,
    required this.taskId,
    required this.title,
    required this.body,
    required this.payloadType,
  });

  @override
  ConsumerState<AlarmScreen> createState() => _AlarmScreenState();
}

class _AlarmScreenState extends ConsumerState<AlarmScreen> {
  final VoiceService _voiceService = VoiceService();
  bool _hasAnnounced = false;

  @override
  void initState() {
    super.initState();
    _announceTask();
  }

  Future<void> _announceTask() async {
    if (_hasAnnounced) return;
    _hasAnnounced = true;

    // Delay slightly to ensure screen is visible
    await Future.delayed(const Duration(milliseconds: 500));
    
    final taskState = ref.read(tasksProvider);
    final allTasks = taskState.tasks;
    
    if (allTasks.isEmpty) return;
    
    final task = allTasks.firstWhere(
      (t) => t.id == widget.taskId,
      orElse: () => allTasks.first,
    );

    await _voiceService.announceTask(
      title: task.title,
      note: task.note,
      time: task.time,
    );
  }

  @override
  void dispose() {
    _voiceService.stopSpeaking();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final taskState = ref.watch(tasksProvider);
    final allTasks = taskState.tasks;
    
    // Find the task by ID (use dummy task if not found)
    final task = allTasks.isNotEmpty
        ? allTasks.firstWhere(
            (t) => t.id == widget.taskId,
            orElse: () => allTasks.first,
          )
        : null;

    if (task == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Task Alarm')),
        body: const Center(
          child: Text('Task not found'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Task Alarm'),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 20),
              
              // Alarm icon with animation
              Container(
                padding: const EdgeInsets.all(30),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.alarm,
                  size: 80,
                  color: Colors.red.shade400,
                ),
              ),
              
              const SizedBox(height: 32),
              
              // Task title
              Text(
                widget.title,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 12),
              
              // Task body/description
              if (widget.body.isNotEmpty)
                Text(
                  widget.body,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey.shade700,
                  ),
                  textAlign: TextAlign.center,
                ),
              
              const SizedBox(height: 32),
              
              // Task details card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: task.category.color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: task.category.color.withOpacity(0.3),
                    width: 2,
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Icon(
                          task.category.icon,
                          color: task.category.color,
                          size: 28,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          task.category.name.toUpperCase(),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: task.category.color,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.access_time,
                              size: 20,
                              color: Colors.grey.shade600,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              TaskValidationService.formatTimeRange(
                                task.time,
                                task.endTime,
                              ),
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: Colors.grey.shade800,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Icon(
                              Icons.calendar_today,
                              size: 20,
                              color: Colors.grey.shade600,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              task.date,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: Colors.grey.shade800,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              const Spacer(),
              
              // Action buttons
              Row(
                children: [
                  // Stop button
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey.shade700,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 2,
                      ),
                      onPressed: () async {
                        // Stop TTS first
                        await _voiceService.stopSpeaking();
                        // Stop: cancel all notifications for this task
                        await NotificationService().cancelNotificationsForTask(widget.taskId);
                        if (context.mounted) {
                          context.pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Alarm stopped'),
                              duration: Duration(seconds: 2),
                            ),
                          );
                        }
                      },
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.stop, size: 24),
                          SizedBox(width: 8),
                          Text(
                            'Stop',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  const SizedBox(width: 16),
                  
                  // Snooze button
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange.shade600,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 2,
                      ),
                      onPressed: () async {
                        // Stop TTS first
                        await _voiceService.stopSpeaking();
                        // Snooze 5 minutes
                        await NotificationService().snoozeTask(
                          taskId: widget.taskId,
                          title: widget.title,
                          body: widget.body,
                          minutes: 5,
                        );
                        if (context.mounted) {
                          context.pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Alarm snoozed for 5 minutes'),
                              duration: Duration(seconds: 2),
                            ),
                          );
                        }
                      },
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.snooze, size: 24),
                          SizedBox(width: 8),
                          Text(
                            'Snooze 5m',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
