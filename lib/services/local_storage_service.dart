import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/task_model.dart';
import '../utils/app_constants.dart';

class LocalStorageService {
  Future<List<TaskModel>> loadTasks() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final encodedTasks = preferences.getString(taskStorageKey);
      if (encodedTasks == null || encodedTasks.isEmpty) return [];

      final decoded = jsonDecode(encodedTasks);
      if (decoded is! List) {
        throw const FormatException('Stored task data is not a list.');
      }

      return decoded
          .map((item) => TaskModel.fromJson(Map<String, dynamic>.from(item as Map)))
          .toList();
    } catch (error) {
      throw StorageException('Could not restore saved tasks.', error);
    }
  }

  Future<void> saveTasks(List<TaskModel> tasks) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final encodedTasks = jsonEncode(tasks.map((task) => task.toJson()).toList());
      final saved = await preferences.setString(taskStorageKey, encodedTasks);
      if (!saved) throw StateError('The local storage write was rejected.');
    } catch (error) {
      throw StorageException('Could not save tasks locally.', error);
    }
  }
}

class StorageException implements Exception {
  const StorageException(this.message, this.cause);

  final String message;
  final Object cause;

  @override
  String toString() => '$message $cause';
}