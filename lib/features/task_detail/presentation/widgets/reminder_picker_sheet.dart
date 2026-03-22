import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:focus_flow_flutter/core/theme/app_palette.dart';

/// Bottom sheet that lets the user pick a reminder date + time via quick
/// shortcuts (Today / Tomorrow / Next 7 Days), a month calendar grid,
/// and an hour:minute scroll-wheel time picker.
///
/// Returns a [DateTime] (date + time) on save, or null on cancel.
class ReminderPickerSheet extends StatefulWidget {
  final DateTime? initialDateTime;

  const ReminderPickerSheet({super.key, this.initialDateTime});

  /// Convenience method to show the sheet modally.
  static Future<DateTime?> show(
    BuildContext context, {
    DateTime? initialDateTime,
  }) {
    return showModalBottomSheet<DateTime>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ReminderPickerSheet(initialDateTime: initialDateTime),
    );
  }

  @override
  State<ReminderPickerSheet> createState() => _ReminderPickerSheetState();
}

class _ReminderPickerSheetState extends State<ReminderPickerSheet> {
  late DateTime _selectedDate;
  late int _selectedHour;
  late int _selectedMinute;
  late DateTime _displayedMonth;

  late FixedExtentScrollController _hourController;
  late FixedExtentScrollController _minuteController;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialDateTime ?? DateTime.now();
    _selectedDate = DateTime(initial.year, initial.month, initial.day);
    _selectedHour = initial.hour;
    _selectedMinute = initial.minute;
    _displayedMonth = DateTime(initial.year, initial.month, 1);

