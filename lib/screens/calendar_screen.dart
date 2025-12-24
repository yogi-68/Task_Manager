import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:flutter_riverpod_todo_app/data/data.dart';
import 'package:flutter_riverpod_todo_app/providers/providers.dart';
import 'package:flutter_riverpod_todo_app/utils/utils.dart';
import 'package:flutter_riverpod_todo_app/widgets/widgets.dart';
import 'package:flutter_riverpod_todo_app/config/config.dart';
import 'package:go_router/go_router.dart';
import 'package:gap/gap.dart';

class CalendarScreen extends ConsumerStatefulWidget {
  static CalendarScreen builder(
    BuildContext context,
    GoRouterState state,
  ) =>
      const CalendarScreen();

  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  late DateTime _focusedDay;
  late DateTime _selectedDay;
  CalendarFormat _calendarFormat = CalendarFormat.month;

  @override
  void initState() {
    super.initState();
    _focusedDay = DateTime.now();
    _selectedDay = DateTime.now();
  }

  List<Task> _getTasksForDay(DateTime day, List<Task> allTasks) {
    return allTasks.where((task) {
      final taskDate = Helpers.stringToDateTime(task.date);
      return taskDate.year == day.year &&
          taskDate.month == day.month &&
          taskDate.day == day.day;
    }).toList();
  }

  Map<DateTime, List<Task>> _getTasksForMonth(DateTime month, List<Task> allTasks) {
    final Map<DateTime, List<Task>> tasksByDay = {};
    for (var task in allTasks) {
      final taskDate = Helpers.stringToDateTime(task.date);
      final dateKey = DateTime(taskDate.year, taskDate.month, taskDate.day);
      if (tasksByDay[dateKey] == null) {
        tasksByDay[dateKey] = [];
      }
      tasksByDay[dateKey]!.add(task);
    }
    return tasksByDay;
  }

  void _editTask(Task task) {
    context.push(RouteLocation.createTask, extra: task);
  }

  @override
  Widget build(BuildContext context) {
    final taskState = ref.watch(tasksProvider);
    final allTasks = taskState.tasks;
    final selectedDayTasks = _getTasksForDay(_selectedDay, allTasks);
    final tasksByDay = _getTasksForMonth(_focusedDay, allTasks);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendar'),
        actions: [
          IconButton(
            icon: const Icon(Icons.home),
            onPressed: () => context.go(RouteLocation.home),
            tooltip: 'Home',
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.push(RouteLocation.settings),
            tooltip: 'Settings',
          ),
        ],
      ),
      body: Column(
        children: [
          // Calendar widget
          Card(
            margin: const EdgeInsets.all(8.0),
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: TableCalendar(
              firstDay: DateTime(2020),
              lastDay: DateTime(2060),
              focusedDay: _focusedDay,
              selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
              calendarFormat: _calendarFormat,
              startingDayOfWeek: StartingDayOfWeek.monday,
              
              // Event loader - shows markers for days with tasks
              eventLoader: (day) {
                final dateKey = DateTime(day.year, day.month, day.day);
                return tasksByDay[dateKey] ?? [];
              },

              // Calendar style
              calendarStyle: CalendarStyle(
                todayDecoration: BoxDecoration(
                  color: context.colorScheme.primary.withOpacity(0.5),
                  shape: BoxShape.circle,
                ),
                selectedDecoration: BoxDecoration(
                  color: context.colorScheme.primary,
                  shape: BoxShape.circle,
                ),
                markerDecoration: BoxDecoration(
                  color: context.colorScheme.secondary,
                  shape: BoxShape.circle,
                ),
                markersMaxCount: 3,
                outsideDaysVisible: false,
                weekendTextStyle: TextStyle(
                  color: Colors.red.shade400,
                ),
              ),

              // Header style
              headerStyle: HeaderStyle(
                formatButtonVisible: true,
                titleCentered: true,
                formatButtonShowsNext: false,
                formatButtonDecoration: BoxDecoration(
                  color: context.colorScheme.primary,
                  borderRadius: BorderRadius.circular(8),
                ),
                formatButtonTextStyle: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                ),
                leftChevronIcon: Icon(
                  Icons.chevron_left,
                  color: context.colorScheme.primary,
                ),
                rightChevronIcon: Icon(
                  Icons.chevron_right,
                  color: context.colorScheme.primary,
                ),
              ),

              // Day selection
              onDaySelected: (selectedDay, focusedDay) {
                setState(() {
                  _selectedDay = selectedDay;
                  _focusedDay = focusedDay;
                });
                // Also update the global date provider
                ref.read(dateProvider.notifier).state = selectedDay;
              },

              // Format change (month/2weeks/week)
              onFormatChanged: (format) {
                setState(() {
                  _calendarFormat = format;
                });
              },

              // Page change
              onPageChanged: (focusedDay) {
                setState(() {
                  _focusedDay = focusedDay;
                });
              },
            ),
          ),

          // Task count summary
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  Helpers.dateFormatter(_selectedDay),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: context.colorScheme.primary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${selectedDayTasks.length} ${selectedDayTasks.length == 1 ? 'Task' : 'Tasks'}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const Divider(),

          // Tasks for selected day
          Expanded(
            child: selectedDayTasks.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.event_available,
                          size: 80,
                          color: Colors.grey.shade300,
                        ),
                        const Gap(16),
                        Text(
                          'No tasks for this day',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const Gap(24),
                        ElevatedButton.icon(
                          onPressed: () {
                            ref.read(dateProvider.notifier).state = _selectedDay;
                            context.push(RouteLocation.createTask);
                          },
                          icon: const Icon(Icons.add),
                          label: const Text('Add Task'),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: selectedDayTasks.length,
                    itemBuilder: (context, index) {
                      final task = selectedDayTasks[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: TaskTile(
                          task: task,
                          onEdit: () => _editTask(task),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          ref.read(dateProvider.notifier).state = _selectedDay;
          context.push(RouteLocation.createTask);
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Task'),
      ),
    );
  }
}
