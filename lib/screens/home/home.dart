import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:focus_pilot/controllers/task_controller.dart';
import 'package:focus_pilot/models/task.dart';
import 'package:focus_pilot/screens/home/widgets/add_task.dart';
import 'package:focus_pilot/screens/home/widgets/task_detail.dart';
import 'package:focus_pilot/utlis/app_dimensions.dart';
import 'package:focus_pilot/utlis/responsive.dart';
import 'package:focus_pilot/utlis/typography.dart';

class HomeScreen extends StatefulWidget {
  final TaskController taskController;

  const HomeScreen({
    super.key,
    required this.taskController,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  String _userName = '';

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _animationController.forward();

    widget.taskController.addListener(_onTasksChanged);
    _loadUserName();
  }

  void _loadUserName() {
    final user = FirebaseAuth.instance.currentUser;
    setState(() {
      _userName = user?.displayName ?? user?.email?.split('@')[0] ?? 'User';
    });
  }

  void _onTasksChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    widget.taskController.removeListener(_onTasksChanged);
    _animationController.dispose();
    super.dispose();
  }

  void _toggleTaskCompletion(Task task) {
    HapticFeedback.lightImpact();
    widget.taskController.toggleTaskCompletion(task.id);
  }

  // Enhanced logout function with navigation
  Future<void> _logout() async {
    // Show confirmation dialog
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              'Cancel',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (shouldLogout == true) {
      try {
        await FirebaseAuth.instance.signOut();
        print('✅ User logged out successfully');

        if (mounted) {
          // Navigate to welcome page and remove all previous routes
          Navigator.of(context).pushNamedAndRemoveUntil(
            '/welcome', // This will take user back to WelcomeScreen
            (route) => false,
          );
        }
      } catch (e) {
        print('❌ Error logging out: $e');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.error_outline, color: Colors.white),
                  const SizedBox(width: 12),
                  Expanded(child: Text('Error logging out: $e')),
                ],
              ),
              backgroundColor: AppColors.error,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );
        }
      }
    }
  }

  Color _getPriorityColor(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.high:
        return AppColors.priorityHigh;
      case TaskPriority.medium:
        return AppColors.priorityMedium;
      case TaskPriority.low:
        return AppColors.priorityLow;
    }
  }

  Color _getCategoryColor(TaskCategory category) {
    switch (category) {
      case TaskCategory.work:
        return AppColors.categoryWork;
      case TaskCategory.personal:
        return AppColors.categoryPersonal;
      case TaskCategory.health:
        return AppColors.categoryHealth;
      case TaskCategory.other:
        return AppColors.categoryOther;
    }
  }

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final tasks = widget.taskController.tasks;
    final tasksCompletedToday = widget.taskController.tasksCompletedToday;
    final totalTasksToday = widget.taskController.totalTasksToday;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // Modern App Bar
            _buildSliverAppBar(responsive),

            // Content
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: responsive.screenPadding,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),

                    // Stats Card
                    _buildStatsCard(
                        responsive, tasksCompletedToday, totalTasksToday),
                    SizedBox(height: responsive.sectionSpacing),

                    // Quick Stats Row
                    _buildQuickStats(responsive, tasks),
                    SizedBox(height: responsive.sectionSpacing),

                    // Tasks Section Header
                    if (tasks.isNotEmpty)
                      _buildSectionHeader(
                          context, 'Today\'s Tasks', tasks.length),
                  ],
                ),
              ),
            ),

            // Tasks List or Empty State
            if (tasks.isEmpty)
              SliverFillRemaining(
                child: _buildEmptyState(responsive),
              )
            else
              SliverPadding(
                padding: EdgeInsets.symmetric(
                  horizontal: responsive.screenPadding,
                  vertical: 16,
                ),
                sliver: _buildTasksListSliver(responsive, tasks),
              ),

            // Bottom spacing for FAB
            const SliverToBoxAdapter(
              child: SizedBox(height: 100),
            ),
          ],
        ),
      ),
      floatingActionButton: _buildFAB(context, responsive),
    );
  }

  Widget _buildSliverAppBar(Responsive responsive) {
    return SliverToBoxAdapter(
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: responsive.screenPadding,
          vertical: 16,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // App Icon and Name
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(
                Icons.track_changes_rounded,
                color: AppColors.textWhite,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'FocusPilot',
                    style: TextStyle(
                      fontSize: responsive.sp(18),
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                      letterSpacing: -0.3,
                    ),
                  ),
                  Text(
                    'Hello, $_userName 👋',
                    style: TextStyle(
                      fontSize: responsive.sp(13),
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            // Notifications Button
            Container(
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.border.withOpacity(0.5),
                ),
              ),
              child: IconButton(
                icon: Icon(
                  Icons.notifications_outlined,
                  color: AppColors.textSecondary,
                  size: 22,
                ),
                onPressed: () {
                  HapticFeedback.lightImpact();
                  // TODO: Navigate to notifications
                },
              ),
            ),
            const SizedBox(width: 8),

            // Logout Button
            Container(
              decoration: BoxDecoration(
                color: AppColors.errorLight,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.error.withOpacity(0.2),
                ),
              ),
              child: IconButton(
                icon: Icon(
                  Icons.logout_rounded,
                  color: AppColors.error,
                  size: 22,
                ),
                onPressed: () {
                  HapticFeedback.lightImpact();
                  _logout();
                },
                tooltip: 'Logout',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsCard(
      Responsive responsive, int tasksCompletedToday, int totalTasksToday) {
    final completionPercentage = totalTasksToday > 0
        ? (tasksCompletedToday / totalTasksToday * 100).toInt()
        : 0;

    return FadeTransition(
      opacity: _animationController,
      child: Container(
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.all(responsive.cardPadding + 4),
          child: Row(
            children: [
              Expanded(
                child: _buildStatsContent(
                  context,
                  completionPercentage,
                  tasksCompletedToday,
                  totalTasksToday,
                  responsive,
                ),
              ),
              if (!responsive.isMobile) const SizedBox(width: 24),
              if (!responsive.isMobile)
                _buildCircularProgress(completionPercentage, responsive),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatsContent(
    BuildContext context,
    int completionPercentage,
    int tasksCompletedToday,
    int totalTasksToday,
    Responsive responsive,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.trending_up_rounded,
              color: AppColors.textWhite.withOpacity(0.9),
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              'Today\'s Progress',
              style: TextStyle(
                fontSize: responsive.sp(15),
                fontWeight: FontWeight.w600,
                color: AppColors.textWhite.withOpacity(0.9),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '$tasksCompletedToday',
              style: TextStyle(
                fontSize: responsive.sp(36),
                fontWeight: FontWeight.w800,
                color: AppColors.textWhite,
                height: 1,
                letterSpacing: -1,
              ),
            ),
            const SizedBox(width: 4),
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                '/ $totalTasksToday',
                style: TextStyle(
                  fontSize: responsive.sp(20),
                  fontWeight: FontWeight.w600,
                  color: AppColors.textWhite.withOpacity(0.7),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'tasks completed',
          style: TextStyle(
            fontSize: responsive.sp(14),
            color: AppColors.textWhite.withOpacity(0.8),
          ),
        ),
        if (responsive.isMobile) ...[
          const SizedBox(height: 16),
          _buildMobileProgressBar(completionPercentage, responsive),
        ],
      ],
    );
  }

  Widget _buildMobileProgressBar(
      int completionPercentage, Responsive responsive) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: completionPercentage / 100,
                  minHeight: 8,
                  backgroundColor: AppColors.textWhite.withOpacity(0.2),
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.textWhite),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.textWhite.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '$completionPercentage%',
                style: TextStyle(
                  fontSize: responsive.sp(12),
                  fontWeight: FontWeight.w700,
                  color: AppColors.textWhite,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCircularProgress(
      int completionPercentage, Responsive responsive) {
    return SizedBox(
      width: 100,
      height: 100,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 100,
            height: 100,
            child: CircularProgressIndicator(
              value: completionPercentage / 100,
              strokeWidth: 8,
              backgroundColor: AppColors.textWhite.withOpacity(0.2),
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.textWhite),
              strokeCap: StrokeCap.round,
            ),
          ),
          Text(
            '$completionPercentage%',
            style: TextStyle(
              fontSize: responsive.sp(20),
              fontWeight: FontWeight.w800,
              color: AppColors.textWhite,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStats(Responsive responsive, List<Task> tasks) {
    final pendingTasks = tasks.where((t) => !t.isCompleted).length;
    final highPriorityTasks =
        tasks.where((t) => t.priority == TaskPriority.high).length;
    final completedTasks = tasks.where((t) => t.isCompleted).length;

    return Row(
      children: [
        Expanded(
          child: _buildStatItem(
            icon: Icons.pending_actions_rounded,
            label: 'Pending',
            value: '$pendingTasks',
            color: AppColors.warning,
            responsive: responsive,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatItem(
            icon: Icons.priority_high_rounded,
            label: 'High Priority',
            value: '$highPriorityTasks',
            color: AppColors.error,
            responsive: responsive,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatItem(
            icon: Icons.check_circle_rounded,
            label: 'Completed',
            value: '$completedTasks',
            color: AppColors.success,
            responsive: responsive,
          ),
        ),
      ],
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    required Responsive responsive,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: color.withOpacity(0.2),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: responsive.sp(18),
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: responsive.sp(11),
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title, int count) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: AppTypography.heading2(context).copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.primary.withOpacity(0.1),
                AppColors.primary.withOpacity(0.05),
              ],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppColors.primary.withOpacity(0.2),
            ),
          ),
          child: Text(
            '$count ${count == 1 ? 'task' : 'tasks'}',
            style: AppTypography.labelSmall(context, color: AppColors.primary)
                .copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTasksListSliver(Responsive responsive, List<Task> tasks) {
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final task = tasks[index];
          final delay = (index * 0.05).clamp(0.0, 0.8);

          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.2, 0),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: _animationController,
              curve: Interval(delay, 1.0, curve: Curves.easeOutCubic),
            )),
            child: FadeTransition(
              opacity: Tween<double>(begin: 0.0, end: 1.0).animate(
                CurvedAnimation(
                  parent: _animationController,
                  curve: Interval(delay, 1.0, curve: Curves.easeOut),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildTaskCard(task, responsive),
              ),
            ),
          );
        },
        childCount: tasks.length,
      ),
    );
  }

  Widget _buildTaskCard(Task task, Responsive responsive) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: task.isCompleted
              ? AppColors.success.withOpacity(0.3)
              : AppColors.border.withOpacity(0.5),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            HapticFeedback.lightImpact();
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => TaskDetailScreen(
                  task: task,
                  taskController: widget.taskController,
                ),
              ),
            );
          },
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Checkbox
                GestureDetector(
                  onTap: () => _toggleTaskCompletion(task),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: task.isCompleted
                          ? AppColors.success
                          : Colors.transparent,
                      border: Border.all(
                        color: task.isCompleted
                            ? AppColors.success
                            : AppColors.border,
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: task.isCompleted
                        ? const Icon(Icons.check, size: 16, color: Colors.white)
                        : null,
                  ),
                ),
                const SizedBox(width: 12),

                // Priority Indicator
                Container(
                  width: 4,
                  height: 40,
                  decoration: BoxDecoration(
                    color: _getPriorityColor(task.priority),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 12),

                // Task Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task.title,
                        style: TextStyle(
                          fontSize: responsive.sp(15),
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                          decoration: task.isCompleted
                              ? TextDecoration.lineThrough
                              : null,
                          decorationColor: AppColors.textTertiary,
                        ),
                      ),
                      if (task.description.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          task.description,
                          style: TextStyle(
                            fontSize: responsive.sp(13),
                            color: AppColors.textSecondary,
                            decoration: task.isCompleted
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      if (task.dueDate != null) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              Icons.schedule_rounded,
                              size: 14,
                              color: AppColors.textTertiary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _formatDueDate(task.dueDate!),
                              style: TextStyle(
                                fontSize: responsive.sp(12),
                                color: AppColors.textTertiary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 12),

                // Category Badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _getCategoryColor(task.category).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: _getCategoryColor(task.category).withOpacity(0.3),
                    ),
                  ),
                  child: Text(
                    task.category.displayName,
                    style: TextStyle(
                      fontSize: responsive.sp(11),
                      fontWeight: FontWeight.w600,
                      color: _getCategoryColor(task.category),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(Responsive responsive) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: responsive.responsiveValue(mobile: 140, tablet: 180),
              height: responsive.responsiveValue(mobile: 140, tablet: 180),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primary.withOpacity(0.1),
                    AppColors.secondary.withOpacity(0.1),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.task_alt_rounded,
                size: responsive.responsiveValue(mobile: 70, tablet: 90),
                color: AppColors.primary.withOpacity(0.5),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'No Tasks Yet!',
              style: TextStyle(
                fontSize: responsive.sp(24),
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Start your productivity journey by\nadding your first task',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: responsive.sp(15),
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 32),
            Container(
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: ElevatedButton.icon(
                onPressed: () {
                  HapticFeedback.lightImpact();
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          AddTaskScreen(taskController: widget.taskController),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  foregroundColor: AppColors.textWhite,
                  shadowColor: Colors.transparent,
                  padding: EdgeInsets.symmetric(
                    horizontal: responsive.responsiveValue(
                        mobile: 24, tablet: 32),
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.add_rounded, size: 22),
                label: Text(
                  'Add Your First Task',
                  style: TextStyle(
                    fontSize: responsive.sp(15),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFAB(BuildContext context, Responsive responsive) {
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.4),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            HapticFeedback.mediumImpact();
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    AddTaskScreen(taskController: widget.taskController),
              ),
            );
          },
          borderRadius: BorderRadius.circular(16),
          child: const Icon(
            Icons.add_rounded,
            color: AppColors.textWhite,
            size: 30,
          ),
        ),
      ),
    );
  }

  String _formatDueDate(DateTime dueDate) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final dueDay = DateTime(dueDate.year, dueDate.month, dueDate.day);

    if (dueDay == today) {
      return 'Today ${dueDate.hour}:${dueDate.minute.toString().padLeft(2, '0')}';
    } else if (dueDay == tomorrow) {
      return 'Tomorrow ${dueDate.hour}:${dueDate.minute.toString().padLeft(2, '0')}';
    } else {
      return '${dueDate.day}/${dueDate.month}/${dueDate.year}';
    }
  }
}