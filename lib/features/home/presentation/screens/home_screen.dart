import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:focus_flow_flutter/core/theme/app_palette.dart';
import 'package:focus_flow_flutter/features/home/domain/entities/task_category.dart';
import 'package:focus_flow_flutter/features/home/presentation/widgets/category_chips_bar.dart';
import 'package:focus_flow_flutter/features/home/presentation/widgets/congratulation_overlay.dart';
import 'package:focus_flow_flutter/features/home/presentation/widgets/ask_ai_bar.dart';
import 'package:focus_flow_flutter/features/home/presentation/widgets/daily_stats_row.dart';
import 'package:focus_flow_flutter/features/home/presentation/widgets/dashboard_header.dart';
import 'package:focus_flow_flutter/features/home/presentation/widgets/focus_task_card.dart';
import 'package:focus_flow_flutter/features/focus_mode/presentation/screens/focus_mode_screen.dart';
import 'package:focus_flow_flutter/features/task_detail/presentation/screens/task_detail_screen.dart';
import 'package:focus_flow_flutter/features/task/domain/entities/task_entity.dart';
import 'package:focus_flow_flutter/features/task/presentation/bloc/task_bloc.dart';
import 'package:focus_flow_flutter/features/task/presentation/bloc/task_event.dart';
import 'package:focus_flow_flutter/features/task/presentation/bloc/task_state.dart';
import 'package:focus_flow_flutter/features/task/data/services/task_sync_service.dart';
import 'package:focus_flow_flutter/features/home/presentation/screens/daily_performance_screen.dart';
import 'package:get_it/get_it.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback? onMenuPressed;

  const HomeScreen({super.key, this.onMenuPressed});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _quickAddController = TextEditingController();
  final FocusNode _quickAddFocus = FocusNode();
  final AudioPlayer _audioPlayer = AudioPlayer();
  int _selectedDrops = 1; // default 1 pomodoro
  TaskCategory _selectedCategory = TaskCategory.today;

  @override
  void initState() {
    super.initState();
    // Load tasks from local Isar (instant, works offline)
    context.read<TaskBloc>().add(const LoadTasks());
    // Pull remote updates in background, then refresh the task list
    _syncAndReload();
  }

  Future<void> _syncAndReload() async {
    try {
      final syncService = GetIt.instance<TaskSyncService>();
      await syncService.fullSync();
      // Refresh task list after sync completes
      if (mounted) {
        context.read<TaskBloc>().add(const LoadTasks());
      }
    } catch (_) {
      // Sync failed (offline) — local data already loaded, no problem
    }
  }

  @override
  void dispose() {
    _quickAddController.dispose();
    _quickAddFocus.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  void _submitQuickAdd() {
    final title = _quickAddController.text.trim();
    if (title.isEmpty) return;
    context.read<TaskBloc>().add(
          QuickCreateTask(
            title: title,
            estimatedDrops: _selectedDrops,
            dueDate: _selectedCategory.dueDateForNewTask,
          ),
        );
    _quickAddController.clear();
    _quickAddFocus.unfocus();
    setState(() => _selectedDrops = 1); // reset to default
  }

  void _showDropsPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Focus Drops',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppPalette.textMain,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Each drop = 25 min focus session',
                style: TextStyle(fontSize: 12, color: Colors.grey[500]),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: List.generate(6, (i) {
                  final drops = i + 1;
                  final isSelected = drops == _selectedDrops;
                  return GestureDetector(
                    onTap: () {
                      setState(() => _selectedDrops = drops);
                      Navigator.pop(ctx);
                    },
                    child: Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppPalette.primary.withValues(alpha: 0.1)
                            : Colors.grey[100],
                        border: Border.all(
                          color: isSelected
                              ? AppPalette.primary
                              : Colors.transparent,
                          width: 2,
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.water_drop_rounded,
                            size: 18,
                            color:
                                isSelected ? AppPalette.primary : Colors.grey,
                          ),
                          Text(
                            '$drops',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: isSelected
                                  ? AppPalette.primary
                                  : AppPalette.textMain,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showCongratulationOverlay(
    BuildContext context,
    int completedCount,
    int totalCount,
  ) {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, animation, secondaryAnimation) {
        return CongratulationOverlay(
          completedCount: completedCount,
          totalCount: totalCount,
          userName: 'Nam',
          onDismiss: () => Navigator.of(context).pop(),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppPalette.backgroundLight,
      body: BlocListener<TaskBloc, TaskState>(
        listener: (context, state) {
          if (state is TaskCompleted) {
            _audioPlayer.play(AssetSource('sounds/task_complete.wav'));
          } else if (state is AllTasksCompleted) {
            _showCongratulationOverlay(
              context,
              state.completedCount,
              state.totalCount,
            );
          }
        },
        child: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 100),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DashboardHeader(onMenuPressed: widget.onMenuPressed),
                    const SizedBox(height: 24),
                    const AskAIBar(),
                    const SizedBox(height: 32),
                    _buildDailyStatsHeader(),
                    const SizedBox(height: 16),
                    BlocBuilder<TaskBloc, TaskState>(
                      builder: (context, state) {
                        if (state is TaskLoaded) {
                          return DailyStatsRow(
                            completedToday: state.completedToday,
                            totalToday: state.totalToday,
                            streakDays: state.streakDays,
                          );
                        }
                        return const DailyStatsRow();
                      },
                    ),
                    const SizedBox(height: 32),
                    // Today's Focus header
                    BlocBuilder<TaskBloc, TaskState>(
                      builder: (context, state) {
                        final allTasks =
                            state is TaskLoaded ? state.tasks : <TaskEntity>[];
                        final filtered =
                            _selectedCategory.filterTasks(allTasks);
                        return _buildTodaysFocusHeader(
                            filtered.length, _selectedCategory);
                      },
                    ),
                    const SizedBox(height: 12),
                    // Category chips
                    CategoryChipsBar(
                      selectedCategory: _selectedCategory,
                      onCategorySelected: (cat) {
                        setState(() => _selectedCategory = cat);
                      },
                    ),
                    const SizedBox(height: 16),
                    // Quick Add — dashed border, same style as design
                    _buildQuickAddInput(),
                    const SizedBox(height: 16),
                    // Task list
                    BlocBuilder<TaskBloc, TaskState>(
                      builder: (context, state) {
                        if (state is TaskLoading) {
                          return const Center(
                            child: Padding(
                              padding: EdgeInsets.all(32),
                              child: CircularProgressIndicator(),
                            ),
                          );
                        }
                        if (state is TaskError) {
                          return _buildErrorState(state.message);
                        }
                        if (state is TaskLoaded) {
                          final filtered =
                              _selectedCategory.filterTasks(state.tasks);
                          if (filtered.isEmpty) {
                            return _buildEmptyState();
                          }
                          return Column(
                            children: filtered
                                .map((task) => _buildTaskCard(context, task))
                                .toList(),
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ],
                ),
              ),
            ),
            // Floating Action Button
            Positioned(
              bottom: 40,
              right: 24,
              child: GestureDetector(
                onTap: () => _quickAddFocus.requestFocus(),
                child: Container(
                  height: 56,
                  width: 56,
                  decoration: BoxDecoration(
                    color: AppPalette.textMain,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppPalette.textMain.withValues(alpha: 0.3),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.add, color: Colors.white, size: 28),
                ),
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }

  // ─── Today's Focus header ─────────────────────────────────────
  Widget _buildTodaysFocusHeader(int count, TaskCategory category) {
    final title = category == TaskCategory.today
        ? "Today's Focus"
        : category.label;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppPalette.textMain,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFFE2E8F0),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '$count',
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: AppPalette.textSub,
                ),
              ),
            ),
          ],
        ),
        Text(
          'View All',
          style: TextStyle(
            color: AppPalette.primary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  // ─── Quick Add — dashed border, matching Stitch design ────────
  Widget _buildQuickAddInput() {
    // Always use subtle slate color — matches Stitch: border-dashed border-slate-200
    const borderColor = Color(0xFFE2E8F0);

    return CustomPaint(
      painter: _DashedBorderPainter(
        color: borderColor,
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
                controller: _quickAddController,
                focusNode: _quickAddFocus,
                onSubmitted: (_) => _submitQuickAdd(),
                style:
                    const TextStyle(fontSize: 13, color: AppPalette.textMain),
                decoration: InputDecoration(
                  hintText: '+ Add a task, press Enter to save',
                  hintStyle: TextStyle(color: Colors.grey[400], fontSize: 13),
                  // Remove ALL borders from the TextField itself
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
            // Clock icon (tap to pick pomodoro drops)
            GestureDetector(
              onTap: _showDropsPicker,
              child: Padding(
                padding: const EdgeInsets.only(right: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.schedule, color: Colors.grey[400], size: 18),
                    if (_selectedDrops > 1)
                      Padding(
                        padding: const EdgeInsets.only(left: 2),
                        child: Text(
                          '${_selectedDrops}x',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: AppPalette.primary,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child:
                  Icon(Icons.flag_outlined, color: Colors.grey[400], size: 18),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Build task card ──────────────────────────────────────────
  Widget _buildTaskCard(BuildContext context, TaskEntity task) {
    final isHigh = task.priority == 'HIGH';
    final priorityColor = _priorityColor(task.priority);
    final priorityBgColor = _priorityBgColor(task.priority);
    final timeLabel = _timeLabel(task);

    return FocusTaskCard(
      isHighPriority: isHigh,
      title: task.title,
      description: task.description ?? '',
      time: timeLabel,
      priorityLabel: task.priority,
      priorityColor: priorityColor,
      priorityBgColor: priorityBgColor,
      onDonePressed: () {
        if (task.id != null) {
          context.read<TaskBloc>().add(CompleteTaskEvent(taskId: task.id!));
        }
      },
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => TaskDetailScreen(task: task),
          ),
        );
      },
      onPlayPressed: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => FocusModeScreen(task: task),
          ),
        );
      },
    );
  }

  // ─── Empty state ──────────────────────────────────────────────
  Widget _buildEmptyState() {
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 48),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(Icons.task_alt_rounded, size: 48, color: Colors.grey[300]),
            const SizedBox(height: 12),
            Text(
              'No tasks yet',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.grey[400],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Use the field above to add your first task',
              style: TextStyle(fontSize: 12, color: Colors.grey[400]),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Error state ──────────────────────────────────────────────
  Widget _buildErrorState(String message) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          Icon(Icons.error_outline_rounded, size: 48, color: Colors.red[300]),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: Colors.red[400]),
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () => context.read<TaskBloc>().add(const LoadTasks()),
            child: Text(
              'Tap to retry',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppPalette.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Helpers ──────────────────────────────────────────────────
  Widget _buildDailyStatsHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Daily Stats',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppPalette.textMain,
          ),
        ),
        GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const DailyPerformanceScreen(),
              ),
            );
          },
          child: Icon(
            Icons.bar_chart,
            color: AppPalette.textSub,
            size: 24,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: AppPalette.textMain,
      ),
    );
  }

  Color _priorityColor(String priority) {
    switch (priority) {
      case 'HIGH':
        return Colors.redAccent;
      case 'MEDIUM':
        return Colors.amber;
      case 'LOW':
      default:
        return Colors.blue;
    }
  }

  Color _priorityBgColor(String priority) {
    switch (priority) {
      case 'HIGH':
        return const Color(0xFFFEF2F2);
      case 'MEDIUM':
        return const Color(0xFFFFFBEB);
      case 'LOW':
      default:
        return const Color(0xFFEFF6FF);
    }
  }

  String _timeLabel(TaskEntity task) {
    if (task.estimatedDrops > 0) {
      final minutes = task.estimatedDrops * 25;
      if (minutes >= 60) {
        final h = minutes ~/ 60;
        final m = minutes % 60;
        return m > 0 ? '${h}h${m}m est.' : '${h}h est.';
      }
      return '${minutes}m est.';
    }
    if (task.dueTime != null) return task.dueTime!;
    return '';
  }
}

/// CustomPainter that draws a dashed rounded-rectangle border.
/// Matches the Stitch design: `border-2 border-dashed border-slate-200 rounded-2xl`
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

    // Walk along the path and draw individual dash segments
    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final end = (distance + dashWidth).clamp(0.0, metric.length);
        canvas.drawPath(
          metric.extractPath(distance, end),
          paint,
        );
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
