import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_devops_task_manager/app.dart';
import 'package:flutter_devops_task_manager/models/task_model.dart';
import 'package:flutter_devops_task_manager/providers/task_provider.dart';
import 'package:flutter_devops_task_manager/services/local_storage_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('task model round-trips through JSON', () {
    final task = TaskModel(
      id: 'task-1',
      title: 'Review deployment plan',
      description: 'Check the release checklist',
      isCompleted: true,
      createdAt: DateTime.utc(2026, 12, 29),
      updatedAt: DateTime.utc(2026, 12, 30),
    );

    final restored = TaskModel.fromJson(task.toJson());

    expect(restored.id, task.id);
    expect(restored.title, task.title);
    expect(restored.description, task.description);
    expect(restored.isCompleted, isTrue);
    expect(restored.createdAt, task.createdAt);
  });

  test('provider adds, filters, completes, deletes, and restores tasks', () async {
    final provider = TaskProvider(LocalStorageService());
    await provider.initialize();
    await provider.addTask(title: 'Ship web build', description: 'Release checklist');
    await provider.addTask(title: 'Review Android build', description: 'Check APK');

    expect(provider.totalCount, 2);
    provider.setSearchQuery('web');
    expect(provider.visibleTasks, hasLength(1));
    provider.setSearchQuery('');
    await provider.toggleTask(provider.tasks.first.id);
    provider.setFilter(TaskFilter.completed);
    expect(provider.visibleTasks, hasLength(1));
    await provider.deleteTask(provider.visibleTasks.single.id);

    final restored = TaskProvider(LocalStorageService());
    await restored.initialize();
    expect(restored.totalCount, 1);
    expect(restored.completedCount, 0);
  });

  testWidgets('dashboard creates a task and switches theme', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1100, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => TaskProvider(LocalStorageService())..initialize(),
        child: const TaskManagerApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add task').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Prepare release notes');
    await tester.tap(find.text('Add task').last);
    await tester.pumpAndSettle();

    expect(find.text('Prepare release notes'), findsOneWidget);
    await tester.tap(find.byTooltip('Switch to dark theme'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Switch to light theme'), findsOneWidget);
  });
}