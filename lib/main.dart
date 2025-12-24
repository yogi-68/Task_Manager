import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod_todo_app/app/app.dart';
import 'package:flutter_riverpod_todo_app/utils/utils.dart';
import 'package:flutter_riverpod_todo_app/screens/screens.dart';
import 'package:flutter_riverpod_todo_app/config/config.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize notification service with callback for handling notification taps
  print('🚀 Initializing notification service...');
  final notificationService = NotificationService();
  await notificationService.initialize(
    onSelectNotification: (payload) async {
      if (payload == null) return;
      
      try {
        final data = jsonDecode(payload) as Map<String, dynamic>;
        final taskId = data['taskId'] as int;
        final type = data['type'] as String? ?? 'alarm';
        final title = data['title'] as String? ?? 'Task';
        final body = data['body'] as String? ?? '';

        print('🔔 Notification tapped: $title (type: $type, taskId: $taskId)');

        // Navigate to AlarmScreen when notification is tapped
        navigationKey.currentState?.push(
          MaterialPageRoute(
            builder: (_) => AlarmScreen(
              taskId: taskId,
              title: title,
              body: body,
              payloadType: type,
            ),
          ),
        );
      } catch (e) {
        print('❌ Error parsing notification payload: $e');
      }
    },
  );
  print('✅ Notification service initialized!');
  
  // Show test notification to verify setup
  await notificationService.showTestNotification();

  runApp(
    const ProviderScope(
      child: FlutterRiverpodTodoApp(),
    ),
  );
}
