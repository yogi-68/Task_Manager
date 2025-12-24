import 'package:flutter_riverpod_todo_app/config/config.dart';
import 'package:flutter_riverpod_todo_app/screens/screens.dart';
import 'package:go_router/go_router.dart';

final appRoutes = [
  GoRoute(
    path: RouteLocation.home,
    parentNavigatorKey: navigationKey,
    builder: HomeScreen.builder,
  ),
  GoRoute(
    path: RouteLocation.createTask,
    parentNavigatorKey: navigationKey,
    builder: CreateTaskScreen.builder,
  ),
  GoRoute(
    path: RouteLocation.settings,
    parentNavigatorKey: navigationKey,
    builder: SettingsScreen.builder,
  ),
  GoRoute(
    path: RouteLocation.calendar,
    parentNavigatorKey: navigationKey,
    builder: CalendarScreen.builder,
  ),
  GoRoute(
    path: RouteLocation.video,
    parentNavigatorKey: navigationKey,
    builder: VideoScreen.builder,
  ),
];
