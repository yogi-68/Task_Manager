import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod_todo_app/config/config.dart';
import 'package:flutter_riverpod_todo_app/data/data.dart';
import 'package:flutter_riverpod_todo_app/providers/providers.dart';
import 'package:flutter_riverpod_todo_app/utils/utils.dart';
import 'package:flutter_riverpod_todo_app/widgets/widgets.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

// Provider for view mode (list or timeline)
final viewModeProvider = StateProvider<bool>((ref) => false); // false = list, true = timeline

class HomeScreen extends ConsumerWidget {
  static HomeScreen builder(
    BuildContext context,
    GoRouterState state,
  ) =>
      const HomeScreen();
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final deviceSize = context.deviceSize;
    final date = ref.watch(dateProvider);
    final taskState = ref.watch(tasksProvider);
    final todayTasks = _getTodayTasks(taskState.tasks, ref);
    final isTimelineView = ref.watch(viewModeProvider);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(
              Icons.videocam,
              color: Colors.white,
            ),
            onPressed: () => context.push(RouteLocation.video),
            tooltip: 'Video & Obstacle Detection',
          ),
          IconButton(
            icon: const Icon(
              Icons.calendar_month,
              color: Colors.white,
            ),
            onPressed: () => context.push(RouteLocation.calendar),
            tooltip: 'Calendar View',
          ),
          IconButton(
            icon: Icon(
              isTimelineView ? Icons.view_list : Icons.timeline,
              color: Colors.white,
            ),
            onPressed: () => ref.read(viewModeProvider.notifier).state = !isTimelineView,
            tooltip: isTimelineView ? 'List View' : 'Timeline View',
          ),
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.white),
            onPressed: () => context.push(RouteLocation.settings),
            tooltip: 'Settings',
          ),
        ],
      ),
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          AppBackground(
            headerHeight: deviceSize.height * 0.3,
            header: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  InkWell(
                    onTap: () => Helpers.selectDate(context, ref),
                    child: DisplayWhiteText(
                      text: Helpers.dateFormatter(date),
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                  const DisplayWhiteText(text: 'My Todo List', size: 40),
                  const SizedBox(height: 10),
                  // Obstacle Detection quick access
                  OutlinedButton.icon(
                    onPressed: () => context.push(RouteLocation.video),
                    icon: const Icon(Icons.sensors),
                    label: const Text('Obstacle Detection'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white70),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: 130,
            left: 0,
            right: 0,
            bottom: 0,
            child: SafeArea(
              child: isTimelineView
                  ? DailyTimelineView(
                      tasks: todayTasks,
                      onEditTask: (task) => _editTask(context, task),
                    )
                  : SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          DisplayListOfTasks(
                            tasks: todayTasks,
                          ),
                          const Gap(20),
                          // Test notification button
                          OutlinedButton.icon(
                            onPressed: () async {
                              await NotificationService().scheduleTestTaskNotification();
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Test notification scheduled for 2 minutes from now!'),
                                    duration: Duration(seconds: 3),
                                  ),
                                );
                              }
                            },
                            icon: const Icon(Icons.notifications_active),
                            label: const Text('Test Notification (2 min)'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.orange,
                              side: const BorderSide(color: Colors.orange),
                            ),
                          ),
                          const Gap(12),
                          ElevatedButton(
                            onPressed: () => context.push(RouteLocation.createTask),
                            child: const Padding(
                              padding: EdgeInsets.all(8.0),
                              child: DisplayWhiteText(
                                text: 'Add New Task',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ),
          // Floating Action Button
          if (isTimelineView)
            Positioned(
              bottom: 24,
              right: 24,
              child: FloatingActionButton.extended(
                onPressed: () => context.push(RouteLocation.createTask),
                icon: const Icon(Icons.add),
                label: const Text('Add Task'),
                backgroundColor: context.colorScheme.primary,
              ),
            ),
        ],
      ),
    );
  }

  void _editTask(BuildContext context, Task task) {
    context.push(
      RouteLocation.createTask,
      extra: task.toJson(),
    );
  }

  List<Task> _getTodayTasks(List<Task> tasks, WidgetRef ref) {
    final date = ref.watch(dateProvider);
    final List<Task> filteredTask = [];

    for (var task in tasks) {
      final isTaskDay = Helpers.isTaskFromSelectedDate(task, date);
      if (isTaskDay) {
        filteredTask.add(task);
      }
    }
    return filteredTask;
  }
}
