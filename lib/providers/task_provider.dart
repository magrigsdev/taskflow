import 'package:flutter/foundation.dart';

import '../models/task.dart';

class TaskProvider extends ChangeNotifier {
  final List<Task> _tasks = [];
  TaskStatus? _filter;

  TaskStatus? get filter => _filter;
  List<Task> get allTasks => List.unmodifiable(_tasks);

  List<Task> get tasks {
    final filter = _filter;
    if (filter == null) return allTasks;
    return List.unmodifiable(_tasks.where((task) => task.status == filter));
  }

  int get doneCount =>
      _tasks.where((task) => task.status == TaskStatus.done).length;

  double get progress => _tasks.isEmpty ? 0.0 : doneCount / _tasks.length;

  void add(Task task) {
    _tasks.add(task);
    notifyListeners();
  }

  void update(Task task) {
    final index = _tasks.indexWhere((item) => item.id == task.id);
    if (index == -1) return;
    _tasks[index] = task;
    notifyListeners();
  }

  void remove(String id) {
    _tasks.removeWhere((task) => task.id == id);
    notifyListeners();
  }

  void changeStatus(Task task) {
    update(task.copyWith(status: task.status.next));
  }

  void setFilter(TaskStatus? status) {
    _filter = status;
    notifyListeners();
  }
}
