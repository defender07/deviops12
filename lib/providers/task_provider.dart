import 'package:flutter/foundation.dart';

import '../models/task_model.dart';
import '../services/local_storage_service.dart';

enum TaskFilter { all, pending, completed }

class TaskProvider extends ChangeNotifier {
  TaskProvider(this._storage);

  final LocalStorageService _storage;
  final List<TaskModel> _tasks = [];
  Future<void> _writeQueue = Future<void>.value();
  String _searchQuery = '';
  TaskFilter _filter = TaskFilter.all;
  String? _errorMessage;
  bool _isLoading = true;

  List<TaskModel> get tasks => List.unmodifiable(_tasks);
  String get searchQuery => _searchQuery;
  TaskFilter get filter => _filter;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _isLoading;
  int get totalCount => _tasks.length;
  int get completedCount => _tasks.where((task) => task.isCompleted).length;
  int get pendingCount => totalCount - completedCount;

  List<TaskModel> get visibleTasks {
    final query = _searchQuery.trim().toLowerCase();
    final matching = _tasks.where((task) {
      final matchesFilter = switch (_filter) {
        TaskFilter.all => true,
        TaskFilter.pending => !task.isCompleted,
        TaskFilter.completed => task.isCompleted,
      };
      final matchesSearch = query.isEmpty ||
          task.title.toLowerCase().contains(query) ||
          (task.description?.toLowerCase().contains(query) ?? false);
      return matchesFilter && matchesSearch;
    }).toList();
    matching.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return matching;
  }

  Future<void> initialize() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _tasks
        ..clear()
        ..addAll(await _storage.loadTasks());
    } catch (error) {
      _errorMessage = 'Saved tasks could not be loaded. $error';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setSearchQuery(String value) {
    if (_searchQuery == value) return;
    _searchQuery = value;
    notifyListeners();
  }

  void setFilter(TaskFilter value) {
    if (_filter == value) return;
    _filter = value;
    notifyListeners();
  }

  Future<void> addTask({required String title, required String description}) async {
    final cleanTitle = title.trim();
    if (cleanTitle.isEmpty) return;
    final now = DateTime.now();
    _tasks.add(
      TaskModel(
        id: now.microsecondsSinceEpoch.toString(),
        title: cleanTitle,
        description: description.trim().isEmpty ? null : description.trim(),
        isCompleted: false,
        createdAt: now,
        updatedAt: now,
      ),
    );
    notifyListeners();
    await _persist();
  }

  Future<void> editTask(
    TaskModel task, {
    required String title,
    required String description,
  }) async {
    final index = _tasks.indexWhere((item) => item.id == task.id);
    final cleanTitle = title.trim();
    if (index == -1 || cleanTitle.isEmpty) return;
    _tasks[index] = task.copyWith(
      title: cleanTitle,
      description: description.trim().isEmpty ? null : description.trim(),
      clearDescription: description.trim().isEmpty,
      updatedAt: DateTime.now(),
    );
    notifyListeners();
    await _persist();
  }

  Future<void> toggleTask(String id) async {
    final index = _tasks.indexWhere((task) => task.id == id);
    if (index == -1) return;
    _tasks[index] = _tasks[index].copyWith(
      isCompleted: !_tasks[index].isCompleted,
      updatedAt: DateTime.now(),
    );
    notifyListeners();
    await _persist();
  }

  Future<void> deleteTask(String id) async {
    final initialLength = _tasks.length;
    _tasks.removeWhere((task) => task.id == id);
    if (_tasks.length == initialLength) return;
    notifyListeners();
    await _persist();
  }

  Future<void> _persist() {
    final snapshot = List<TaskModel>.unmodifiable(_tasks);
    _writeQueue = _writeQueue.then((_) async {
      try {
        await _storage.saveTasks(snapshot);
        _errorMessage = null;
      } catch (error) {
        _errorMessage = 'Changes could not be saved locally. $error';
      }
      notifyListeners();
    });
    return _writeQueue;
  }
}