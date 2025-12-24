import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod_todo_app/data/data.dart';
import 'package:flutter_riverpod_todo_app/providers/providers.dart';
import 'package:flutter_riverpod_todo_app/utils/utils.dart';

class TaskNotifier extends StateNotifier<TaskState> {
  final TaskRepository _repository;
  final _notificationService = NotificationService();

  TaskNotifier(this._repository) : super(const TaskState.initial()) {
    getTasks();
  }

  Future<void> createTask(Task task) async {
    try {
      final taskId = await _repository.addTask(task);
      
      print('📝 Task created with ID: $taskId');
      
      // Schedule notifications with the returned task ID
      await _notificationService.scheduleTaskNotifications(
        taskId: taskId,
        title: task.title,
        description: task.note,
        date: task.date,
        time: task.time,
      );
      
      // Print pending notifications for debugging
      await _notificationService.printPendingNotifications();
      
      getTasks();
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  Future<void> deleteTask(Task task) async {
    try {
      // Cancel notifications for this task
      if (task.id != null) {
        await _notificationService.cancelNotificationsForTask(task.id!);
      }
      
      await _repository.deleteTask(task);
      getTasks();
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  Future<void> editTask(Task task) async {
    try {
      print('✏️ Editing task ID: ${task.id}, Title: ${task.title}');
      
      // Cancel old notifications
      if (task.id != null) {
        await _notificationService.cancelNotificationsForTask(task.id!);
      }
      
      await _repository.updateTask(task);
      
      // Schedule new notifications
      if (task.id != null) {
        print('📅 Re-scheduling notifications for edited task...');
        await _notificationService.scheduleTaskNotifications(
          taskId: task.id!,
          title: task.title,
          description: task.note,
          date: task.date,
          time: task.time,
        );
        
        // Print pending notifications for debugging
        await _notificationService.printPendingNotifications();
      }
      
      getTasks();
    } catch (e) {
      print('❌ Error editing task: $e');
      debugPrint(e.toString());
    }
  }

  void getTasks() async {
    try {
      final tasks = await _repository.getAllTasks();
      state = state.copyWith(tasks: tasks);
    } catch (e) {
      debugPrint(e.toString());
    }
  }
}
