import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:focus_flow_flutter/core/theme/app_palette.dart';

/// Bottom sheet that lets the user pick the number of pomodoro sessions
/// and the duration per session via iOS-style scroll-wheel pickers.
///
/// Returns a [PomodoroConfig] on save, or null on cancel.
class PomodoroConfigSheet extends StatefulWidget {
  final int initialSessions;
  final int initialDurationMinutes;

  const PomodoroConfigSheet({
    super.key,
    this.initialSessions = 4,
    this.initialDurationMinutes = 25,
  });

  /// Convenience method to show the sheet modally.
  static Future<PomodoroConfig?> show(
    BuildContext context, {
    int initialSessions = 4,
    int initialDurationMinutes = 25,
  }) {
    return showModalBottomSheet<PomodoroConfig>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => PomodoroConfigSheet(
        initialSessions: initialSessions,
        initialDurationMinutes: initialDurationMinutes,
      ),
    );
  }

  @override
  State<PomodoroConfigSheet> createState() => _PomodoroConfigSheetState();
}

class _PomodoroConfigSheetState extends State<PomodoroConfigSheet> {
  // Sessions: 1 – 10
  static const _sessionValues = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10];
  // Duration in minutes: 15, 20, 25, 30, 35, 40, 45
  static const _durationValues = [15, 20, 25, 30, 35, 40, 45];

  late FixedExtentScrollController _sessionsController;
  late FixedExtentScrollController _durationController;

  late int _selectedSessions;
  late int _selectedDuration;

  @override
  void initState() {
    super.initState();
    _selectedSessions = widget.initialSessions;
    _selectedDuration = widget.initialDurationMinutes;

    final sessionIdx = _sessionValues.indexOf(_selectedSessions).clamp(0, _sessionValues.length - 1);
    final durationIdx = _durationValues.indexOf(_selectedDuration).clamp(0, _durationValues.length - 1);

    _sessionsController = FixedExtentScrollController(initialItem: sessionIdx);
    _durationController = FixedExtentScrollController(initialItem: durationIdx);
  }

  @override
  void dispose() {
    _sessionsController.dispose();
    _durationController.dispose();
    super.dispose();
  }

  String get _estimatedTimeLabel {
    final totalMinutes = _selectedSessions * _selectedDuration;
    final hours = totalMinutes ~/ 60;
    final mins = totalMinutes % 60;
    String time = '';
    if (hours > 0) time += '${hours}h';
    if (mins > 0) time += ' ${mins}m';
    return '$_selectedSessions sessions x ${_selectedDuration}m = ${time.trim()}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppPalette.cardLight,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 20,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              // ── Drag handle ──
              Container(
                width: 48,
                height: 5,
                decoration: BoxDecoration(
                  color: const Color(0xFFE2E8F0),
                  borderRadius: BorderRadius.circular(100),
                ),
              ),
              const SizedBox(height: 24),

              // ── Title ──
              const Text(
                'Configure Pomodoro',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppPalette.textMain,
                ),
              ),
              const SizedBox(height: 8),

              // ── Estimated total time ──
              Text(
                'Estimated total time: $_estimatedTimeLabel',
                style: const TextStyle(
                  fontSize: 13,
                  color: AppPalette.textSub,
                ),
              ),
              const SizedBox(height: 28),

              // ── Wheel pickers ──
              SizedBox(
                height: 200,
                child: Row(
                  children: [
                    // Sessions picker
                    Expanded(
                      child: _buildWheelColumn(
                        label: 'ESTIMATED SESSIONS',
                        values: _sessionValues,
                        controller: _sessionsController,
                        formatter: (v) => '$v',
                        onChanged: (idx) {
                          setState(() => _selectedSessions = _sessionValues[idx]);
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Duration picker
                    Expanded(
                      child: _buildWheelColumn(
                        label: 'DURATION PER SESSION',
                        values: _durationValues,
                        controller: _durationController,
                        formatter: (v) => '${v}m',
                        onChanged: (idx) {
                          setState(() => _selectedDuration = _durationValues[idx]);
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // ── Save button ──
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop(PomodoroConfig(
                      sessions: _selectedSessions,
                      durationMinutes: _selectedDuration,
                    ));
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppPalette.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shadowColor: AppPalette.primary.withValues(alpha: 0.25),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  child: const Text('Save'),
                ),
              ),
              const SizedBox(height: 8),

              // ── Cancel button ──
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(
                  'Cancel',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey[500],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWheelColumn({
    required String label,
    required List<int> values,
    required FixedExtentScrollController controller,
    required String Function(int) formatter,
    required ValueChanged<int> onChanged,
  }) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: AppPalette.textSub,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: Stack(
            children: [
              // Selected-item highlight
              Center(
                child: Container(
                  height: 46,
                  decoration: BoxDecoration(
                    color: AppPalette.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: AppPalette.primary.withValues(alpha: 0.15),
                    ),
                  ),
                ),
              ),
              // Wheel
              CupertinoPicker(
                scrollController: controller,
                itemExtent: 46,
                diameterRatio: 1.2,
                useMagnifier: true,
                magnification: 1.1,
                squeeze: 1.0,
                selectionOverlay: const SizedBox.shrink(), // we draw our own
                onSelectedItemChanged: onChanged,
                children: values.map((v) {
                  return Center(
                    child: Text(
                      formatter(v),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: AppPalette.textMain,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Data class returned from [PomodoroConfigSheet] on save.
class PomodoroConfig {
  final int sessions;
  final int durationMinutes;

  const PomodoroConfig({
    required this.sessions,
    required this.durationMinutes,
  });

  int get totalMinutes => sessions * durationMinutes;
}
