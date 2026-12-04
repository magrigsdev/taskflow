import 'package:material_ui/material_ui.dart';

import '../models/task.dart';

class PriorityDot extends StatelessWidget {
  const PriorityDot({super.key, required this.task, this.radius = 8});

  final Task task;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final color = switch (task.priority) {
      Priority.low => Colors.green,
      Priority.medium => Colors.orange,
      Priority.high => Theme.of(context).colorScheme.error,
    };

    return Hero(
      tag: 'priority-${task.id}',
      child: CircleAvatar(radius: radius, backgroundColor: color),
    );
  }
}
