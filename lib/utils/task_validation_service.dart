import 'package:flutter/material.dart';
import '../data/models/task.dart';
import 'helpers.dart';

class TaskValidationService {
  /// Checks if a task time overlaps with existing tasks on the same date
  static bool hasTimeOverlap(
    Task newTask,
    List<Task> existingTasks, {
    int? excludeTaskId, // Exclude this task ID when editing
  }) {
    // Parse new task time
    final newStartTime = Helpers.stringToTimeOfDay(newTask.time);

    // If no end time, assume 1 hour duration
    final newEndTime = newTask.endTime != null
        ? Helpers.stringToTimeOfDay(newTask.endTime!)
        : TimeOfDay(
            hour: (newStartTime.hour + 1) % 24,
            minute: newStartTime.minute,
          );

    final newStartMinutes = newStartTime.hour * 60 + newStartTime.minute;
    final newEndMinutes = newEndTime.hour * 60 + newEndTime.minute;

    // Check each existing task on the same date
    for (final existingTask in existingTasks) {
      // Skip if it's the same task (when editing)
      if (excludeTaskId != null && existingTask.id == excludeTaskId) {
        continue;
      }

      // Skip if not the same date
      if (existingTask.date != newTask.date) {
        continue;
      }

      final existingStartTime = Helpers.stringToTimeOfDay(existingTask.time);

      final existingEndTime = existingTask.endTime != null
          ? Helpers.stringToTimeOfDay(existingTask.endTime!)
          : TimeOfDay(
              hour: (existingStartTime.hour + 1) % 24,
              minute: existingStartTime.minute,
            );

      final existingStartMinutes = existingStartTime.hour * 60 + existingStartTime.minute;
      final existingEndMinutes = existingEndTime.hour * 60 + existingEndTime.minute;

      // Check for overlap
      // Overlap occurs if: new task starts before existing ends AND new task ends after existing starts
      if (newStartMinutes < existingEndMinutes && newEndMinutes > existingStartMinutes) {
        return true; // Overlap detected
      }
    }

    return false; // No overlap
  }

  /// Get the conflicting task if there's an overlap
  static Task? getConflictingTask(
    Task newTask,
    List<Task> existingTasks, {
    int? excludeTaskId,
  }) {
    final newStartTime = Helpers.stringToTimeOfDay(newTask.time);

    final newEndTime = newTask.endTime != null
        ? Helpers.stringToTimeOfDay(newTask.endTime!)
        : TimeOfDay(
            hour: (newStartTime.hour + 1) % 24,
            minute: newStartTime.minute,
          );

    final newStartMinutes = newStartTime.hour * 60 + newStartTime.minute;
    final newEndMinutes = newEndTime.hour * 60 + newEndTime.minute;

    for (final existingTask in existingTasks) {
      if (excludeTaskId != null && existingTask.id == excludeTaskId) {
        continue;
      }

      if (existingTask.date != newTask.date) {
        continue;
      }

      final existingStartTime = Helpers.stringToTimeOfDay(existingTask.time);

      final existingEndTime = existingTask.endTime != null
          ? Helpers.stringToTimeOfDay(existingTask.endTime!)
          : TimeOfDay(
              hour: (existingStartTime.hour + 1) % 24,
              minute: existingStartTime.minute,
            );

      final existingStartMinutes = existingStartTime.hour * 60 + existingStartTime.minute;
      final existingEndMinutes = existingEndTime.hour * 60 + existingEndTime.minute;

      if (newStartMinutes < existingEndMinutes && newEndMinutes > existingStartMinutes) {
        return existingTask; // Return the conflicting task
      }
    }

    return null;
  }

  /// Format time range for display
  static String formatTimeRange(String startTime, String? endTime) {
    if (endTime == null || endTime.isEmpty) {
      return startTime;
    }
    return '$startTime - $endTime';
  }

  /// Get task duration in minutes
  static int getTaskDurationMinutes(Task task) {
    final startTime = Helpers.stringToTimeOfDay(task.time);

    if (task.endTime == null) return 60; // Default 1 hour

    final endTime = Helpers.stringToTimeOfDay(task.endTime!);

    final startMinutes = startTime.hour * 60 + startTime.minute;
    final endMinutes = endTime.hour * 60 + endTime.minute;

    return endMinutes > startMinutes 
        ? endMinutes - startMinutes 
        : (1440 - startMinutes) + endMinutes; // Handle crossing midnight
  }
}
