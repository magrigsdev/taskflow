import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/task.dart';
import '../providers/task_provider.dart';
import '../widgets/progress_header.dart';
import '../widgets/task_tile.dart';
import 'task_form_screen.dart';

class TaskListScreen extends StatelessWidget {
  const TaskListScreen({super.key});

  Future<void> _openTaskForm(BuildContext context, {Task? task}) async {
    final savedTask = await Navigator.push<Task>(
      context,
      MaterialPageRoute<Task>(builder: (context) => TaskFormScreen(task: task)),
    );
    if (!context.mounted || savedTask == null) return;

    final provider = context.read<TaskProvider>();
    if (task == null) {
      provider.add(savedTask);
    } else {
      provider.update(savedTask);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TaskProvider>();
    if (provider.isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('TaskFlow')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final tasks = provider.tasks;

    return Scaffold(
      appBar: AppBar(title: const Text('TaskFlow')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openTaskForm(context),
        tooltip: 'Ajouter une tâche',
        child: const Icon(Icons.add),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ProgressHeader(
            doneCount: provider.doneCount,
            totalCount: provider.allTasks.length,
            progress: provider.progress,
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                for (final status in <TaskStatus?>[null, ...TaskStatus.values])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(status?.label ?? 'Toutes'),
                      selected: provider.filter == status,
                      onSelected: (_) =>
                          context.read<TaskProvider>().setFilter(status),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: tasks.isEmpty
                ? const Center(child: Text('Aucune tâche pour le moment'))
                : ListView.builder(
                    itemCount: tasks.length,
                    itemBuilder: (context, index) {
                      final task = tasks[index];
                      return Dismissible(
                        key: ValueKey(task.id),
                        onDismissed: (_) {
                          context.read<TaskProvider>().remove(task.id);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Tâche supprimée')),
                          );
                        },
                        child: TaskTile(
                          task: task,
                          onTap: () => _openTaskForm(context, task: task),
                          onNextStatus: () =>
                              context.read<TaskProvider>().changeStatus(task),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
