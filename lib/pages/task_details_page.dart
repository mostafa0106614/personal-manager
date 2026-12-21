import 'package:test1/data/task_data.dart';
import 'package:test1/pages/task_editor_page.dart';

// Compatibility entry point. New navigation uses /task-editor.
class TaskDetailsPage extends TaskEditorPage {
  const TaskDetailsPage({super.key, required TaskData task}) : super(task: task);
}
