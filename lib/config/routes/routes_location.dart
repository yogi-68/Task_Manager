import 'package:flutter/foundation.dart' show immutable;

@immutable
class RouteLocation {
  const RouteLocation._();

  static String get home => '/home';
  static String get createTask => '/createTask';
  static String get settings => '/settings';
  static String get calendar => '/calendar';
  static String get video => '/video';
}
