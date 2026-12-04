enum Priority {
  low('Basse'),
  medium('Moyenne'),
  high('Haute');

  const Priority(this.label);

  // Texte à afficher dans l’interface.
  final String label;
}

enum TaskStatus {
  todo('À faire'),
  inProgress('En cours'),
  done('Terminé');

  const TaskStatus(this.label);

  final String label;

  // Après « Terminé », le modulo ramène au premier statut, « À faire ».
  TaskStatus get next =>
      TaskStatus.values[(index + 1) % TaskStatus.values.length];
}

class Task {
  const Task({
    // `this.champ` affecte directement l’argument au champ de la tâche.
    required this.id,
    required this.title,
    this.description = '',
    this.priority = Priority.medium,
    this.status = TaskStatus.todo,
    required this.dueDate,
  });

  factory Task.fromJson(Map<String, dynamic> json) => Task(
    id: json['id'] as String,
    title: json['title'] as String,
    description: json['description'] as String? ?? '',
    priority: Priority.values.byName(json['priority'] as String),
    status: TaskStatus.values.byName(json['status'] as String),
    dueDate: DateTime.parse(json['dueDate'] as String),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'priority': priority.name,
    'status': status.name,
    'dueDate': dueDate.toIso8601String(),
  };

  final String id;
  final String title;
  final String description;

  // Les enums permettent de comparer directement les valeurs dans l’interface.
  final Priority priority;
  final TaskStatus status;
  final DateTime dueDate;

  /// Crée une copie en remplaçant uniquement les champs fournis.
  Task copyWith({
    String? title,
    String? description,
    Priority? priority,
    TaskStatus? status,
    DateTime? dueDate,
  }) {
    return Task(
      // Une tâche conserve le même identifiant lors d’une modification.
      id: this.id,

      // Pour chaque champ, `??` conserve l’ancienne valeur si
      // aucune nouvelle valeur n’est fournie.
      title: title ?? this.title,
      description: description ?? this.description,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      dueDate: dueDate ?? this.dueDate,
    );
  }

  bool get isOverdue {
    final now = DateTime.now();

    // On compare à minuit pour qu’une échéance prévue aujourd’hui
    // reste valable toute la journée.
    final startOfToday = DateTime(now.year, now.month, now.day);

    // Seules les tâches encore ouvertes avec une échéance passée sont en retard.
    return status != TaskStatus.done &&
        dueDate.toLocal().isBefore(startOfToday);
  }
}
