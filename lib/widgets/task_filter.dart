import 'package:flutter/material.dart';

import '../providers/task_provider.dart';

class TaskFilterControl extends StatelessWidget {
  const TaskFilterControl({
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final TaskFilter selected;
  final ValueChanged<TaskFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<TaskFilter>(
      showSelectedIcon: false,
      segments: const [
        ButtonSegment(value: TaskFilter.all, label: Text('All')),
        ButtonSegment(value: TaskFilter.pending, label: Text('Pending')),
        ButtonSegment(value: TaskFilter.completed, label: Text('Completed')),
      ],
      selected: {selected},
      onSelectionChanged: (selection) => onSelected(selection.first),
    );
  }
}