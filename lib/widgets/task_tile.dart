import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../models/task.dart';
import 'priority_dot.dart';

class TaskTile extends StatelessWidget {
  const TaskTile({
    super.key,
    required this.task,
    this.onTap,
    this.onNextStatus,
  });

  final Task task;
  final VoidCallback? onTap;
  final VoidCallback? onNextStatus;

  @override
  Widget build(BuildContext context) {
    final dueDate = DateFormat('dd/MM/yyyy').format(task.dueDate.toLocal());
    return ListTile(
      onTap: onTap,
      leading: PriorityDot(task: task),
      title: Text(
        task.title,
        style: TextStyle(
          decoration: task.status == TaskStatus.done
              ? TextDecoration.lineThrough
              : TextDecoration.none,
        ),
      ),
      subtitle: Text(
        '${task.status.label} : échéance $dueDate',
        style: task.isOverdue
            ? TextStyle(color: Theme.of(context).colorScheme.error)
            : null,
      ),
      trailing: IconButton(
        icon: const Icon(Icons.sync),
        tooltip: 'Passer à « ${task.status.next.label} »',
        onPressed: onNextStatus,
      ),
    );
  }
}
