import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/task_model.dart';
import '../providers/task_provider.dart';
import '../widgets/task_card.dart';
import '../widgets/task_filter.dart';
import '../widgets/task_form_dialog.dart';

class TaskScreen extends StatelessWidget {
  const TaskScreen({super.key});

  Future<void> _openForm(BuildContext context, {TaskModel? task}) async {
    final provider = context.read<TaskProvider>();
    await showDialog<void>(
      context: context,
      builder: (_) => TaskFormDialog(
        task: task,
        onSave: (title, description) => task == null
            ? provider.addTask(title: title, description: description)
            : provider.editTask(task, title: title, description: description),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, TaskModel task) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete task?'),
        content: Text('“${task.title}” will be removed from this device.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
          FilledButton.tonal(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Delete')),
        ],
      ),
    );
    if (shouldDelete == true && context.mounted) {
      await context.read<TaskProvider>().deleteTask(task.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TaskProvider>(
      builder: (context, provider, _) {
        final tasks = provider.visibleTasks;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              key: const Key('task-search'),
              onChanged: provider.setSearchQuery,
              decoration: InputDecoration(
                hintText: 'Search tasks',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: provider.searchQuery.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        onPressed: () => provider.setSearchQuery(''),
                        icon: const Icon(Icons.close),
                      ),
              ),
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: TaskFilterControl(selected: provider.filter, onSelected: provider.setFilter),
            ),
            if (provider.errorMessage != null) ...[
              const SizedBox(height: 12),
              MaterialBanner(
                content: Text(provider.errorMessage!),
                leading: const Icon(Icons.info_outline),
                actions: [TextButton(onPressed: provider.initialize, child: const Text('Retry'))],
              ),
            ],
            const SizedBox(height: 12),
            Expanded(
              child: provider.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : tasks.isEmpty
                      ? _EmptyTasks(
                          hasTasks: provider.totalCount > 0,
                          onAdd: () => _openForm(context),
                        )
                      : ListView.separated(
                          key: const Key('task-list'),
                          padding: const EdgeInsets.only(bottom: 12),
                          itemCount: tasks.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 8),
                          itemBuilder: (context, index) {
                            final task = tasks[index];
                            return TaskCard(
                              task: task,
                              onToggle: () => provider.toggleTask(task.id),
                              onEdit: () => _openForm(context, task: task),
                              onDelete: () => _confirmDelete(context, task),
                            );
                          },
                        ),
            ),
          ],
        );
      },
    );
  }
}

class _EmptyTasks extends StatelessWidget {
  const _EmptyTasks({required this.hasTasks, required this.onAdd});

  final bool hasTasks;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(hasTasks ? Icons.search_off : Icons.task_alt, size: 40, color: theme.colorScheme.primary),
          const SizedBox(height: 12),
          Text(hasTasks ? 'No matching tasks' : 'Nothing on your list yet', style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(hasTasks ? 'Try another search or filter.' : 'Add a task to get started.', style: theme.textTheme.bodyMedium),
          if (!hasTasks) ...[
            const SizedBox(height: 16),
            FilledButton.icon(onPressed: onAdd, icon: const Icon(Icons.add), label: const Text('Add task')),
          ],
        ],
      ),
    );
  }
}