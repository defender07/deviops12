import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/task_provider.dart';
import '../utils/app_constants.dart';
import '../widgets/task_form_dialog.dart';
import '../widgets/task_summary_card.dart';
import 'task_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({required this.isDarkMode, required this.onToggleTheme, super.key});

  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedPage = 0;

  Future<void> _addTask() async {
    final provider = context.read<TaskProvider>();
    await showDialog<void>(
      context: context,
      builder: (_) => TaskFormDialog(
        onSave: (title, description) => provider.addTask(title: title, description: description),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final desktop = constraints.maxWidth >= desktopBreakpoint;
        return Scaffold(
          appBar: AppBar(
            title: desktop ? const Text(appName) : const Text('Task Manager'),
            actions: [
              IconButton(
                tooltip: widget.isDarkMode ? 'Switch to light theme' : 'Switch to dark theme',
                onPressed: widget.onToggleTheme,
                icon: Icon(widget.isDarkMode ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
              ),
              const SizedBox(width: 4),
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: FilledButton.icon(
                  onPressed: _addTask,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add task'),
                ),
              ),
            ],
          ),
          body: SafeArea(
            top: false,
            child: Row(
              children: [
                if (desktop) _DesktopNavigation(selectedPage: _selectedPage, onSelect: _selectPage),
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: contentMaxWidth),
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(desktop ? 28 : 16, 20, desktop ? 28 : 16, 16),
                        child: _selectedPage == 0 ? const _OverviewPage() : const TaskScreen(),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: desktop
              ? null
              : NavigationBar(
                  selectedIndex: _selectedPage,
                  onDestinationSelected: _selectPage,
                  destinations: const [
                    NavigationDestination(icon: Icon(Icons.space_dashboard_outlined), selectedIcon: Icon(Icons.space_dashboard), label: 'Overview'),
                    NavigationDestination(icon: Icon(Icons.checklist_outlined), selectedIcon: Icon(Icons.checklist), label: 'Tasks'),
                  ],
                ),
        );
      },
    );
  }

  void _selectPage(int index) => setState(() => _selectedPage = index);
}

class _DesktopNavigation extends StatelessWidget {
  const _DesktopNavigation({required this.selectedPage, required this.onSelect});

  final int selectedPage;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return NavigationRail(
      minWidth: 88,
      selectedIndex: selectedPage,
      onDestinationSelected: onSelect,
      labelType: NavigationRailLabelType.all,
      destinations: const [
        NavigationRailDestination(icon: Icon(Icons.space_dashboard_outlined), selectedIcon: Icon(Icons.space_dashboard), label: Text('Overview')),
        NavigationRailDestination(icon: Icon(Icons.checklist_outlined), selectedIcon: Icon(Icons.checklist), label: Text('Tasks')),
      ],
    );
  }
}

class _OverviewPage extends StatelessWidget {
  const _OverviewPage();

  @override
  Widget build(BuildContext context) {
    return Consumer<TaskProvider>(
      builder: (context, provider, _) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth < 520 ? 2 : 4;
            final spacing = 12.0;
            final cardWidth = (constraints.maxWidth - spacing * (columns - 1)) / columns;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Overview', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text('A clear view of what needs your attention.', style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 18),
                Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: [
                    SizedBox(width: cardWidth, child: TaskSummaryCard(label: 'All tasks', value: '${provider.totalCount}', icon: Icons.checklist, accent: Theme.of(context).colorScheme.primary)),
                    SizedBox(width: cardWidth, child: TaskSummaryCard(label: 'Pending', value: '${provider.pendingCount}', icon: Icons.pending_actions, accent: const Color(0xFFC17A12))),
                    SizedBox(width: cardWidth, child: TaskSummaryCard(label: 'Completed', value: '${provider.completedCount}', icon: Icons.task_alt, accent: const Color(0xFF29845A))),
                    SizedBox(width: cardWidth, child: TaskSummaryCard(label: 'Completion', value: '${provider.totalCount == 0 ? 0 : (provider.completedCount * 100 / provider.totalCount).round()}%', icon: Icons.insights, accent: const Color(0xFF7653B5))),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(child: Text('Your tasks', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700))),
                    Text('${provider.pendingCount} pending', style: Theme.of(context).textTheme.labelLarge),
                  ],
                ),
                const SizedBox(height: 12),
                const Expanded(child: TaskScreen()),
              ],
            );
          },
        );
      },
    );
  }
}