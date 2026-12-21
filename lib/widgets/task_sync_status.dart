import 'package:flutter/material.dart';
import 'package:test1/data/task_snapshot.dart';

class TaskSyncStatus extends StatelessWidget {
  final TaskSnapshot snapshot;
  final VoidCallback onSync;

  const TaskSyncStatus({
    super.key, required this.snapshot, required this.onSync,
  });

  @override
  Widget build(BuildContext context) {
    final pending = snapshot.pending.length;
    final colors = Theme.of(context).colorScheme;
    final label = snapshot.syncError != null
        ? '${snapshot.syncError}${pending > 0 ? ' · $pending pending' : ''}'
        : snapshot.syncing
            ? 'Syncing tasks…'
            : pending > 0
                ? '$pending pending · saved locally'
                : snapshot.hasSynced
                    ? 'Tasks synced'
                    : 'Local tasks · sync to load server data';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: [
          Icon(
            snapshot.syncError != null
                ? Icons.cloud_off_outlined
                : pending > 0
                    ? Icons.cloud_upload_outlined
                    : Icons.cloud_done_outlined,
            color: colors.onSurfaceVariant, size: 19,
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(label, style: TextStyle(
            color: colors.onSurfaceVariant, fontSize: 12,
          ))),
          if (snapshot.syncing)
            const Padding(
              padding: EdgeInsets.all(10),
              child: SizedBox(width: 18, height: 18,
                child: CircularProgressIndicator(strokeWidth: 2)),
            )
          else
            TextButton.icon(
              onPressed: onSync,
              icon: const Icon(Icons.sync, size: 18),
              label: const Text('Sync'),
            ),
        ],
      ),
    );
  }
}
