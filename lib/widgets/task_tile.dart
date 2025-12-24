import 'package:flutter/material.dart';
import 'package:flutter_riverpod_todo_app/data/data.dart';
import 'package:flutter_riverpod_todo_app/utils/utils.dart';
import 'package:gap/gap.dart';

class TaskTile extends StatelessWidget {
  const TaskTile({
    super.key,
    required this.task,
    this.onEdit,
  });

  final Task task;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final style = context.textTheme;
    final colors = context.colorScheme;
    final categoryColor = task.category.color;

    // Create gradient colors
    final gradientColors = [
      categoryColor.withOpacity(0.15),
      categoryColor.withOpacity(0.05),
    ];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: categoryColor.withOpacity(0.3),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: categoryColor.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            // Color bar on top
            border: Border(
              top: BorderSide(
                color: categoryColor,
                width: 3,
              ),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Category Icon
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        categoryColor.withOpacity(0.3),
                        categoryColor.withOpacity(0.15),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    task.category.icon,
                    color: categoryColor,
                    size: 28,
                  ),
                ),
                const Gap(16),
                
                // Task Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title
                      Text(
                        task.title,
                        style: style.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                          height: 1.2,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const Gap(6),
                      
                      // Time and Recurrence
                      Row(
                        children: [
                          Icon(
                            Icons.access_time,
                            size: 16,
                            color: colors.onSurface.withOpacity(0.6),
                          ),
                          const Gap(4),
                          Flexible(
                            child: Text(
                              TaskValidationService.formatTimeRange(
                                task.time,
                                task.endTime,
                              ),
                              style: style.bodyMedium?.copyWith(
                                color: colors.onSurface.withOpacity(0.7),
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (task.recurrenceType != RecurrenceType.none) ...[
                            const Gap(8),
                            Icon(
                              Icons.repeat,
                              size: 16,
                              color: categoryColor,
                            ),
                            const Gap(4),
                            Flexible(
                              child: Text(
                                task.recurrenceType.displayName,
                                style: style.bodySmall?.copyWith(
                                  color: categoryColor,
                                  fontWeight: FontWeight.w600,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ],
                      ),
                      
                      // Note preview (if exists)
                      if (task.note.isNotEmpty) ...[
                        const Gap(6),
                        Text(
                          task.note,
                          style: style.bodySmall?.copyWith(
                            color: colors.onSurface.withOpacity(0.5),
                            fontSize: 13,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                
                // Edit Button
                Container(
                  decoration: BoxDecoration(
                    color: categoryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: IconButton(
                    icon: Icon(
                      Icons.edit_outlined,
                      color: categoryColor,
                      size: 22,
                    ),
                    onPressed: onEdit,
                    tooltip: 'Edit Task',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
