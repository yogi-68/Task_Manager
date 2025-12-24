import 'package:flutter/material.dart';
import 'package:flutter_riverpod_todo_app/data/data.dart';
import 'package:flutter_riverpod_todo_app/utils/utils.dart';
import 'package:flutter_riverpod_todo_app/widgets/circle_container.dart';
import 'package:gap/gap.dart';

class TaskDetails extends StatelessWidget {
  const TaskDetails({super.key, required this.task});

  final Task task;

  @override
  Widget build(BuildContext context) {
    final style = context.textTheme;

    return Padding(
      padding: const EdgeInsets.all(30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CircleContainer(
            color: task.category.color.withOpacity(0.3),
            child: Icon(
              task.category.icon,
              color: task.category.color,
            ),
          ),
          const Gap(16),
          Text(
            task.title,
            style: style.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
          Text(task.time, style: style.titleMedium),
          const Gap(16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Scheduled for '),
              Text(
                task.date,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          if (task.recurrenceType != RecurrenceType.none) ...[
            const Gap(8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.repeat,
                  color: task.category.color,
                  size: 20,
                ),
                const Gap(8),
                Text(
                  task.recurrenceType.displayName,
                  style: TextStyle(
                    color: task.category.color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
          if (task.customDays != null && task.customDays!.isNotEmpty) ...[
            const Gap(8),
            Wrap(
              spacing: 4,
              children: task.customDays!.map((day) {
                return Chip(
                  label: Text('$day'),
                  backgroundColor: task.category.color.withOpacity(0.2),
                  labelStyle: TextStyle(
                    color: task.category.color,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                );
              }).toList(),
            ),
          ],
          const Gap(16),
          Divider(
            color: task.category.color,
            thickness: 1.5,
          ),
          const Gap(16),
          Text(
            task.note.isEmpty
                ? 'There is no additional note for this task'
                : task.note,
            style: context.textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