    _hourController = FixedExtentScrollController(initialItem: _selectedHour);
    _minuteController =
        FixedExtentScrollController(initialItem: _selectedMinute);
  }

  @override
  void dispose() {
    _hourController.dispose();
    _minuteController.dispose();
    super.dispose();
  }

  // ─── Quick shortcuts ──────────────────────────────────────────
  void _selectToday() {
    final now = DateTime.now();
    setState(() {
      _selectedDate = DateTime(now.year, now.month, now.day);
      _displayedMonth = DateTime(now.year, now.month, 1);
    });
  }

  void _selectTomorrow() {
    final t = DateTime.now().add(const Duration(days: 1));
    setState(() {
      _selectedDate = DateTime(t.year, t.month, t.day);
      _displayedMonth = DateTime(t.year, t.month, 1);
    });
  }

  void _selectNext7Days() {
    final t = DateTime.now().add(const Duration(days: 7));
    setState(() {
      _selectedDate = DateTime(t.year, t.month, t.day);
      _displayedMonth = DateTime(t.year, t.month, 1);
    });
  }

  // ─── Month nav ────────────────────────────────────────────────
  void _prevMonth() => setState(() {
        _displayedMonth = DateTime(
          _displayedMonth.year,
          _displayedMonth.month - 1,
          1,
        );
      });

  void _nextMonth() => setState(() {
        _displayedMonth = DateTime(
          _displayedMonth.year,
          _displayedMonth.month + 1,
          1,
        );
      });

  // ─── Helpers ──────────────────────────────────────────────────
  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  String get _selectedDateTimeLabel {
    const weekdays = [
      'Monday', 'Tuesday', 'Wednesday', 'Thursday',
      'Friday', 'Saturday', 'Sunday'
    ];
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final h = _selectedHour;
    final m = _selectedMinute;
    final isPM = h >= 12;
    final displayH = h == 0 ? 12 : (h > 12 ? h - 12 : h);
    final amPm = isPM ? 'PM' : 'AM';
    return '${weekdays[_selectedDate.weekday - 1]}, '
        '${months[_selectedDate.month - 1]} ${_selectedDate.day}, '
        '$displayH:${m.toString().padLeft(2, '0')} $amPm';
  }

  String get _monthYearLabel {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return '${months[_displayedMonth.month - 1]} ${_displayedMonth.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 20, offset: Offset(0, -4)),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 16),
              // ── Title ──
              const Text(
                'Reminder',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppPalette.textMain,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _selectedDateTimeLabel,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey[500],
                ),
              ),
              const SizedBox(height: 20),

              // ── Quick action buttons ──
              _buildQuickActions(),
              const SizedBox(height: 20),

              // ── Month nav ──
              _buildMonthNav(),
              const SizedBox(height: 12),

              // ── Calendar grid ──
              _buildCalendarGrid(),
              const SizedBox(height: 12),

              // ── Time picker ──
              _buildTimePicker(),
              const SizedBox(height: 20),

              // ── Cancel / Save ──
              _buildBottomButtons(),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Quick actions ──────────────────────────────────────────
  Widget _buildQuickActions() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _QuickActionButton(
          icon: Icons.wb_sunny_rounded,
          label: 'Today',
          color: AppPalette.primary,
          onTap: _selectToday,
        ),
        _QuickActionButton(
          icon: Icons.bedtime_rounded,
          label: 'Tomorrow',
          color: Colors.orange,
          onTap: _selectTomorrow,
        ),
        _QuickActionButton(
          icon: Icons.calendar_view_week_rounded,
          label: 'Next 7 Days',
          color: Colors.blue,
          onTap: _selectNext7Days,
        ),
      ],
    );
  }

  // ─── Month navigation ─────────────────────────────────────
  Widget _buildMonthNav() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: _prevMonth,
            child: const Icon(Icons.chevron_left_rounded,
                color: AppPalette.primary, size: 28),
          ),
          Text(
            _monthYearLabel,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppPalette.textMain,
            ),
          ),
          GestureDetector(
            onTap: _nextMonth,
            child: const Icon(Icons.chevron_right_rounded,
                color: AppPalette.primary, size: 28),
          ),
        ],
      ),
    );
  }

  // ─── Calendar grid ─────────────────────────────────────────
  Widget _buildCalendarGrid() {
    final today = DateTime.now();
    final year = _displayedMonth.year;
    final month = _displayedMonth.month;
    final firstDay = DateTime(year, month, 1);
    final daysInMonth = DateTime(year, month + 1, 0).day;
    final startWeekday = firstDay.weekday;
    final leadingBlanks = startWeekday - 1;
    final prevMonthLastDay = DateTime(year, month, 0).day;

    final cells = <Widget>[];

    // Headers
    const dayHeaders = ['MO', 'TU', 'WE', 'TH', 'FR', 'SA', 'SU'];
    for (final dh in dayHeaders) {
      cells.add(Center(
        child: Text(dh,
            style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: Colors.grey[400],
                letterSpacing: 0.5)),
      ));
    }

    // Previous month trailing
    for (int i = leadingBlanks - 1; i >= 0; i--) {
      cells.add(Center(
        child: Text('${prevMonthLastDay - i}',
            style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Colors.grey[300])),
      ));
    }

    // Current month
    for (int d = 1; d <= daysInMonth; d++) {
      final date = DateTime(year, month, d);
      final isSelected = _isSameDay(date, _selectedDate);
      final isToday = _isSameDay(date, today);

      cells.add(GestureDetector(
        onTap: () => setState(() => _selectedDate = date),
        child: Center(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isSelected ? AppPalette.primary : Colors.transparent,
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                          color: AppPalette.primary.withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2))
                    ]
                  : null,
            ),
            child: Center(
              child: Text(
                '$d',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight:
                      isSelected || isToday ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected
                      ? Colors.white
                      : isToday
                          ? AppPalette.primary
                          : const Color(0xFF334155),
                ),
              ),
            ),
          ),
        ),
      ));
    }

    // Trailing next month
    final totalCells = cells.length;
    final remainder = (totalCells - 7) % 7;
    if (remainder > 0) {
      for (int i = 1; i <= 7 - remainder; i++) {
        cells.add(Center(
          child: Text('$i',
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey[300])),
        ));
      }
    }

    return GridView.count(
      crossAxisCount: 7,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 4,
      crossAxisSpacing: 0,
      children: cells,
    );
  }

  // ─── Time picker (hour : minute) ───────────────────────────
  Widget _buildTimePicker() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: Colors.grey.shade100, width: 1),
        ),
      ),
      child: Row(
        children: [
          const Text(
            'Time',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppPalette.textMain,
            ),
          ),
          const Spacer(),
          // Hour:Minute wheels
          Container(
            width: 180,
            height: 120,
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                // Hour picker
                Expanded(
                  child: _buildTimeWheel(
                    itemCount: 24,
                    controller: _hourController,
                    selectedValue: _selectedHour,
                    formatter: (i) => i.toString().padLeft(2, '0'),
                    onChanged: (i) => setState(() => _selectedHour = i),
                  ),
                ),
                // Colon separator
                const Text(
                  ':',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppPalette.textSub,
                  ),
                ),
                // Minute picker
                Expanded(
                  child: _buildTimeWheel(
                    itemCount: 60,
                    controller: _minuteController,
                    selectedValue: _selectedMinute,
                    formatter: (i) => i.toString().padLeft(2, '0'),
                    onChanged: (i) => setState(() => _selectedMinute = i),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeWheel({
    required int itemCount,
    required FixedExtentScrollController controller,
    required int selectedValue,
    required String Function(int) formatter,
    required ValueChanged<int> onChanged,
  }) {
    return ShaderMask(
      shaderCallback: (bounds) {
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            Colors.black,
            Colors.black,
            Colors.transparent,
          ],
          stops: [0.0, 0.25, 0.75, 1.0],
        ).createShader(bounds);
      },
      blendMode: BlendMode.dstIn,
      child: Stack(
        children: [
          // Selection highlight bar
          Center(
            child: Container(
              height: 34,
              decoration: BoxDecoration(
                border: Border.symmetric(
                  horizontal: BorderSide(
                    color: Colors.grey.shade300,
                    width: 0.5,
                  ),
                ),
              ),
            ),
          ),
          CupertinoPicker(
            scrollController: controller,
            itemExtent: 34,
            diameterRatio: 1.2,
            useMagnifier: true,
            magnification: 1.05,
            squeeze: 1.0,
            selectionOverlay: const SizedBox.shrink(),
            onSelectedItemChanged: onChanged,
            children: List.generate(itemCount, (i) {
              final isSelected = i == selectedValue;
              return Center(
                child: Text(
                  formatter(i),
                  style: TextStyle(
                    fontSize: isSelected ? 18 : 16,
                    fontWeight:
                        isSelected ? FontWeight.w700 : FontWeight.w400,
                    color: isSelected
                        ? AppPalette.primary
                        : Colors.grey[400],
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  // ─── Bottom buttons ─────────────────────────────────────────
  Widget _buildBottomButtons() {
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              height: 50,
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: Text(
                  'Cancel',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[600],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: GestureDetector(
            onTap: () {
              final result = DateTime(
                _selectedDate.year,
                _selectedDate.month,
                _selectedDate.day,
                _selectedHour,
                _selectedMinute,
              );
              Navigator.of(context).pop(result);
            },
            child: Container(
              height: 50,
              decoration: BoxDecoration(
                color: AppPalette.primary,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppPalette.primary.withValues(alpha: 0.25),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Center(
                child: Text(
                  'Save',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ─── Quick action button (reused from due date picker pattern) ──
class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.25),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppPalette.textMain,
            ),
          ),
        ],
      ),
    );
  }
}
