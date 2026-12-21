import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:test1/core/utils/app_toast.dart';
import 'package:test1/data/task_data.dart';
import 'package:test1/providers/auth_provider.dart';
import 'package:test1/providers/task_provider.dart';
import 'package:test1/widgets/task_card.dart';
import 'package:test1/widgets/task_sync_status.dart';

enum TaskFilter { all, active, completed }

class TasksPage extends ConsumerStatefulWidget {
  const TasksPage({super.key});
  @override
  ConsumerState<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends ConsumerState<TasksPage> {
  TaskFilter selectedFilter = TaskFilter.all;

  @override
  Widget build(BuildContext context) {
    final tasksAsync = ref.watch(tasksProvider);
    return tasksAsync.when(
      skipLoadingOnReload: false,
      skipLoadingOnRefresh: false,
      data: (snapshot) {
        final tasks = snapshot.tasks.where((task) => switch (selectedFilter) {
          TaskFilter.all => true,
          TaskFilter.active => !task.isCompleted,
          TaskFilter.completed => task.isCompleted,
        }).toList();

        return Column(
          children: [
            TaskSyncStatus(
              snapshot: snapshot,
              onSync: () => ref.read(tasksProvider.notifier).syncTasks(),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Wrap(
                children: [
                  for (final filter in TaskFilter.values)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(filter.name[0].toUpperCase() + filter.name.substring(1)),
                        selected: selectedFilter == filter,
                        onSelected: (_) => setState(() => selectedFilter = filter),
                        showCheckmark: false,
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: tasks.isEmpty
                  ? Center(
                      child: SingleChildScrollView(child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.assignment_outlined, size: 100,
                            color: Theme.of(context).colorScheme.primary),
                          const SizedBox(height: 12),
                          Text(snapshot.tasks.isEmpty
                              ? 'No local tasks yet!'
                              : 'No ${selectedFilter.name} tasks'),
                          const SizedBox(height: 12),
                          FilledButton.icon(
                            onPressed: () => context.push('/task-editor'),
                            icon: const Icon(Icons.add),
                            label: const Text('Create task'),
                          ),
                        ],
                      )),
                    )
                  : Stack(
                      children: [
                        RefreshIndicator(
                          onRefresh: () => ref.read(tasksProvider.notifier).refreshTasks(),
                          child: ListView.builder(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.fromLTRB(12, 12, 12, 90),
                            itemCount: tasks.length,
                            itemBuilder: (context, index) {
                              final task = tasks[index];
                              return TaskCard(
                                key: ValueKey(task.id),
                                task: task,
                                onOpen: () => context.push('/task-editor', extra: task),
                                onToggle: () => _toggle(task.id),
                                onDelete: () => _delete(task),
                              );
                            },
                          ),
                        ),
                        Positioned(
                          right: 20, bottom: 20,
                          child: FloatingActionButton(
                            heroTag: 'add_task',
                            onPressed: () => context.push('/task-editor'),
                            child: const Icon(Icons.add),
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => Center(
        child: TextButton(
          onPressed: () => ref.invalidate(tasksProvider),
          child: const Text('Unable to load local tasks. Try again'),
        ),
      ),
    );
  }

  Future<void> _toggle(String id) async {
    try {
      await ref.read(tasksProvider.notifier).toggleTaskCompletion(id);
    } catch (_) {
      if (mounted) AppToast.showError(context: context, message: 'Unable to save task');
    }
  }

  Future<void> _delete(TaskData task) async {
    final auth = ref.read(authProvider.notifier);
    final generation = auth.sessionGeneration;
    try {
      await ref.read(tasksProvider.notifier).deleteTask(task.id);
      if (!mounted || auth.isLoggingOut || generation != auth.sessionGeneration) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: const Text('Task deleted'),
          persist: false,
          duration: const Duration(seconds: 4),
          action: SnackBarAction(label: 'Undo', onPressed: () async {
            if (!mounted || auth.isLoggingOut || generation != auth.sessionGeneration) return;
            try {
              await ref.read(tasksProvider.notifier).restoreTask(task);
            } catch (_) {
              if (mounted) AppToast.showError(context: context, message: 'Unable to restore task');
            }
          }),
        ));
    } catch (_) {
      if (mounted) AppToast.showError(context: context, message: 'Unable to delete task');
    }
  }
}
