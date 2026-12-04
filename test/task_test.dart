import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/models/task.dart';

void main() {
  test('aller-retour JSON conserve tous les champs', () {
    final task = Task(
      id: '1',
      title: 'Rédiger les tests',
      description: 'Vérifier la sauvegarde',
      priority: Priority.high,
      status: TaskStatus.inProgress,
      dueDate: DateTime.utc(2026, 12, 12, 10),
    );

    final json = jsonDecode(jsonEncode(task.toJson())) as Map<String, dynamic>;
    expect(json, {
      'id': '1',
      'title': 'Rédiger les tests',
      'description': 'Vérifier la sauvegarde',
      'priority': 'high',
      'status': 'inProgress',
      'dueDate': '2026-12-12T10:00:00.000Z',
    });
    expect(Task.fromJson(json).toJson(), task.toJson());
  });

  test('seule une tâche ouverte et échue est en retard', () {
    final now = DateTime.now();
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    final today = DateTime(now.year, now.month, now.day);
    final task = Task(id: '1', title: 'Échéance', dueDate: yesterday);

    expect(task.isOverdue, isTrue);
    expect(task.copyWith(status: TaskStatus.done).isOverdue, isFalse);
    expect(task.copyWith(dueDate: today).isOverdue, isFalse);
  });

  test('next parcourt les statuts puis revient à À faire', () {
    expect(TaskStatus.todo.next, TaskStatus.inProgress);
    expect(TaskStatus.inProgress.next, TaskStatus.done);
    expect(TaskStatus.done.next, TaskStatus.todo);
  });
}
