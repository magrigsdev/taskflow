import 'package:material_ui/material_ui.dart';

import '../models/task.dart';
import '../widgets/task_tile.dart';

// Écran principal qui affiche la liste des tâches.
class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  // Données temporaires pour vérifier l’affichage.
  final List<Task> _tasks = [
    Task(
      id: '1',
      title: 'Maquetter les écrans',
      priority: Priority.high,
      dueDate: DateTime(2026, 12, 1),
    ),
    Task(
      id: '2',
      title: "Développer l'interface utilisateur",
      priority: Priority.medium,
      dueDate: DateTime(2026, 12, 15),
    ),
    Task(
      id: '3',
      title: 'Rédiger la documentation',
      priority: Priority.low,
      dueDate: DateTime(2026, 12, 30),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('TaskFlow'),
      ),
      // Affiche un message si la liste est vide.
      body: _tasks.isEmpty
          ? const Center(
              child: Text('Aucune tâche pour le moment'),
            )
          : ListView.builder(
              itemCount: _tasks.length,
              itemBuilder: (context, index) {
                final task = _tasks[index];

                // TaskTile se charge de l’affichage de chaque tâche.
                return TaskTile(task: task);
              },
            ),
    );
  }
}