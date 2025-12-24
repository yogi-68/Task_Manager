import 'package:flutter/material.dart';
import '../data/models/task.dart';
import '../utils/utils.dart';
import 'package:gap/gap.dart';

class DailyTimelineView extends StatelessWidget {
  final List<Task> tasks;
  final Function(Task) onEditTask;

  const DailyTimelineView({
    super.key,
    required this.tasks,
    required this.onEditTask,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    
    // Sort tasks by time
    final sortedTasks = List<Task>.from(tasks);
    sortedTasks.sort((a, b) {
      final timeA = Helpers.stringToTimeOfDay(a.time);
      final timeB = Helpers.stringToTimeOfDay(b.time);
      final minutesA = timeA.hour * 60 + timeA.minute;
      final minutesB = timeB.hour * 60 + timeB.minute;
      return minutesA.compareTo(minutesB);
    });

    if (sortedTasks.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.event_available,
              size: 80,
              color: colors.primary.withOpacity(0.3),
            ),
            const Gap(16),
            Text(
              'No tasks scheduled',
              style: TextStyle(
                fontSize: 18,
                color: colors.onSurface.withOpacity(0.5),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: sortedTasks.length,
      itemBuilder: (context, index) {
        final task = sortedTasks[index];
        final categoryColor = task.category.color;
        final isLast = index == sortedTasks.length - 1;

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Timeline column
              SizedBox(
                width: 80,
                child: Column(
                  children: [
                    // Time
                    Text(
                      task.time,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: categoryColor,
                      ),
                    ),
                    if (task.endTime != null) ...[
                      const Gap(4),
                      Text(
                        task.endTime!,
                        style: TextStyle(
                          fontSize: 12,
                          color: colors.onSurface.withOpacity(0.5),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              
              // Timeline indicator
              Column(
                children: [
                  // Dot
                  Container(
                    margin: const EdgeInsets.only(top: 4),
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      color: categoryColor,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white,
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: categoryColor.withOpacity(0.3),
                          blurRadius: 4,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                  ),
                  // Line
                  if (!isLast)
                    Expanded(
                      child: Container(
                        width: 2.5,
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              categoryColor.withOpacity(0.4),
                              index + 1 < sortedTasks.length
                                  ? sortedTasks[index + 1].category.color.withOpacity(0.4)
                                  : categoryColor.withOpacity(0.1),
                            ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              
              const Gap(16),
              
              // Task content
              Expanded(
                child: GestureDetector(
                  onTap: () => onEditTask(task),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          categoryColor.withOpacity(0.12),
                          categoryColor.withOpacity(0.04),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: categoryColor.withOpacity(0.3),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: categoryColor.withOpacity(0.1),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              task.category.icon,
                              color: categoryColor,
                              size: 24,
                            ),
                            const Gap(12),
                            Expanded(
                              child: Text(
                                task.title,
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                  height: 1.2,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        if (task.note.isNotEmpty) ...[
                          const Gap(8),
                          Text(
                            task.note,
                            style: TextStyle(
                              fontSize: 14,
                              color: colors.onSurface.withOpacity(0.6),
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                        const Gap(8),
                        Row(
                          children: [
                            if (task.recurrenceType != RecurrenceType.none) ...[
                              Icon(
                                Icons.repeat,
                                size: 14,
                                color: categoryColor,
                              ),
                              const Gap(4),
                              Text(
                                task.recurrenceType.displayName,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: categoryColor,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const Gap(8),
                            ],
                            Icon(
                              Icons.schedule,
                              size: 14,
                              color: colors.onSurface.withOpacity(0.6),
                            ),
                            const Gap(4),
                            Text(
                              task.endTime != null
                                  ? _getDurationText(task)
                                  : '1 hour',
                              style: TextStyle(
                                fontSize: 12,
                                color: colors.onSurface.withOpacity(0.6),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _getDurationText(Task task) {
    final durationMinutes = TaskValidationService.getTaskDurationMinutes(task);
    final hours = durationMinutes ~/ 60;
    final minutes = durationMinutes % 60;
    
    if (hours > 0 && minutes > 0) {
      return '$hours hr $minutes min';
    } else if (hours > 0) {
      return '$hours hour${hours > 1 ? 's' : ''}';
    } else {
      return '$minutes min';
    }
  }
}
