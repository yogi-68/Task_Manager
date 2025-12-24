import 'package:flutter/material.dart';
import 'package:flutter_riverpod_todo_app/data/data.dart';
import 'package:flutter_riverpod_todo_app/utils/utils.dart';

class RecurrenceSelection extends StatefulWidget {
  final RecurrenceType selectedRecurrence;
  final List<int> selectedCustomDays;
  final Function(RecurrenceType) onRecurrenceChanged;
  final Function(List<int>) onCustomDaysChanged;

  const RecurrenceSelection({
    super.key,
    required this.selectedRecurrence,
    required this.selectedCustomDays,
    required this.onRecurrenceChanged,
    required this.onCustomDaysChanged,
  });

  @override
  State<RecurrenceSelection> createState() => _RecurrenceSelectionState();
}

class _RecurrenceSelectionState extends State<RecurrenceSelection> {
  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recurrence',
          style: context.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: colors.primary.withOpacity(0.3)),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<RecurrenceType>(
              value: widget.selectedRecurrence,
              isExpanded: true,
              items: RecurrenceType.values.map((type) {
                return DropdownMenuItem(
                  value: type,
                  child: Text(type.displayName),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  widget.onRecurrenceChanged(value);
                }
              },
            ),
          ),
        ),
        if (widget.selectedRecurrence == RecurrenceType.custom) ...[
          const SizedBox(height: 20),
          Text(
            'Select Days of Month',
            style: context.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: colors.primary.withOpacity(0.3)),
            ),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(31, (index) {
                final day = index + 1;
                final isSelected = widget.selectedCustomDays.contains(day);
                
                return InkWell(
                  onTap: () {
                    setState(() {
                      final newDays = List<int>.from(widget.selectedCustomDays);
                      if (isSelected) {
                        newDays.remove(day);
                      } else {
                        newDays.add(day);
                      }
                      newDays.sort();
                      widget.onCustomDaysChanged(newDays);
                    });
                  },
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: isSelected ? colors.primary : colors.surface,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isSelected ? colors.primary : colors.outline,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        day.toString(),
                        style: TextStyle(
                          color: isSelected ? Colors.white : colors.onSurface,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ],
    );
  }
}
