import 'package:material_ui/material_ui.dart';

import '../models/task.dart';
import '../widgets/task_tile.dart';
import 'task_form_screen.dart';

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

  Future<void> _openTaskForm({Task? task}) async {
    final savedTask = await Navigator.push<Task>(
      context,
      MaterialPageRoute<Task>(builder: (context) => TaskFormScreen(task: task)),
    );
    if (!mounted || savedTask == null) return;

    if (task == null) {
      setState(() => _tasks.add(savedTask));
      return;
    }

    final index = _tasks.indexWhere((item) => item.id == task.id);
    if (index == -1) return;
    setState(() => _tasks[index] = savedTask);
  }

  void _deleteTask(Task task) {
    setState(() => _tasks.removeWhere((item) => item.id == task.id));
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Tâche supprimée')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('TaskFlow')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openTaskForm(),
        tooltip: 'Ajouter une tâche',
        child: const Icon(Icons.add),
      ),
      body: _tasks.isEmpty
          ? const Center(child: Text('Aucune tâche pour le moment'))
          : ListView.builder(
              itemCount: _tasks.length,
              itemBuilder: (context, index) {
                final task = _tasks[index];
                return Dismissible(
                  key: ValueKey(task.id),
                  onDismissed: (_) => _deleteTask(task),
                  child: InkWell(
                    onTap: () => _openTaskForm(task: task),
                    child: TaskTile(task: task),
                  ),
                );
              },
            ),
    );
  }
}
