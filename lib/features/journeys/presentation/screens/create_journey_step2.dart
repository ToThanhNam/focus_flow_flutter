import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:focus_flow_flutter/core/theme/app_palette.dart';
import 'package:focus_flow_flutter/features/journeys/domain/entities/create_journey_data.dart';
import 'package:focus_flow_flutter/features/journeys/presentation/widgets/journey_step_scaffold.dart';
import 'package:focus_flow_flutter/features/journeys/presentation/screens/create_journey_step3.dart';

/// Step 2: Define Path — calendar + add tasks per day with recurrence.
class CreateJourneyStep2 extends StatefulWidget {
  final CreateJourneyData data;
  const CreateJourneyStep2({super.key, required this.data});

  @override
  State<CreateJourneyStep2> createState() => _CreateJourneyStep2State();
}

class _CreateJourneyStep2State extends State<CreateJourneyStep2> {
  late DateTime _displayedMonth;
  late DateTime _selectedDay;
  final _taskController = TextEditingController();
  String? _pendingRecurrence;
  int? _pendingDrops;

  @override
  void initState() {
    super.initState();
    _displayedMonth = widget.data.startDate ?? DateTime.now();
    _selectedDay = widget.data.startDate ?? DateTime.now();
  }

  @override
  void dispose() {
    _taskController.dispose();
    super.dispose();
  }

  List<JourneyTask> get _tasksForDay {
    return widget.data.tasks
        .where((t) =>
            t.date.year == _selectedDay.year &&
            t.date.month == _selectedDay.month &&
            t.date.day == _selectedDay.day)
        .toList();
  }

  void _prevMonth() {
    setState(() {
      _displayedMonth = DateTime(
        _displayedMonth.year,
        _displayedMonth.month - 1,
      );
    });
  }

  void _nextMonth() {
    setState(() {
      _displayedMonth = DateTime(
        _displayedMonth.year,
        _displayedMonth.month + 1,
      );
    });
  }

  void _selectDay(DateTime day) {
    setState(() => _selectedDay = day);
  }

