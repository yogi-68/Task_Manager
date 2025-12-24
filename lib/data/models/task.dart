import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod_todo_app/utils/utils.dart';

enum RecurrenceType {
  none,
  daily,
  weekly,
  monthly,
  custom;

  String get displayName {
    switch (this) {
      case RecurrenceType.none:
        return 'One Time';
      case RecurrenceType.daily:
        return 'Daily';
      case RecurrenceType.weekly:
        return 'Weekly';
      case RecurrenceType.monthly:
        return 'Monthly';
      case RecurrenceType.custom:
        return 'Custom Days';
    }
  }
}

class Task extends Equatable {
  final int? id;
  final String title;
  final String note;
  final TaskCategory category;
  final String time;
  final String? endTime; // End time for time range
  final String date;
  final RecurrenceType recurrenceType;
  final List<int>? customDays; // For custom selected days (day of month: 1-31)
  
  const Task({
    this.id,
    required this.title,
    required this.category,
    required this.time,
    this.endTime,
    required this.date,
    required this.note,
    this.recurrenceType = RecurrenceType.none,
    this.customDays,
  });

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      TaskKeys.id: id,
      TaskKeys.title: title,
      TaskKeys.note: note,
      TaskKeys.category: category.name,
      TaskKeys.time: time,
      TaskKeys.endTime: endTime,
      TaskKeys.date: date,
      TaskKeys.recurrenceType: recurrenceType.name,
      TaskKeys.customDays: customDays?.join(','),
    };
  }

  factory Task.fromJson(Map<String, dynamic> map) {
    return Task(
      id: map[TaskKeys.id],
      title: map[TaskKeys.title],
      note: map[TaskKeys.note],
      category: TaskCategory.stringToTaskCategory(map[TaskKeys.category]),
      time: map[TaskKeys.time],
      endTime: map[TaskKeys.endTime],
      date: map[TaskKeys.date],
      recurrenceType: RecurrenceType.values.firstWhere(
        (e) => e.name == map[TaskKeys.recurrenceType],
        orElse: () => RecurrenceType.none,
      ),
      customDays: map[TaskKeys.customDays] != null && map[TaskKeys.customDays].toString().isNotEmpty
          ? map[TaskKeys.customDays].toString().split(',').map((e) => int.parse(e)).toList()
          : null,
    );
  }

  @override
  List<Object?> get props {
    return [
      id,
      title,
      note,
      category,
      time,
      endTime,
      date,
      recurrenceType,
      customDays,
    ];
  }

  Task copyWith({
    int? id,
    String? title,
    String? note,
    TaskCategory? category,
    String? time,
    String? endTime,
    String? date,
    RecurrenceType? recurrenceType,
    List<int>? customDays,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      note: note ?? this.note,
      category: category ?? this.category,
      time: time ?? this.time,
      endTime: endTime ?? this.endTime,
      date: date ?? this.date,
      recurrenceType: recurrenceType ?? this.recurrenceType,
      customDays: customDays ?? this.customDays,
    );
  }
}
