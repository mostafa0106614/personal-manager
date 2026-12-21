import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:test1/data/task_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test1/providers/task_provider.dart';
import 'package:test1/theme/theme_extensions.dart';
import 'package:test1/providers/profile_provider.dart';
import 'package:test1/data/profile_model.dart';
import 'package:test1/providers/avatar_provider.dart';
import 'package:test1/widgets/task_card.dart';
import 'package:test1/widgets/profile_load_status.dart';
import 'package:test1/widgets/task_sync_status.dart';
import 'package:test1/core/utils/app_toast.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() {
    return _HomePageState();
  }
}

class _HomePageState extends ConsumerState<HomePage> {
  final Widget emptySpace = const SizedBox(height: 10);
  ProfileModel? get profile => ref.read(profileProvider).asData?.value;

  String get name {
    final fullName = profile?.name.trim() ?? '';
    if (fullName.isEmpty) return 'User';
    final firstName = fullName.split(' ').first;
    return firstName[0].toUpperCase() + firstName.substring(1);
  }

  int totalTasks(List<TaskData> tasks) => tasks.length;

  int completedTasks(List<TaskData> tasks) =>
      tasks.where((task) => task.isCompleted).length;

  int remainingTasks(List<TaskData> tasks) =>
      tasks.where((task) => !task.isCompleted).length;

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(profileProvider);
    final tasksAsync = ref.watch(tasksProvider);
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(13.0),
        child: Column(
          children: [
            _buildWelcomeSection(),
            profileAsync.when(
              skipLoadingOnReload: false,
              skipLoadingOnRefresh: false,
              data: (_) => const SizedBox.shrink(),
              loading: () => const ProfileLoadStatus(),
              error: (error, _) => ProfileLoadStatus(
                error: error,
                onRetry: () => ref.invalidate(profileProvider),
              ),
            ),
            emptySpace,
            tasksAsync.when(
              skipLoadingOnReload: false,
              skipLoadingOnRefresh: false,
              data: (snapshot) => Column(
                children: [
                  _buildTaskStatistics(snapshot.tasks),
                  TaskSyncStatus(
                    snapshot: snapshot,
                    onSync: () => ref.read(tasksProvider.notifier).syncTasks(),
                  ),
                  _buildRecentTasks(snapshot.tasks),
                ],
              ),
              loading: () => const Padding(
                padding: EdgeInsets.all(24),
                child: CircularProgressIndicator(),
              ),
              error: (_, _) => TextButton(
                onPressed: () => ref.invalidate(tasksProvider),
                child: const Text('Unable to load local tasks. Try again'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeSection() {
    final avatarAsync = ref.watch(avatarProvider);
    return Container(
      clipBehavior: Clip.antiAlias,
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 120),
      decoration: BoxDecoration(
        color: context.colors.secondaryContainer,
        borderRadius: BorderRadius.circular(20),
        image: context.colors.brightness == Brightness.dark
            ? null
            : const DecorationImage(
                image: AssetImage('assets/image/welcome_section3.jpeg'),
                fit: BoxFit.fill,
              ),
      ),
      padding: const EdgeInsets.all(10),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final avatarSize = constraints.maxWidth < 300 ? 60.0 : 88.0;
          return Row(
            children: [
              Container(
                width: avatarSize,
                height: avatarSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: context.colors.primary.withValues(alpha: 0.5),
                    width: 5,
                  ),
                ),
                child: ClipOval(
                  child: avatarAsync.when(
                    data: (file) => file != null
                        ? Image.file(file, fit: BoxFit.cover)
                        : _defaultAvatar(),
                    loading: _defaultAvatar,
                    error: (_, _) => _defaultAvatar(),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Welcome back,', style: context.textStyles.titleMedium),
                    Text(
                      '$name!',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.textStyles.headlineMedium?.copyWith(
                        color: context.colors.primary,
                      ),
                    ),
                    const Text("Let's get things done today"),
                  ],
                ),
              ),
              if (constraints.maxWidth >= 340)
                Transform.rotate(
                  angle: 0.2,
                  child: Icon(
                    Icons.assignment_turned_in_outlined,
                    size: 80,
                    color: context.colors.primary,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _defaultAvatar() => Image.asset(
    'assets/image/default_avatar.png',
    fit: BoxFit.cover,
  );

  Widget _buildTaskStatistics(List<TaskData> tasks) {
    return LayoutBuilder(
      builder: (context, constraints) => GridView(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: constraints.maxWidth < 320 ? 2 : 3,
          mainAxisExtent: 120,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
        ),
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          _buildStatisticCard(Icons.assignment_rounded, context.colors.primary,
              totalTasks(tasks), 'Total Tasks'),
          _buildStatisticCard(Icons.check_circle, context.successColor,
              completedTasks(tasks), 'Completed'),
          _buildStatisticCard(Icons.access_time_filled_rounded, context.colors.error,
              remainingTasks(tasks), 'Remaining'),
        ],
      ),
    );
  }

  _buildStatisticCard(
    IconData icon,
    Color iconColor,
    int taskStatus,
    String taskType,
  ) {
    return Container(
      height: 120,
      decoration: BoxDecoration(
        color: context.colors.secondaryContainer,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: iconColor, size: 45),
          Text('$taskStatus', style: context.textStyles.titleLarge),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: FittedBox(fit: BoxFit.scaleDown, child: Text(taskType)),
          ),
        ],
      ),
    );
  }

  _buildRecentTasks(List<TaskData> tasks) {
    final recentTasks = tasks.take(3).toList();
    return Container(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(child: Text(
                "Recent Tasks",
                style: context.textStyles.titleLarge,
              )),
              MaterialButton(
                onPressed: () {
                  context.go('/tasks');
                },
                child: Row(
                  children: [
                    Text(
                      "View All",
                      style: TextStyle(color: context.colors.primary),
                    ),
                    SizedBox(width: 5),
                    Icon(Icons.arrow_forward_ios_outlined, size: 15),
                  ],
                ),
              ),
            ],
          ),

          recentTasks.isEmpty
              ? ListView(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  children: [_buildEmptyTasks()],
                )
              : ListView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: recentTasks.length,
                  itemBuilder: (context, index) => _buildRecentTaskCard(
                    recentTasks[index],
                  ),
                ),
        ],
      ),
    );
  }

  Widget _buildRecentTaskCard(TaskData task) {
    return TaskCard(
      key: ValueKey(task.id),
      task: task,
      onOpen: () => context.push('/task-editor', extra: task),
      onToggle: () async {
        try {
          await ref.read(tasksProvider.notifier).toggleTaskCompletion(task.id);
        } catch (_) {
          if (mounted) AppToast.showError(context: context, message: 'Unable to save task');
        }
      },
    );
  }

  _buildEmptyTasks() {
    return Container(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Center(
            child: Icon(
              Icons.assignment_outlined,
              color: context.colors.primary,
              size: 120,
            ),
          ),
          SizedBox(height: 10),
          Center(
            child: Text(
              "No tasks yet!",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),

          Container(
            child: Center(
              child: Column(
                children: [
                  Text(
                    "Start by creating your first task",
                    style: TextStyle(fontSize: 14, color: context.colors.onSurfaceVariant),
                  ),
                  Center(child: _buildCreateTaskButton()),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCreateTaskButton() {
    return Padding(
      padding: const EdgeInsets.all(10),
      child: FilledButton.icon(
        onPressed: _addTask,
        icon: const Icon(Icons.add),
        label: const Text('Create Task'),
      ),
    );
  }

  Future<void> _addTask() async {
    await context.push('/task-editor');
  }
}
