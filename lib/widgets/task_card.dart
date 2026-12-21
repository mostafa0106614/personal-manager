import 'package:flutter/material.dart';
import 'package:test1/theme/theme_extensions.dart';
import 'package:test1/data/task_data.dart';

class TaskCard extends StatelessWidget {
  final TaskData task;
  final VoidCallback onOpen;
  final VoidCallback onToggle;
  final VoidCallback? onDelete;

  const TaskCard({
    super.key,
    required this.task,
    required this.onOpen,
    required this.onToggle,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final priorityColor = switch (task.priority) {
      Priority.high => colors.error,
      Priority.medium => context.warningColor,
      Priority.low => context.successColor,
    };
    return Card(
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(
            children: [
              Checkbox(
                value: task.isCompleted,
                onChanged: (_) => onToggle(),
                shape: const CircleBorder(),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(task.title,
                      maxLines: 2, overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        decoration: task.isCompleted
                            ? TextDecoration.lineThrough : null,
                        color: task.isCompleted
                            ? colors.onSurfaceVariant : colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(task.date.toIso8601String().split('T').first,
                      style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant)),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Icon(Icons.flag_outlined, size: 18, color: priorityColor),
              const SizedBox(width: 4),
              Text(task.priority.name, style: TextStyle(
                color: priorityColor, fontSize: 12,
              )),
              if (onDelete != null)
                IconButton(
                  tooltip: 'Delete task',
                  onPressed: onDelete,
                  icon: Icon(Icons.delete_outline, color: colors.error),
                )
              else
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Icon(Icons.chevron_right, size: 20),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
