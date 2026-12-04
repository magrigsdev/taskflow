import 'package:flutter/foundation.dart';

import '../models/task.dart';
import '../services/storage_service.dart';

class TaskProvider extends ChangeNotifier {
  final StorageService _storage = StorageService();
  final List<Task> _tasks = [];
  TaskStatus? _filter;
  bool _isLoading = true;
  bool _disposed = false;
  Future<void> _pendingSave = Future<void>.value();

  bool get isLoading => _isLoading;
  TaskStatus? get filter => _filter;
  List<Task> get allTasks => List.unmodifiable(_tasks);

  List<Task> get tasks {
    final filter = _filter;
    if (filter == null) return allTasks;
    return List.unmodifiable(_tasks.where((task) => task.status == filter));
  }

  Task? findById(String id) {
    final index = _tasks.indexWhere((task) => task.id == id);
    return index == -1 ? null : _tasks[index];
  }

  int get doneCount =>
      _tasks.where((task) => task.status == TaskStatus.done).length;

  double get progress => _tasks.isEmpty ? 0.0 : doneCount / _tasks.length;

  Future<void> init() async {
    try {
      final storedTasks = await _storage.load();
      if (_disposed) return;
      _tasks
        ..clear()
        ..addAll(storedTasks);
    } catch (error, stackTrace) {
      _reportStorageError(error, stackTrace, 'chargement');
    } finally {
      _isLoading = false;
      if (!_disposed) notifyListeners();
    }
  }

  void add(Task task) {
    _tasks.add(task);
    _save();
    notifyListeners();
  }

  void update(Task task) {
    final index = _tasks.indexWhere((item) => item.id == task.id);
    if (index == -1) return;
    _tasks[index] = task;
    _save();
    notifyListeners();
  }

  void remove(String id) {
    _tasks.removeWhere((task) => task.id == id);
    _save();
    notifyListeners();
  }

  void changeStatus(Task task) {
    update(task.copyWith(status: task.status.next));
  }

  void setFilter(TaskStatus? status) {
    _filter = status;
    notifyListeners();
  }

  void _save() {
    final snapshot = allTasks;
    // Termine chaque écriture avant de commencer la suivante.
    _pendingSave = _pendingSave.then((_) async {
      try {
        await _storage.save(snapshot);
      } catch (error, stackTrace) {
        _reportStorageError(error, stackTrace, 'sauvegarde');
      }
    });
  }

  void _reportStorageError(Object error, StackTrace stackTrace, String action) {
    debugPrint('Taskflow ($action) : $error\n$stackTrace');
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