  Future<void> _pickRecurrence() async {
    final options = ['Daily', 'Weekdays', 'Mon/Wed/Fri', 'Tue/Thu', 'Weekly'];
    final result = await showModalBottomSheet<String>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Recurrence',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              ...options.map((opt) => ListTile(
                    title: Text(opt, style: GoogleFonts.inter()),
                    trailing: _pendingRecurrence == opt
                        ? Icon(Icons.check, color: AppPalette.primary)
                        : null,
                    onTap: () => Navigator.pop(context, opt),
                  )),
              ListTile(
                title: Text('No recurrence',
                    style: GoogleFonts.inter(color: const Color(0xFF94A3B8))),
                onTap: () => Navigator.pop(context, null),
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
    if (mounted) {
      setState(() => _pendingRecurrence = result);
    }
  }

  Future<void> _pickDrops() async {
    final result = await showModalBottomSheet<int>(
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
              Text(
                'Focus Drops',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Each drop = 25 min focus session',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: const Color(0xFF94A3B8),
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: List.generate(6, (i) {
                  final drops = i + 1;
                  final isSelected = drops == _pendingDrops;
                  return GestureDetector(
                    onTap: () => Navigator.pop(ctx, drops),
                    child: Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppPalette.primary.withOpacity(0.1)
                            : const Color(0xFFF1F5F9),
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
                            color: isSelected
                                ? AppPalette.primary
                                : const Color(0xFF94A3B8),
                          ),
                          Text(
                            '$drops',
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: isSelected
                                  ? AppPalette.primary
                                  : const Color(0xFF64748B),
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
    if (result != null && mounted) {
      setState(() => _pendingDrops = result);
    }
  }

  void _addTask() {
    final name = _taskController.text.trim();
    if (name.isEmpty) return;

    setState(() {
      widget.data.tasks.add(JourneyTask(
        name: name,
        date: _selectedDay,
        recurrence: _pendingRecurrence,
        drops: _pendingDrops,
      ));
      _taskController.clear();
      _pendingRecurrence = null;
      _pendingDrops = null;
    });
  }

  void _goNext() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CreateJourneyStep3(data: widget.data),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return JourneyStepScaffold(
      currentStep: 2,
      title: 'Define Your Path',
      subtitle: 'Schedule your daily intentions for this journey.',
      nextLabel: 'Next: Choose Color',
      onNext: _goNext,
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            _buildCalendar(),
            const SizedBox(height: 20),
            _buildTaskInput(),
            const SizedBox(height: 16),
            ..._tasksForDay.map(_buildTaskRow),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // Calendar
  // ═══════════════════════════════════════════════════════════
  Widget _buildCalendar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1F5F9)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Month nav
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: _prevMonth,
                icon: const Icon(Icons.chevron_left, color: Color(0xFF64748B)),
              ),
              Text(
                DateFormat('MMMM yyyy').format(_displayedMonth),
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF0F172A),
                ),
              ),
              IconButton(
                onPressed: _nextMonth,
                icon: const Icon(Icons.chevron_right, color: Color(0xFF64748B)),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Day of week headers
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: ['S', 'M', 'T', 'W', 'T', 'F', 'S']
                .map((d) => SizedBox(
                      width: 36,
                      child: Center(
                        child: Text(
                          d,
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF94A3B8),
                          ),
                        ),
                      ),
                    ))
                .toList(),
          ),
          const SizedBox(height: 4),

          // Days grid
          _buildDaysGrid(),
        ],
      ),
    );
  }

  Widget _buildDaysGrid() {
    final year = _displayedMonth.year;
    final month = _displayedMonth.month;
    final firstDay = DateTime(year, month, 1);
    final daysInMonth = DateTime(year, month + 1, 0).day;
    final startWeekday = firstDay.weekday % 7; // 0 = Sun

    final cells = <Widget>[];

    // Leading empty cells
    for (int i = 0; i < startWeekday; i++) {
      final prevMonth = DateTime(year, month, 0);
      final day = prevMonth.day - startWeekday + i + 1;
      cells.add(_buildDayCell(day, isOutside: true));
    }

    // Days of month
    for (int d = 1; d <= daysInMonth; d++) {
      final date = DateTime(year, month, d);
      final isSelected = date.year == _selectedDay.year &&
          date.month == _selectedDay.month &&
          date.day == _selectedDay.day;
      final taskCount = widget.data.tasks
          .where((t) =>
              t.date.year == date.year &&
              t.date.month == date.month &&
              t.date.day == date.day)
          .length;

      // Check if date is within start–target range
      final startDate = widget.data.startDate;
      final targetDate = widget.data.targetDate;
      bool isInRange = true;
      if (startDate != null && targetDate != null) {
        final dayOnly = DateTime(date.year, date.month, date.day);
        final s = DateTime(startDate.year, startDate.month, startDate.day);
        final t = DateTime(targetDate.year, targetDate.month, targetDate.day);
        isInRange = !dayOnly.isBefore(s) && !dayOnly.isAfter(t);
      }

      cells.add(_buildDayCell(
        d,
        isSelected: isSelected,
        taskCount: taskCount,
        isDisabled: !isInRange,
        onTap: isInRange ? () => _selectDay(date) : null,
      ));
    }

    // Trailing cells
    final remaining = 7 - (cells.length % 7);
    if (remaining < 7) {
      for (int i = 1; i <= remaining; i++) {
        cells.add(_buildDayCell(i, isOutside: true));
      }
    }

    // Build rows
    final rows = <Widget>[];
    for (int i = 0; i < cells.length; i += 7) {
      rows.add(Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: cells.sublist(i, i + 7),
      ));
    }

    return Column(children: rows);
  }

  Widget _buildDayCell(
    int day, {
    bool isOutside = false,
    bool isSelected = false,
    int taskCount = 0,
    bool isDisabled = false,
    VoidCallback? onTap,
  }) {
    final dotCount = taskCount.clamp(0, 3);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isSelected
              ? AppPalette.primary
              : (isDisabled || isOutside)
                  ? Colors.transparent
                  : AppPalette.primary.withOpacity(0.06),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$day',
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color: isOutside || isDisabled
                    ? const Color(0xFFCBD5E1)
                    : isSelected
                        ? Colors.white
                        : const Color(0xFF334155),
              ),
            ),
            if (dotCount > 0 && !isSelected)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(dotCount, (_) {
                  return Container(
                    width: 4,
                    height: 4,
                    margin: const EdgeInsets.symmetric(horizontal: 1),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppPalette.primary,
                    ),
                  );
                }),
              ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // Task input — dashed border, matching daily task screen
  // ═══════════════════════════════════════════════════════════
  Widget _buildTaskInput() {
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
                controller: _taskController,
                autofocus: false,
                onSubmitted: (_) => _addTask(),
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: const Color(0xFF0F172A),
                ),
                decoration: InputDecoration(
                  hintText: '+ Add a task, press Enter to save',
                  hintStyle: GoogleFonts.inter(
                    fontSize: 13,
                    color: const Color(0xFF94A3B8),
                  ),
                  border: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  contentPadding: const EdgeInsets.only(left: 16),
                ),
              ),
            ),
            // Drops icon with multiplier
            GestureDetector(
              onTap: _pickDrops,
              child: Padding(
                padding: const EdgeInsets.only(right: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.schedule,
                        color: _pendingDrops != null
                            ? AppPalette.primary
                            : const Color(0xFF94A3B8),
                        size: 18),
                    if (_pendingDrops != null && _pendingDrops! > 1)
                      Padding(
                        padding: const EdgeInsets.only(left: 2),
                        child: Text(
                          '${_pendingDrops}x',
                          style: GoogleFonts.inter(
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
            // Recurrence icon
            GestureDetector(
              onTap: _pickRecurrence,
              child: Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Icon(
                  Icons.repeat,
                  color: _pendingRecurrence != null
                      ? AppPalette.primary
                      : const Color(0xFF94A3B8),
                  size: 18,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTaskRow(JourneyTask task) {
    final dropsText =
        task.drops != null && task.drops! > 0 ? '${task.drops! * 25}m est.' : '';
    final recurrenceText = task.recurrence ?? '';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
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
          // Circle checkbox
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: const Color(0xFFCBD5E1),
                width: 2,
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Task info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Badges row
                if (recurrenceText.isNotEmpty || dropsText.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      children: [
                        if (recurrenceText.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            margin: const EdgeInsets.only(right: 6),
                            decoration: BoxDecoration(
                              color: AppPalette.primary.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              recurrenceText,
                              style: GoogleFonts.inter(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: AppPalette.primary,
                              ),
                            ),
                          ),
                        if (dropsText.isNotEmpty)
                          Text(
                            dropsText,
                            style: GoogleFonts.inter(
                              fontSize: 11,
                              color: const Color(0xFF94A3B8),
                            ),
                          ),
                      ],
                    ),
                  ),
                Text(
                  task.name,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF0F172A),
                  ),
                ),
              ],
            ),
          ),
          // Play button
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AppPalette.primary.withOpacity(0.3),
                width: 1.5,
              ),
            ),
            child: Icon(Icons.play_arrow,
                size: 18, color: AppPalette.primary),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
// Dashed border painter — same as daily task screen
// ═══════════════════════════════════════════════════════════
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
