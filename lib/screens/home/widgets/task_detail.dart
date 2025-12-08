import 'package:flutter/material.dart';
import 'package:focus_pilot/screens/home/widgets/edit_task.dart';
import 'package:focus_pilot/utlis/app_dimensions.dart';
import 'package:focus_pilot/utlis/responsive.dart';
import 'package:focus_pilot/utlis/typography.dart';
import '../../../models/task.dart';
import '../../../controllers/task_controller.dart';


class TaskDetailScreen extends StatefulWidget {
  final Task task;
  final TaskController taskController;

  const TaskDetailScreen({
    super.key,
    required this.task,
    required this.taskController,
  });

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen>
    with SingleTickerProviderStateMixin {
  late Task _currentTask;
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _currentTask = widget.task;
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _toggleCompletion() {
    setState(() {
      _currentTask = _currentTask.copyWith(
        isCompleted: !_currentTask.isCompleted,
      );
    });
    widget.taskController.updateTask(_currentTask);
    _showSnackBar(
      _currentTask.isCompleted ? 'Task completed! 🎉' : 'Task marked as incomplete',
      isSuccess: _currentTask.isCompleted,
    );
  }

  void _editTask() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditTaskScreen(
          task: _currentTask,
          taskController: widget.taskController,
        ),
      ),
    );

    if (result != null && result is Task) {
      setState(() {
        _currentTask = result;
      });
    }
  }

  void _deleteTask() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: AppBorderRadius.large,
        ),
        title: Text(
          'Delete Task',
          style: AppTypography.heading3(context),
        ),
        content: Text(
          'Are you sure you want to delete this task? This action cannot be undone.',
          style: AppTypography.body(context, color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: AppTypography.button(context, color: AppColors.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () {
              widget.taskController.deleteTask(_currentTask.id);
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Close detail screen
              _showSnackBar('Task deleted', isSuccess: false);
            },
            child: Text(
              'Delete',
              style: AppTypography.button(context, color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }

  void _showSnackBar(String message, {bool isSuccess = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: AppTypography.body(context, color: AppColors.textWhite),
        ),
        backgroundColor: isSuccess ? AppColors.success : AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: AppBorderRadius.medium,
        ),
        margin: AppSpacing.padding,
      ),
    );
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

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final dateDay = DateTime(date.year, date.month, date.day);

    if (dateDay == today) {
      return 'Today at ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
    } else if (dateDay == yesterday) {
      return 'Yesterday at ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
    } else {
      return '${date.day}/${date.month}/${date.year} at ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
    }
  }

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColors.backgroundWhite,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new,
            color: AppColors.textPrimary,
            size: responsive.iconSize - 4,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Task Details',
          style: AppTypography.heading2(context),
        ),
        actions: [
          IconButton(
            icon: Icon(
              Icons.edit_outlined,
              color: AppColors.primary,
              size: responsive.iconSize,
            ),
            onPressed: _editTask,
          ),
          IconButton(
            icon: Icon(
              Icons.delete_outline,
              color: AppColors.error,
              size: responsive.iconSize,
            ),
            onPressed: _deleteTask,
          ),
          SizedBox(width: AppDimensions.spacing8),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: AppSpacing.screenVertical(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildCompletionToggle(responsive),
              SizedBox(height: responsive.sectionSpacing),
              _buildTaskTitleCard(responsive),
              SizedBox(height: AppDimensions.spacing16),
              _buildTaskDescriptionCard(responsive),
              SizedBox(height: AppDimensions.spacing16),
              _buildTaskInfoCard(responsive),
              SizedBox(height: AppDimensions.spacing16),
              _buildDatesCard(responsive),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCompletionToggle(Responsive responsive) {
    return FadeTransition(
      opacity: _animationController,
      child: Padding(
        padding: AppSpacing.screen(context),
        child: Container(
          decoration: BoxDecoration(
            gradient: _currentTask.isCompleted
                ? AppColors.successGradient
                : AppColors.primaryGradient,
            borderRadius: AppBorderRadius.large,
            boxShadow: _currentTask.isCompleted
                ? AppShadows.success
                : AppShadows.primary,
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: _toggleCompletion,
              borderRadius: AppBorderRadius.large,
              child: Padding(
                padding: EdgeInsets.all(responsive.cardPadding),
                child: Row(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: responsive.responsiveValue(mobile: 28, tablet: 32),
                      height: responsive.responsiveValue(mobile: 28, tablet: 32),
                      decoration: BoxDecoration(
                        color: AppColors.textWhite,
                        borderRadius: AppBorderRadius.small,
                      ),
                      child: Icon(
                        _currentTask.isCompleted
                            ? Icons.check_circle
                            : Icons.circle_outlined,
                        color: _currentTask.isCompleted
                            ? AppColors.success
                            : AppColors.primary,
                        size: responsive.responsiveValue(mobile: 24, tablet: 28),
                      ),
                    ),
                    SizedBox(width: AppDimensions.spacing16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _currentTask.isCompleted
                                ? 'Task Completed'
                                : 'Mark as Complete',
                            style: AppTypography.body(
                              context,
                              color: AppColors.textWhite,
                            ).copyWith(fontWeight: FontWeight.w600),
                          ),
                          SizedBox(height: AppDimensions.spacing4),
                          Text(
                            _currentTask.isCompleted
                                ? 'Tap to mark as incomplete'
                                : 'Tap to mark this task as done',
                            style: AppTypography.bodySmall(
                              context,
                              color: AppColors.textWhite.withOpacity(0.9),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.chevron_right,
                      color: AppColors.textWhite,
                      size: responsive.iconSize,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTaskTitleCard(Responsive responsive) {
    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0, 0.1),
        end: Offset.zero,
      ).animate(CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.2, 0.6, curve: Curves.easeOut),
      )),
      child: Padding(
        padding: AppSpacing.screen(context),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(responsive.cardPadding),
          decoration: BoxDecoration(
            color: AppColors.backgroundWhite,
            borderRadius: AppBorderRadius.large,
            boxShadow: AppShadows.medium,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.task_alt,
                    color: AppColors.primary,
                    size: responsive.iconSize,
                  ),
                  SizedBox(width: AppDimensions.spacing12),
                  Text(
                    'Title',
                    style: AppTypography.label(
                      context,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              SizedBox(height: AppDimensions.spacing12),
              Text(
                _currentTask.title,
                style: AppTypography.heading2(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTaskDescriptionCard(Responsive responsive) {
    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0, 0.1),
        end: Offset.zero,
      ).animate(CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.3, 0.7, curve: Curves.easeOut),
      )),
      child: Padding(
        padding: AppSpacing.screen(context),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(responsive.cardPadding),
          decoration: BoxDecoration(
            color: AppColors.backgroundWhite,
            borderRadius: AppBorderRadius.large,
            boxShadow: AppShadows.medium,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.description_outlined,
                    color: AppColors.primary,
                    size: responsive.iconSize,
                  ),
                  SizedBox(width: AppDimensions.spacing12),
                  Text(
                    'Description',
                    style: AppTypography.label(
                      context,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              SizedBox(height: AppDimensions.spacing12),
              Text(
                _currentTask.description.isEmpty
                    ? 'No description provided'
                    : _currentTask.description,
                style: AppTypography.body(
                  context,
                  color: _currentTask.description.isEmpty
                      ? AppColors.textTertiary
                      : AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTaskInfoCard(Responsive responsive) {
    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0, 0.1),
        end: Offset.zero,
      ).animate(CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.4, 0.8, curve: Curves.easeOut),
      )),
      child: Padding(
        padding: AppSpacing.screen(context),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(responsive.cardPadding),
          decoration: BoxDecoration(
            color: AppColors.backgroundWhite,
            borderRadius: AppBorderRadius.large,
            boxShadow: AppShadows.medium,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: AppColors.primary,
                    size: responsive.iconSize,
                  ),
                  SizedBox(width: AppDimensions.spacing12),
                  Text(
                    'Task Information',
                    style: AppTypography.label(
                      context,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              SizedBox(height: AppDimensions.spacing16),
              _buildInfoRow(
                context,
                responsive,
                'Category',
                _currentTask.category.displayName,
                _getCategoryColor(_currentTask.category),
              ),
              SizedBox(height: AppDimensions.spacing16),
              _buildInfoRow(
                context,
                responsive,
                'Priority',
                _currentTask.priority.displayName,
                _getPriorityColor(_currentTask.priority),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    BuildContext context,
    Responsive responsive,
    String label,
    String value,
    Color color,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTypography.body(context, color: AppColors.textSecondary),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: AppBorderRadius.round,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
              ),
              SizedBox(width: AppDimensions.spacing8),
              Text(
                value,
                style: AppTypography.bodyMedium(context, color: color)
                    .copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDatesCard(Responsive responsive) {
    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0, 0.1),
        end: Offset.zero,
      ).animate(CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.5, 0.9, curve: Curves.easeOut),
      )),
      child: Padding(
        padding: AppSpacing.screen(context),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(responsive.cardPadding),
          decoration: BoxDecoration(
            color: AppColors.backgroundWhite,
            borderRadius: AppBorderRadius.large,
            boxShadow: AppShadows.medium,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    color: AppColors.primary,
                    size: responsive.iconSize,
                  ),
                  SizedBox(width: AppDimensions.spacing12),
                  Text(
                    'Dates',
                    style: AppTypography.label(
                      context,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              SizedBox(height: AppDimensions.spacing16),
              _buildDateRow(
                context,
                'Created',
                _formatDate(_currentTask.createdAt),
                Icons.add_circle_outline,
              ),
              if (_currentTask.dueDate != null) ...[
                SizedBox(height: AppDimensions.spacing12),
                Divider(color: AppColors.border),
                SizedBox(height: AppDimensions.spacing12),
                _buildDateRow(
                  context,
                  'Due Date',
                  _formatDate(_currentTask.dueDate!),
                  Icons.schedule,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDateRow(
    BuildContext context,
    String label,
    String value,
    IconData icon,
  ) {
    return Row(
      children: [
        Container(
          padding: AppSpacing.paddingS,
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            borderRadius: AppBorderRadius.small,
          ),
          child: Icon(
            icon,
            color: AppColors.primary,
            size: 20,
          ),
        ),
        SizedBox(width: AppDimensions.spacing12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTypography.label(
                  context,
                  color: AppColors.textSecondary,
                ),
              ),
              SizedBox(height: AppDimensions.spacing4),
              Text(
                value,
                style: AppTypography.body(context),
              ),
            ],
          ),
        ),
      ],
    );
  }
}