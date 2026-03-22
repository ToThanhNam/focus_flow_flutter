import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:focus_flow_flutter/core/theme/app_palette.dart';
import 'package:focus_flow_flutter/features/focus_mode/presentation/screens/focus_mode_screen.dart';
import 'package:focus_flow_flutter/features/task_detail/presentation/widgets/priority_badge.dart';
import 'package:focus_flow_flutter/features/task_detail/presentation/widgets/focus_insights_card.dart';
import 'package:focus_flow_flutter/features/task_detail/presentation/widgets/task_settings_row.dart';
import 'package:focus_flow_flutter/features/task_detail/presentation/widgets/notes_section.dart';
import 'package:focus_flow_flutter/features/task_detail/presentation/widgets/sub_task_item.dart';
import 'package:focus_flow_flutter/features/task_detail/presentation/widgets/pomodoro_config_sheet.dart';
import 'package:focus_flow_flutter/features/task_detail/presentation/widgets/due_date_picker_sheet.dart';
import 'package:focus_flow_flutter/features/task_detail/presentation/widgets/reminder_picker_sheet.dart';
import 'package:focus_flow_flutter/features/task/domain/entities/task_entity.dart';
import 'package:focus_flow_flutter/features/task/presentation/bloc/task_bloc.dart';
import 'package:focus_flow_flutter/features/task/presentation/bloc/task_event.dart';
import 'package:focus_flow_flutter/features/task/presentation/bloc/task_state.dart';

class TaskDetailScreen extends StatelessWidget {
  final TaskEntity task;

  const TaskDetailScreen({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
    // Listen for the latest version of this task from the bloc
    return BlocBuilder<TaskBloc, TaskState>(
      buildWhen: (prev, curr) => curr is TaskLoaded,
      builder: (context, state) {
        // Find the latest version of this task from state.
        TaskEntity currentTask = task;
        if (state is TaskLoaded) {
          for (final t in state.tasks) {
            if (t.id == task.id) {
              currentTask = t;
              break;
            }
          }
        }

        return _TaskDetailBody(task: currentTask);
      },
    );
  }
}

class _TaskDetailBody extends StatefulWidget {
  final TaskEntity task;

  const _TaskDetailBody({required this.task});

  @override
  State<_TaskDetailBody> createState() => _TaskDetailBodyState();
}

class _TaskDetailBodyState extends State<_TaskDetailBody> {
  final TextEditingController _subtaskController = TextEditingController();
  final FocusNode _subtaskFocus = FocusNode();
  DateTime? _reminderDateTime;

  TaskEntity get task => widget.task;

  @override
  void dispose() {
    _subtaskController.dispose();
    _subtaskFocus.dispose();
    super.dispose();
  }

  void _submitSubtask() {
    final title = _subtaskController.text.trim();
    if (title.isEmpty || task.id == null) return;
    context.read<TaskBloc>().add(
          CreateSubtaskEvent(taskId: task.id!, title: title),
        );
    _subtaskController.clear();
  }

  String get _reminderLabel {
    if (_reminderDateTime == null) return 'None';
    final dt = _reminderDateTime!;
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final h = dt.hour;
    final isPM = h >= 12;
    final displayH = h == 0 ? 12 : (h > 12 ? h - 12 : h);
    final amPm = isPM ? 'PM' : 'AM';
    return '${months[dt.month - 1]} ${dt.day}, $displayH:${dt.minute.toString().padLeft(2, '0')} $amPm';
  }

  Color get _priorityColor {
    switch (task.priority) {
      case 'HIGH':
        return Colors.redAccent;
      case 'MEDIUM':
        return Colors.amber;
      case 'LOW':
      default:
        return Colors.blue;
    }
  }

  Color get _priorityBgColor {
    switch (task.priority) {
      case 'HIGH':
        return const Color(0xFFFEF2F2);
      case 'MEDIUM':
        return const Color(0xFFFFFBEB);
      case 'LOW':
      default:
        return const Color(0xFFEFF6FF);
    }
  }

  String get _statusLabel {
    switch (task.status) {
      case 'COMPLETED':
        return 'Completed';
      case 'IN_PROGRESS':
        return 'In Progress';
      case 'PENDING':
      default:
        return 'Pending';
    }
  }

  String get _dueDateLabel {
    if (task.dueDate == null) return 'No due date';
    final d = task.dueDate!;
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return '${weekdays[d.weekday - 1]}, ${months[d.month - 1]} ${d.day}, ${d.year}';
  }

  int get _completedSubtaskCount =>
      task.subtasks.where((s) => s.isCompleted).length;

