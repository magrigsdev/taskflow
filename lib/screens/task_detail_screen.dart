import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app_routes.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';
import '../widgets/priority_dot.dart';

class TaskDetailScreen extends StatelessWidget {
  const TaskDetailScreen({super.key, required this.taskId});

  final String taskId;

  Future<void> _editTask(BuildContext context, Task task) async {
    final updatedTask = await Navigator.pushNamed<Task>(
      context,
      AppRoutes.form,
      arguments: task,
    );
    if (!context.mounted || updatedTask == null) return;
    context.read<TaskProvider>().update(updatedTask);
  }

  Future<void> _confirmDeletion(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Supprimer la tâche ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    context.read<TaskProvider>().remove(taskId);
    Navigator.pop(context);
    messenger.showSnackBar(const SnackBar(content: Text('Tâche supprimée')));
  }

  @override
  Widget build(BuildContext context) {
    final task = context.watch<TaskProvider>().findById(taskId);
    if (task == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Détail de la tâche')),
        body: const Center(child: Text("Cette tâche n'existe plus")),
      );
    }

    final theme = Theme.of(context);
    final dueDate = DateFormat('dd/MM/yyyy').format(task.dueDate.toLocal());
    return Scaffold(
      appBar: AppBar(
        title: const Text('Détail de la tâche'),
        actions: [
          IconButton(
            tooltip: 'Supprimer',
            onPressed: () => _confirmDeletion(context),
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              PriorityDot(task: task, radius: 24),
              const SizedBox(width: 12),
              Text('Priorité : ${task.priority.label}'),
            ],
          ),
          const SizedBox(height: 16),
          Text(task.title, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text('Statut : ${task.status.label}'),
          Text(
            'Échéance : $dueDate',
            style: task.isOverdue
                ? TextStyle(color: theme.colorScheme.error)
                : null,
          ),
          const SizedBox(height: 16),
          Text(
            task.description.trim().isEmpty
                ? 'Pas de description'
                : task.description,
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () => context.read<TaskProvider>().changeStatus(task),
            child: const Text('Changer le statut'),
          ),
          OutlinedButton(
            onPressed: () => _editTask(context, task),
            child: const Text('Modifier'),
          ),
        ],
      ),
    );
  }
}
