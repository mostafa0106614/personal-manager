import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test1/data/task_data.dart';
import 'package:test1/theme/theme_extensions.dart';
import 'dart:async';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import 'package:test1/providers/task_provider.dart';
import 'package:test1/providers/auth_provider.dart';
import 'package:test1/core/utils/app_toast.dart';

class TaskEditorPage extends ConsumerStatefulWidget {
  final TaskData? task;

  const TaskEditorPage({super.key, this.task});

  @override
  ConsumerState<TaskEditorPage> createState() =>
      _TaskEditorPageState();
}

class _TaskEditorPageState extends ConsumerState<TaskEditorPage>
    with WidgetsBindingObserver {
  Timer? _debounceTimer;

  TaskData? _savedTask;

  bool _isSaving = false;
  bool _closing = false;
  bool _deleting = false;
  bool _allowPop = false;
  String? _saveError;
  Future<bool>? _saveFuture;
  int _revision = 0;
  int _savedRevision = 0;
  late final String _draftId;
  late final DateTime _createdAt;
  late final AuthNotifier _auth;
  late final int _generation;
  late String _lastTitle;
  late String _lastDescription;

  bool get _hasUnsavedChanges => _revision != _savedRevision;
  bool get _sessionIsCurrent =>
      !_auth.isLoggingOut && _auth.sessionGeneration == _generation;
  bool get _hasContent => _titleController.text.trim().isNotEmpty ||
      _descriptionController.text.trim().isNotEmpty;

  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;

  final UndoHistoryController _undoController =
  UndoHistoryController();

  late DateTime selectedDate;
  late Priority selectedPriority;
  late bool isCompleted;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _savedTask = widget.task;
    _draftId = widget.task?.id ?? const Uuid().v4();
    _createdAt = widget.task?.createdAt ?? DateTime.now().toUtc();
    _auth = ref.read(authProvider.notifier);
    _generation = _auth.sessionGeneration;

    _titleController = TextEditingController(
      text: widget.task?.title ?? '',
    );

    _descriptionController = TextEditingController(
      text: widget.task?.description ?? '',
    );

    selectedDate = widget.task?.date ?? DateTime.now();
    selectedPriority = widget.task?.priority ?? Priority.medium;
    isCompleted = widget.task?.isCompleted ?? false;

    _lastTitle = _titleController.text;
    _lastDescription = _descriptionController.text;
    _titleController.addListener(_onTextChanged);
    _descriptionController.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _debounceTimer?.cancel();
    _titleController.dispose();
    _descriptionController.dispose();
    _undoController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      if (!_deleting && !_closing && _hasUnsavedChanges) {
        unawaited(_flush().then<void>((_) {}));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _allowPop,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _closeEditor();
      },
      child: Scaffold(
        appBar: _buildAppBar(),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          _buildDateSelector(),
                          const Spacer(),
                          Flexible(
                            child: Text(
                              _saveError != null ? 'Not saved' :
                              _isSaving ? 'Saving…' :
                              _hasUnsavedChanges ? 'Editing…' :
                              _savedTask != null ? 'Saved locally' : '',
                              textAlign: TextAlign.end,
                              style: TextStyle(
                                fontSize: 11,
                                color: _saveError != null
                                    ? context.colors.error
                                    : context.colors.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (_saveError != null)
                        TextButton(
                          onPressed: _closing || _deleting ? null : () => _flush(),
                          child: const Text('Retry local save'),
                        ),
                      const SizedBox(height: 15),
                      Expanded(child: _buildDescriptionField()),
                    ],
                  ),
                ),
              ),
              _buildBottomToolbar(),
            ],
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      automaticallyImplyLeading: false,
      leading: IconButton(
        tooltip: 'Back',
        onPressed: _closing || _deleting ? null : _closeEditor,
        icon: const BackButtonIcon(),
      ),
      backgroundColor: context.colors.surface,
      foregroundColor: context.colors.onSurface,
      titleSpacing: 0,
      title: TextField(
        controller: _titleController,
        readOnly: _closing || _deleting,
        textCapitalization: TextCapitalization.sentences,
        style: const TextStyle(
          fontSize: 23,
          fontWeight: FontWeight.bold,
        ),
        decoration: const InputDecoration(
          hintText: 'Task title',
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          filled: false,
        ),
      ),
      actions: [
        _buildPrioritySelector(),
        const SizedBox(width: 12),
      ],
    );
  }

  Widget _buildDateSelector() {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: _closing || _deleting ? null : _selectDate,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: 10,
          horizontal: 5,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.calendar_month_outlined,
              size: 20,
              color: context.colors.primary,
            ),
            const SizedBox(width: 8),
            Text(
              selectedDate.toIso8601String().split('T').first,
              style: TextStyle(
                fontSize: 14,
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPrioritySelector() {
    return PopupMenuButton<Priority>(
      enabled: !_closing && !_deleting,
      initialValue: selectedPriority,
      onSelected: (priority) {
        setState(() {
          selectedPriority = priority;
        });

        _onTaskChanged();
      },
      itemBuilder: (context) {
        return Priority.values.map((priority) {
          return PopupMenuItem(
            value: priority,
            child: Row(
              children: [
                Icon(
                  Icons.flag_outlined,
                  color: _priorityColor(priority),
                ),
                const SizedBox(width: 10),
                Text(_priorityName(priority)),
              ],
            ),
          );
        }).toList();
      },
      child: Chip(
        avatar: Icon(
          Icons.flag_outlined,
          color: _priorityColor(selectedPriority),
          size: 18,
        ),
        label: Text(_priorityName(selectedPriority)),
      ),
    );
  }

  Widget _buildDescriptionField() {
    return TextField(
      controller: _descriptionController,
      readOnly: _closing || _deleting,
      undoController: _undoController,
      keyboardType: TextInputType.multiline,
      textCapitalization: TextCapitalization.sentences,
      maxLines: null,
      expands: true,
      textAlignVertical: TextAlignVertical.top,
      style: const TextStyle(
        fontSize: 17,
        height: 1.7,
      ),
      decoration: const InputDecoration(
        hintText: 'Write your task details here...',
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        filled: false,
      ),
    );
  }

  Widget _buildBottomToolbar() {
    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 15,
              vertical: 5,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                IconButton(
                  tooltip: 'Complete task',
                  onPressed: _closing || _deleting ? null : () {
                    setState(() {
                      isCompleted = !isCompleted;
                    });

                    _onTaskChanged();
                  },
                  icon: Icon(
                    isCompleted
                        ? Icons.check_circle
                        : Icons.check_circle_outline,
                    color: isCompleted
                        ? context.successColor
                        : context.colors.primary,
                  ),
                ),

                ValueListenableBuilder<UndoHistoryValue>(
                  valueListenable: _undoController,
                  builder: (context, value, child) {
                    return IconButton(
                      tooltip: 'Undo description',
                      onPressed: !_closing && !_deleting && value.canUndo
                          ? () => _undoController.undo()
                          : null,
                      icon: const Icon(Icons.undo_rounded),
                    );
                  },
                ),

                ValueListenableBuilder<UndoHistoryValue>(
                  valueListenable: _undoController,
                  builder: (context, value, child) {
                    return IconButton(
                      tooltip: 'Redo description',
                      onPressed: !_closing && !_deleting && value.canRedo
                          ? () => _undoController.redo()
                          : null,
                      icon: const Icon(Icons.redo_rounded),
                    );
                  },
                ),

                IconButton(
                  tooltip: 'Delete task',
                  onPressed: _closing || _deleting ? null : _deleteTask,
                  icon: Icon(
                    Icons.delete_outline,
                    color: context.colors.error,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (date == null || !mounted || _closing || _deleting) return;

    setState(() {
      selectedDate = date;
    });

    _onTaskChanged();
  }

  Color _priorityColor(Priority priority) {
    switch (priority) {
      case Priority.high:
        return context.colors.error;
      case Priority.medium:
        return context.warningColor;
      case Priority.low:
        return context.successColor;
    }
  }

  String _priorityName(Priority priority) {
    return priority.name[0].toUpperCase() +
        priority.name.substring(1);
  }

  void _onTextChanged() {
    final title = _titleController.text;
    final description = _descriptionController.text;
    // Selection and cursor changes also notify controllers; ignore them.
    if (title == _lastTitle && description == _lastDescription) return;
    _lastTitle = title;
    _lastDescription = description;
    _onTaskChanged();
  }

  void _onTaskChanged() {
    if (!mounted || _closing || _deleting) return;
    setState(() {
      _revision++;
      _saveError = null;
    });
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(seconds: 1), () {
      if (mounted) unawaited(_flush().then<void>((_) {}));
    });
  }

  Future<bool> _flush() async {
    _debounceTimer?.cancel();
    if (_saveFuture != null) return await _saveFuture!;

    final operation = _performSave();
    _saveFuture = operation;
    try {
      return await operation;
    } finally {
      _saveFuture = null;
    }
  }

  Future<bool> _performSave() async {
    // No empty tasks: existing saved content is retained until the user
    // enters new content or explicitly deletes the task.
    if (!_hasContent) return _savedTask == null || !_hasUnsavedChanges;
    if (!_hasUnsavedChanges || _deleting) return true;
    if (!_sessionIsCurrent) return false;

    setState(() {
      _isSaving = true;
      _saveError = null;
    });

    try {
      while (mounted && _hasUnsavedChanges && !_deleting) {
        if (!_sessionIsCurrent || !_hasContent) return false;
        final revision = _revision;
        final notifier = ref.read(tasksProvider.notifier);
        final title = _titleController.text.trim();
        final description = _descriptionController.text.trim();
        final task = TaskData(
          id: _draftId,
          userId: _savedTask?.userId ?? notifier.currentUserId,
          createdAt: _createdAt,
          title: title.isEmpty ? 'Untitled task' : title,
          description: description.isEmpty ? null : description,
          date: selectedDate,
          priority: selectedPriority,
          isCompleted: isCompleted,
        );

        // Only the local durable write is awaited here. The notifier syncs
        // to Supabase separately so poor internet never freezes the editor.
        await notifier.saveTask(task);
        if (!mounted || !_sessionIsCurrent) return false;

        _savedTask = task;
        _savedRevision = revision;
      }
      return true;
    } catch (_) {
      if (mounted) {
        setState(() => _saveError = 'Unable to save task locally');
        AppToast.showError(context: context, message: _saveError!);
      }
      return false;
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _closeEditor() async {
    if (_closing || _deleting || _allowPop) return;
    setState(() => _closing = true);
    FocusManager.instance.primaryFocus?.unfocus();

    final saved = await _flush();
    if (!mounted) return;
    if (!saved && _hasUnsavedChanges) {
      final discard = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Unsaved changes'),
          content: const Text(
            'The latest changes were not saved. Keep editing or discard them?',
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false),
              child: const Text('Keep editing')),
            TextButton(onPressed: () => Navigator.pop(context, true),
              child: const Text('Discard')),
          ],
        ),
      );
      if (!mounted) return;
      if (discard != true) {
        setState(() => _closing = false);
        return;
      }
    }
    _popEditor();
  }

  void _popEditor() {
    if (!mounted) return;
    setState(() => _allowPop = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/tasks');
      }
    });
  }

  Future<void> _deleteTask() async {
    if (_closing || _deleting) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete task?'),
        content: const Text('This will remove the task.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete')),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    setState(() => _deleting = true);
    _debounceTimer?.cancel();
    try {
      // Wait for an in-flight save so deletion cannot overtake creation.
      if (_saveFuture != null) await _saveFuture!;
      if (!mounted || !_sessionIsCurrent) return;
      if (_savedTask != null) {
        await ref.read(tasksProvider.notifier).deleteTask(_draftId);
      }
      if (mounted) _popEditor();
    } catch (_) {
      if (mounted) {
        setState(() => _deleting = false);
        AppToast.showError(context: context, message: 'Unable to delete task');
      }
    }
  }
}
