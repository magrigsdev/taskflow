import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/task.dart';
import '../providers/task_provider.dart';
import '../widgets/progress_header.dart';
import '../widgets/task_tile.dart';
import '../app_routes.dart';

class TaskListScreen extends StatelessWidget {
  const TaskListScreen({super.key});

  Future<void> _openTaskForm(BuildContext context) async {
    final savedTask = await Navigator.pushNamed<Task>(context, AppRoutes.form);
    if (!context.mounted || savedTask == null) return;
    context.read<TaskProvider>().add(savedTask);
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
      appBar: AppBar(
        title: const Text('TaskFlow'),
        actions: [
          IconButton(
            tooltip: 'Paramètres',
            icon: const Icon(Icons.settings),
            onPressed: () =>
                Navigator.pushNamed<void>(context, AppRoutes.settings),
          ),
        ],
      ),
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
                          onTap: () => Navigator.pushNamed<void>(
                            context,
                            AppRoutes.detail,
                            arguments: task.id,
                          ),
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