  @override
  Widget build(BuildContext context) {
    final focusedDrops = task.completedDrops.toDouble();
    final goalDrops = task.estimatedDrops.toDouble();

    return BlocListener<TaskBloc, TaskState>(
      listener: (context, state) {
        if (state is TaskDeleted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        backgroundColor: AppPalette.backgroundLight,
        body: Stack(
          children: [
            CustomScrollView(
              slivers: [
                // ── App Bar ──
                SliverAppBar(
                  backgroundColor: AppPalette.backgroundLight,
                  elevation: 0,
                  scrolledUnderElevation: 0,
                  pinned: true,
                  leading: IconButton(
                    icon: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.06),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 16,
                        color: AppPalette.textMain,
                      ),
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  actions: [
                    IconButton(
                      icon: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.06),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.delete_outline_rounded,
                          size: 20,
                          color: Colors.redAccent,
                        ),
                      ),
                      onPressed: () => _confirmDelete(context),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: IconButton(
                        icon: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.06),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.more_horiz_rounded,
                            size: 18,
                            color: AppPalette.textMain,
                          ),
                        ),
                        onPressed: () {},
                      ),
                    ),
                  ],
                ),
                // ── Body ──
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      _buildTaskInfoSection(),
                      const SizedBox(height: 28),
                      FocusInsightsCard(
                        focusedHours: focusedDrops * 25 / 60,
                        goalHours: goalDrops * 25 / 60,
                      ),
                      const SizedBox(height: 28),
                      _buildSettingsLabel(),
                      const SizedBox(height: 10),
                      TaskSettingsRow(
                        items: [
                          TaskSettingItem(
                            icon: Icons.timer_outlined,
                            label: 'Pomodoro',
                            value: '${task.estimatedDrops} sessions / ${task.estimatedMinutes ?? 25}m',
                            onTap: () => _showPomodoroConfig(context),
                          ),
                          TaskSettingItem(
                            icon: Icons.calendar_today_rounded,
                            label: 'Due Date',
                            value: _dueDateLabel,
                            valueColor: AppPalette.primary,
                            onTap: () => _showDueDatePicker(context),
                          ),
                          TaskSettingItem(
                            icon: Icons.notifications_none_rounded,
                            label: 'Reminder',
                            value: _reminderLabel,
                            valueColor: _reminderDateTime != null
                                ? AppPalette.primary
                                : null,
                            onTap: () => _showReminderPicker(context),
                          ),
                          TaskSettingItem(
                            icon: Icons.repeat_rounded,
                            label: 'Repeat',
                            value: 'None',
                          ),
                        ],
                      ),
                      const SizedBox(height: 28),
                      NotesSection(
                        noteText: task.notes ?? '',
                        onChanged: (notes) {
                          if (task.id != null) {
                            context.read<TaskBloc>().add(
                                  UpdateTaskEvent(
                                    taskId: task.id!,
                                    notes: notes,
                                  ),
                                );
                          }
                        },
                      ),
                      const SizedBox(height: 28),
                      _buildSubTasksSection(context),
                    ]),
                  ),
                ),
              ],
            ),

            // ── Floating CTA ──
            Positioned(
              left: 20,
              right: 20,
              bottom: MediaQuery.of(context).padding.bottom + 20,
              child: GestureDetector(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => FocusModeScreen(task: task),
                    ),
                  );
                },
                child: Container(
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppPalette.primary,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: AppPalette.primary.withValues(alpha: 0.35),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.play_arrow_rounded,
                          color: Colors.white, size: 22),
                      SizedBox(width: 8),
                      Text(
                        'Start Focus Session',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete Task'),
        content: Text(
          'Are you sure you want to delete "${task.title}"? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              'Cancel',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              if (task.id != null) {
                context.read<TaskBloc>().add(
                      DeleteTaskEvent(taskId: task.id!),
                    );
              }
            },
            child: const Text(
              'Delete',
              style: TextStyle(
                color: Colors.redAccent,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Pomodoro config bottom sheet ────────────────────────────
  Future<void> _showPomodoroConfig(BuildContext context) async {
    final config = await PomodoroConfigSheet.show(
      context,
      initialSessions: task.estimatedDrops,
      initialDurationMinutes: task.estimatedMinutes ?? 25,
    );
    if (config != null && task.id != null) {
      context.read<TaskBloc>().add(
            UpdateTaskEvent(
              taskId: task.id!,
              estimatedDrops: config.sessions,
              estimatedMinutes: config.durationMinutes,
            ),
          );
    }
  }

  // ─── Due date picker bottom sheet ───────────────────────────
  Future<void> _showDueDatePicker(BuildContext context) async {
    final picked = await DueDatePickerSheet.show(
      context,
      initialDate: task.dueDate,
    );
    if (picked != null && task.id != null) {
      context.read<TaskBloc>().add(
            UpdateTaskEvent(
              taskId: task.id!,
              dueDate: picked,
            ),
          );
    }
  }

  // ─── Reminder picker bottom sheet ──────────────────────────
  Future<void> _showReminderPicker(BuildContext context) async {
    final picked = await ReminderPickerSheet.show(
      context,
      initialDateTime: _reminderDateTime ?? DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _reminderDateTime = picked;
      });
    }
  }

  // ─── Task Info ───────────────────────────────────────────────
  Widget _buildTaskInfoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            PriorityBadge(
              label: task.priority,
              color: _priorityColor,
              bgColor: _priorityBgColor,
              borderColor: _priorityColor.withValues(alpha: 0.2),
            ),
            const SizedBox(width: 8),
            PriorityBadge(
              label: _statusLabel,
              color: AppPalette.primary,
              bgColor: AppPalette.primary.withValues(alpha: 0.08),
              borderColor: AppPalette.primary.withValues(alpha: 0.2),
              trailingIcon: Icons.keyboard_arrow_down_rounded,
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          task.title,
          style: GoogleFonts.merriweather(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: AppPalette.textMain,
            height: 1.3,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            const Icon(
              Icons.calendar_today_rounded,
              size: 14,
              color: AppPalette.textSub,
            ),
            const SizedBox(width: 6),
            Text(
              'Due $_dueDateLabel',
              style: const TextStyle(color: AppPalette.textSub, fontSize: 13),
            ),
            const SizedBox(width: 16),
            const Icon(
              Icons.water_drop_rounded,
              size: 14,
              color: AppPalette.textSub,
            ),
            const SizedBox(width: 6),
            Text(
              '${task.estimatedDrops} drops estimated',
              style: const TextStyle(color: AppPalette.textSub, fontSize: 13),
            ),
          ],
        ),
      ],
    );
  }

  // ─── Settings label ──────────────────────────────────────────
  Widget _buildSettingsLabel() {
    return const Padding(
      padding: EdgeInsets.only(left: 4),
      child: Text(
        'SETTINGS',
        style: TextStyle(
          color: AppPalette.textSub,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  // ─── Sub-tasks ───────────────────────────────────────────────
  Widget _buildSubTasksSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'SUB-TASKS',
                style: TextStyle(
                  color: AppPalette.textSub,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppPalette.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$_completedSubtaskCount/${task.subtasks.length}',
                  style: TextStyle(
                    color: AppPalette.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
        // Subtask items — driven by real data
        ...task.subtasks.map((subtask) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: SubTaskItem(
              title: subtask.title,
              isCompleted: subtask.isCompleted,
              onChanged: (value) {
                if (task.id != null && subtask.id != null) {
                  context.read<TaskBloc>().add(ToggleSubtaskEvent(
                        taskId: task.id!,
                        subtaskId: subtask.id!,
                        completed: value,
                      ));
                }
              },
            ),
          );
        }),
        if (task.subtasks.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              'No sub-tasks yet',
              style: TextStyle(fontSize: 13, color: Colors.grey[400]),
            ),
          ),
        const SizedBox(height: 4),
        // ── Quick-add subtask input (dashed border) ──
        CustomPaint(
          painter: _DashedBorderPainter(
            color: const Color(0xFFE2E8F0),
            strokeWidth: 1.5,
            gap: 5.0,
            dashWidth: 6.0,
            borderRadius: 16,
          ),
          child: SizedBox(
            height: 44,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _subtaskController,
                    focusNode: _subtaskFocus,
                    onSubmitted: (_) => _submitSubtask(),
                    textInputAction: TextInputAction.done,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppPalette.textMain,
                    ),
                    decoration: InputDecoration(
                      hintText: '+ Add a sub-task, press Enter to save',
                      hintStyle:
                          TextStyle(color: Colors.grey[400], fontSize: 13),
                      border: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                      errorBorder: InputBorder.none,
                      focusedErrorBorder: InputBorder.none,
                      contentPadding: const EdgeInsets.only(left: 16),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ─── Dashed border painter (same as dashboard) ────────────────
class _DashedBorderPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double gap;
  final double dashWidth;
  final double borderRadius;

  _DashedBorderPainter({
    required this.color,
    this.strokeWidth = 1.5,
    this.gap = 5.0,
    this.dashWidth = 6.0,
    this.borderRadius = 16,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, size.width, size.height),
        Radius.circular(borderRadius),
      ));

    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final end = (distance + dashWidth).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance += dashWidth + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) =>
      color != oldDelegate.color ||
      strokeWidth != oldDelegate.strokeWidth ||
      gap != oldDelegate.gap ||
      dashWidth != oldDelegate.dashWidth;
}

// Keep SubTaskData for backward compatibility if needed elsewhere
class SubTaskData {
  final String title;
  final bool isCompleted;

  const SubTaskData({required this.title, required this.isCompleted});
}
