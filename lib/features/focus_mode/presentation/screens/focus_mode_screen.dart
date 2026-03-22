import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../../task/domain/entities/task_entity.dart';
import '../../data/repositories/focus_session_repository.dart';
import '../cubit/focus_timer_cubit.dart';
import '../cubit/focus_timer_state.dart';
import '../cubit/mixer_cubit.dart';
import '../services/mixer_audio_service.dart';
import '../widgets/distraction_parking_lot_sheet.dart';
import '../widgets/focus_timer_painter.dart';
import '../widgets/glass_button.dart';
import '../widgets/mixer_bottom_sheet.dart';
import 'fullscreen_clock_screen.dart';

class FocusModeScreen extends StatelessWidget {
  final TaskEntity task;

  const FocusModeScreen({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => FocusTimerCubit(
            repository: GetIt.instance<FocusSessionRepository>(),
            taskId: task.id,
            totalSessions: task.estimatedDrops,
            focusDurationMinutes: task.estimatedMinutes ?? 25,
          ),
        ),
        BlocProvider(
          create: (_) => MixerCubit(
            audioService: MixerAudioService(),
          ),
        ),
      ],
      child: _FocusModeBody(task: task),
    );
  }
}

class _FocusModeBody extends StatefulWidget {
  final TaskEntity task;

  const _FocusModeBody({required this.task});

  @override
  State<_FocusModeBody> createState() => _FocusModeBodyState();
}

