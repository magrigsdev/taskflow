import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../models/task.dart';

class TaskTile extends StatelessWidget {
  const TaskTile({super.key, required this.task});

  final Task task;

  Color _getPriorityColor() {
    // Chaque valeur de l’enum Priority correspond à une couleur.
    return switch (task.priority) {
      Priority.low => Colors.green,
      Priority.medium => Colors.orange,
      Priority.high => Colors.red,
    };
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      // La pastille indique la priorité de la tâche.
      leading: CircleAvatar(
        radius: 8,
        backgroundColor: _getPriorityColor(),
      ),
      title: Text(
        task.title,
        style: TextStyle(
          // Barre le titre quand la tâche est terminée.
          decoration: task.status == TaskStatus.done
              ? TextDecoration.lineThrough
              : TextDecoration.none,
        ),
      ),
      subtitle: Text(
        // Affiche la date locale, comme dans le calcul du retard.
        DateFormat('dd/MM/yyyy').format(task.dueDate.toLocal()),
        // Sans couleur explicite, le texte suit le thème de l’application.
        style: task.isOverdue ? const TextStyle(color: Colors.red) : null,
      ),
    );
  }
}