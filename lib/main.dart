import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'models/task.dart';
import 'providers/task_provider.dart';
import 'screens/task_list_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => TaskProvider()
        ..add(
          Task(
            id: '1',
            title: 'Maquetter les écrans',
            priority: Priority.high,
            dueDate: DateTime(2026, 12, 1),
          ),
        )
        ..add(
          Task(
            id: '2',
            title: "Développer l'interface utilisateur",
            priority: Priority.medium,
            dueDate: DateTime(2026, 12, 15),
          ),
        )
        ..add(
          Task(
            id: '3',
            title: 'Rédiger la documentation',
            priority: Priority.low,
            dueDate: DateTime(2026, 12, 30),
          ),
        ),
      child: const MaterialApp(home: TaskListScreen()),
    );
  }
}