class _FocusModeBodyState extends State<_FocusModeBody> {
  @override
  void initState() {
    super.initState();
    // Lock to portrait only
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]);
  }

  @override
  void dispose() {
    // Restore all orientations
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final cubit = context.read<FocusTimerCubit>();
        final state = cubit.state;

        if (state.status == TimerStatus.running ||
            state.status == TimerStatus.paused) {
          final shouldLeave = await _showExitConfirmation(context);
          if (shouldLeave == true) {
            await cubit.endSession();
            if (context.mounted) Navigator.of(context).pop();
          }
        } else {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            // Background Image
            Image.asset(
              'assets/images/focus_bg.jpg',
              fit: BoxFit.cover,
            ),

            // Dark Overlay Gradient
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.2),
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.6),
                  ],
                ),
              ),
            ),

            // Content
            SafeArea(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: BlocBuilder<FocusTimerCubit, FocusTimerState>(
                  builder: (context, state) {
                    return Column(
                      children: [
                        // --- Header ---
                        _buildHeader(context, state),
                        const SizedBox(height: 24),
                        // Task Pill
                        _buildTaskPill(context),
                        // --- Timer Section ---
                        Expanded(
                          child: _buildTimerSection(context, state),
                        ),
                        // --- Footer ---
                        _buildFooter(context, state),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Header ─────────────────────────────────────────────────

  Widget _buildHeader(BuildContext context, FocusTimerState state) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            GlassButton(
              onPressed: () async {
                final cubit = context.read<FocusTimerCubit>();
                if (state.status == TimerStatus.running ||
                    state.status == TimerStatus.paused) {
                  final shouldLeave =
                      await _showExitConfirmation(context);
                  if (shouldLeave == true) {
                    await cubit.endSession();
                    if (context.mounted) Navigator.of(context).pop();
                  }
                } else {
                  Navigator.of(context).pop();
                }
              },
              padding: const EdgeInsets.all(8),
              child: const Icon(Icons.arrow_back,
                  color: Colors.white, size: 24),
            ),
            const SizedBox(width: 16),
            // Spa / Fullscreen / Lock — placeholder (deferred features)
            GlassButton(
              onPressed: () {},
              padding: const EdgeInsets.all(8),
              child: const Icon(Icons.spa_outlined,
                  color: Colors.white, size: 24),
            ),
            const SizedBox(width: 8),
            GlassButton(
              onPressed: () async {
                // Unlock orientations for fullscreen clock
                await SystemChrome.setPreferredOrientations(
                    DeviceOrientation.values);
                if (!context.mounted) return;
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MultiBlocProvider(
                      providers: [
                        BlocProvider.value(
                            value: context.read<FocusTimerCubit>()),
                        BlocProvider.value(
                            value: context.read<MixerCubit>()),
                      ],
                      child: const FullscreenClockScreen(),
                    ),
                  ),
                );
                // Re-lock to portrait when returning
                SystemChrome.setPreferredOrientations([
                  DeviceOrientation.portraitUp,
                ]);
              },
              padding: const EdgeInsets.all(8),
              child: const Icon(Icons.fullscreen,
                  color: Colors.white, size: 24),
            ),
            const SizedBox(width: 8),
            GlassButton(
              onPressed: () {},
              padding: const EdgeInsets.all(8),
              child: const Icon(Icons.lock_outline,
                  color: Colors.white, size: 24),
            ),
          ],
        ),
        // Time Focused
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${state.formattedTotalFocused} Time focused',
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ],
        ),
      ],
    );
  }

  // ─── Task Pill ──────────────────────────────────────────────

  Widget _buildTaskPill(BuildContext context) {
    return GlassButton(
      onPressed: () => _showFinishEarlyDialog(context),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      borderRadius: 20,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.radio_button_unchecked,
              color: Colors.white, size: 16),
          const SizedBox(width: 8),
          Text(
            widget.task.title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // ─── Timer Section ──────────────────────────────────────────

  Widget _buildTimerSection(BuildContext context, FocusTimerState state) {
    final isBreak = state.phase != TimerPhase.focus;
    final isInitial = state.status == TimerStatus.initial;

    return LayoutBuilder(
      builder: (context, constraints) {
        // Constrain the timer ring to fit available height
        final maxRingSize = (constraints.maxHeight - 140).clamp(150.0, 300.0);
        final spacing = maxRingSize < 250 ? 24.0 : 64.0;

        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Focus / Break Toggle (hide when initial)
            if (!isInitial)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'FOCUS',
                    style: TextStyle(
                      color: isBreak
                          ? Colors.white.withValues(alpha: 0.5)
                          : Colors.white,
                      fontSize: 16,
                      fontWeight: isBreak ? FontWeight.w500 : FontWeight.bold,
                      letterSpacing: 1.5,
                      decoration: isBreak ? null : TextDecoration.underline,
                      decorationColor: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 32),
                  Text(
                    'BREAK',
                    style: TextStyle(
                      color: isBreak
                          ? Colors.white
                          : Colors.white.withValues(alpha: 0.5),
                      fontSize: 16,
                      fontWeight: isBreak ? FontWeight.bold : FontWeight.w500,
                      letterSpacing: 1.5,
                      decoration: isBreak ? TextDecoration.underline : null,
                      decorationColor:
                          isBreak ? const Color(0xFF80CBC4) : Colors.white,
                    ),
                  ),
                ],
              ),
            if (!isInitial) SizedBox(height: spacing < 40 ? 16 : 48),
            if (isInitial) const SizedBox(height: 24),

            // Timer Ring
            SizedBox(
              width: maxRingSize,
              height: maxRingSize,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CustomPaint(
                    size: Size(maxRingSize, maxRingSize),
                    painter: FocusTimerPainter(
                      progress: state.progress,
                      phase: state.phase,
                    ),
                  ),

                  // Inside the ring: scroll wheel (initial) or countdown (running)
                  if (isInitial)
                    _buildDurationPicker(context, state)
                  else
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          state.formattedTime,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: maxRingSize < 250 ? 48 : 64,
                            fontWeight: FontWeight.w200,
                            fontFamily: 'Inter',
                            letterSpacing: -2,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          state.phaseLabel,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontSize: maxRingSize < 250 ? 18 : 24,
                            fontWeight: FontWeight.w300,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),

                  // Three dots — skip to next phase (only when running/paused)
                  if (!isInitial && state.status != TimerStatus.finished)
                    Positioned(
                      right: 20,
                      child: IconButton(
                        icon: const Icon(Icons.more_horiz,
                            color: Colors.white54, size: 32),
                        onPressed: () =>
                            context.read<FocusTimerCubit>().skipPhase(),
                      ),
                    ),
                ],
              ),
            ),

            SizedBox(height: spacing),

            // Control Button
            _buildControlButton(context, state),
          ],
        );
      },
    );
  }

  // ─── Duration Picker (Scroll Wheel) ──────────────────────────

  Widget _buildDurationPicker(BuildContext context, FocusTimerState state) {
    // 1–120 minutes
    const minMinutes = 1;
    const maxMinutes = 120;
    const itemCount = maxMinutes - minMinutes + 1;
    final initialIndex = state.customFocusDurationMinutes - minMinutes;

    final controller = FixedExtentScrollController(initialItem: initialIndex);

    return SizedBox(
      width: 200,
      height: 220,
      child: ListWheelScrollView.useDelegate(
        controller: controller,
        itemExtent: 70,
        diameterRatio: 1.5,
        overAndUnderCenterOpacity: 0.3,
        physics: const FixedExtentScrollPhysics(),
        onSelectedItemChanged: (index) {
          final minutes = index + minMinutes;
          context.read<FocusTimerCubit>().setCustomDuration(minutes);
        },
        childDelegate: ListWheelChildBuilderDelegate(
          childCount: itemCount,
          builder: (context, index) {
            final minutes = index + minMinutes;
            final isSelected =
                minutes == state.customFocusDurationMinutes;
            final formatted =
                '${minutes.toString().padLeft(2, '0')}:00';

            return Center(
              child: Text(
                formatted,
                style: TextStyle(
                  color: isSelected
                      ? Colors.white
                      : Colors.white.withValues(
                          alpha: 0.3),
                  fontSize: isSelected ? 56 : 40,
                  fontWeight: FontWeight.w200,
                  fontFamily: 'Inter',
                  letterSpacing: -2,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildControlButton(BuildContext context, FocusTimerState state) {
    final cubit = context.read<FocusTimerCubit>();

    // Initial state — "Start to Focus" button
    if (state.status == TimerStatus.initial) {
      // Dynamic label based on phase
      final String buttonLabel;
      final Color iconColor;
      switch (state.phase) {
        case TimerPhase.focus:
          buttonLabel = 'Start to Focus';
          iconColor = Colors.green[400]!;
          break;
        case TimerPhase.shortBreak:
          buttonLabel = 'Start Break';
          iconColor = const Color(0xFF80CBC4);
          break;
        case TimerPhase.longBreak:
          buttonLabel = 'Start Long Break';
          iconColor = const Color(0xFF80CBC4);
          break;
      }

      return GlassButton(
        onPressed: () => cubit.startTimer(),
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
        borderRadius: 30,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.play_arrow_rounded, color: iconColor, size: 28),
            const SizedBox(width: 8),
            Text(
              buttonLabel,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      );
    }

    // Finished state — "DONE" button
    if (state.status == TimerStatus.finished) {
      return GlassButton(
        onPressed: () => Navigator.of(context).pop(),
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
        borderRadius: 30,
        child: const Text(
          'DONE',
          style: TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
      );
    }

    // Running / Paused — Pause / Resume button
    final isPaused = state.status == TimerStatus.paused;
    return GlassButton(
      onPressed: () {
        if (isPaused) {
          cubit.resumeTimer();
        } else {
          cubit.pauseTimer();
        }
      },
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
      borderRadius: 30,
      child: Text(
        isPaused ? 'RESUME' : 'PAUSE',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  // ─── Footer ─────────────────────────────────────────────────

  Widget _buildFooter(BuildContext context, FocusTimerState state) {
    final distractionCount = state.distractions.length;

    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        children: [
          const Text(
            '"One focused step every day creates extraordinary results."',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white60,
              fontStyle: FontStyle.italic,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Distraction Log button with badge
              Stack(
                clipBehavior: Clip.none,
                children: [
                  GlassButton(
                    onPressed: () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        barrierColor: Colors.black54,
                        constraints: BoxConstraints(
                          maxHeight:
                              MediaQuery.of(context).size.height * 0.55,
                        ),
                        builder: (_) => BlocProvider.value(
                          value: context.read<FocusTimerCubit>(),
                          child: const DistractionParkingLotSheet(),
                        ),
                      );
                    },
                    padding: const EdgeInsets.all(12),
                    borderRadius: 50,
                    child: const Icon(Icons.sticky_note_2_outlined,
                        color: Colors.white, size: 20),
                  ),
                  // Badge
                  if (distractionCount > 0)
                    Positioned(
                      top: -4,
                      right: -4,
                      child: Container(
                        width: 18,
                        height: 18,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFF7F50),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFFF7F50)
                                  .withValues(alpha: 0.4),
                              blurRadius: 4,
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            '$distractionCount',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              height: 1,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),

              // Session counter
              GlassButton(
                onPressed: () {},
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                borderRadius: 24,
                child: Text(
                  'Session ${state.currentSession} of ${state.totalSessions}',
                  style: const TextStyle(color: Colors.white),
                ),
              ),

              // Mixer button
              GlassButton(
                onPressed: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    barrierColor: Colors.black54,
                    constraints: BoxConstraints(
                      maxHeight:
                          MediaQuery.of(context).size.height * 0.65,
                    ),
                    builder: (_) => BlocProvider.value(
                      value: context.read<MixerCubit>(),
                      child: const MixerBottomSheet(),
                    ),
                  );
                },
                padding: const EdgeInsets.all(12),
                borderRadius: 50,
                child: const Icon(Icons.tune,
                    color: Colors.white, size: 20),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ─── Dialogs ────────────────────────────────────────────────

  Future<bool?> _showExitConfirmation(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('End Session?'),
        content: const Text(
          'Your current focus session will be saved with the time spent so far. Are you sure you want to leave?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text('Stay',
                style: TextStyle(color: Colors.grey[600])),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Leave',
                style: TextStyle(
                    color: Colors.redAccent,
                    fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  void _showFinishEarlyDialog(BuildContext context) {
    final cubit = context.read<FocusTimerCubit>();
    final state = cubit.state;

    // Only show for running/paused focus phases
    if (state.phase != TimerPhase.focus ||
        (state.status != TimerStatus.running &&
            state.status != TimerStatus.paused)) {
      return;
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Finish Early?'),
        content: Text(
          'Mark "${widget.task.title}" as completed? Your focus time so far will be recorded.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('Cancel',
                style: TextStyle(color: Colors.grey[600])),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              cubit.finishTaskEarly();
            },
            child: const Text('Finish',
                style: TextStyle(
                    color: Color(0xFF4CAF50),
                    fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}
