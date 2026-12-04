import 'package:material_ui/material_ui.dart';

import 'models/task.dart';
import 'screens/settings_screen.dart';
import 'screens/task_detail_screen.dart';
import 'screens/task_form_screen.dart';
import 'screens/task_list_screen.dart';

class AppRoutes {
  static const home = '/';
  static const detail = '/task';
  static const form = '/form';
  static const settings = '/settings';

  static Route<dynamic>? onGenerateRoute(RouteSettings routeSettings) {
    switch (routeSettings.name) {
      case home:
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (_) => const TaskListScreen(),
        );
      case detail:
        final taskId = routeSettings.arguments as String;
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (_) => TaskDetailScreen(taskId: taskId),
        );
      case form:
        final task = routeSettings.arguments as Task?;
        return MaterialPageRoute<Task>(
          settings: routeSettings,
          builder: (_) => TaskFormScreen(task: task),
        );
      case settings:
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (_) => const SettingsScreen(),
        );
    }
    return null;
  }
}
