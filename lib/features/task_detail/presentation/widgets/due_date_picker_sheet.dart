import 'package:flutter/material.dart';
import 'package:focus_flow_flutter/core/theme/app_palette.dart';

/// Bottom sheet that lets the user pick a due date via quick shortcuts
/// (Today / Tomorrow / Next 7 Days) and a full month calendar grid.
///
/// Returns a [DateTime] on save, or null on cancel.
class DueDatePickerSheet extends StatefulWidget {
  final DateTime? initialDate;

  const DueDatePickerSheet({super.key, this.initialDate});

  /// Convenience method to show the sheet modally.
  static Future<DateTime?> show(BuildContext context, {DateTime? initialDate}) {
    return showModalBottomSheet<DateTime>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DueDatePickerSheet(initialDate: initialDate),
    );
  }

  @override
  State<DueDatePickerSheet> createState() => _DueDatePickerSheetState();
}

class _DueDatePickerSheetState extends State<DueDatePickerSheet> {
  late DateTime _selectedDate;
  late DateTime _displayedMonth; // 1st of the month being shown

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.initialDate ?? DateTime.now();
    _displayedMonth = DateTime(_selectedDate.year, _selectedDate.month, 1);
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
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    setState(() {
      _selectedDate = DateTime(tomorrow.year, tomorrow.month, tomorrow.day);
      _displayedMonth = DateTime(tomorrow.year, tomorrow.month, 1);
    });
  }

  void _selectNext7Days() {
    final next7 = DateTime.now().add(const Duration(days: 7));
    setState(() {
      _selectedDate = DateTime(next7.year, next7.month, next7.day);
      _displayedMonth = DateTime(next7.year, next7.month, 1);
    });
  }

  // ─── Month navigation ─────────────────────────────────────────
  void _prevMonth() {
    setState(() {
      _displayedMonth = DateTime(
        _displayedMonth.year,
        _displayedMonth.month - 1,
        1,
      );
    });
  }

  void _nextMonth() {
    setState(() {
      _displayedMonth = DateTime(
        _displayedMonth.year,
        _displayedMonth.month + 1,
        1,
      );
    });
  }

  // ─── Helpers ──────────────────────────────────────────────────
  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  String get _selectedDateLabel {
    const weekdays = [
      'Monday', 'Tuesday', 'Wednesday', 'Thursday',
      'Friday', 'Saturday', 'Sunday'
    ];
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${weekdays[_selectedDate.weekday - 1]}, ${months[_selectedDate.month - 1]} ${_selectedDate.day}';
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
              const SizedBox(height: 16),

              // ── Title & selected date ──
              Text(
                'Select Due Date',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppPalette.textMain,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _selectedDateLabel,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey[500],
                ),
              ),
              const SizedBox(height: 24),

              // ── Quick action buttons ──
              _buildQuickActions(),
              const SizedBox(height: 28),

              // ── Month navigation ──
              _buildMonthNav(),
              const SizedBox(height: 16),

              // ── Calendar grid ──
              _buildCalendarGrid(),
              const SizedBox(height: 24),

              // ── Cancel / Save ──
              _buildBottomButtons(),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Quick action shortcuts ─────────────────────────────────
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

  // ─── Month nav row ─────────────────────────────────────────
  Widget _buildMonthNav() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: _prevMonth,
            child: const Icon(
              Icons.chevron_left_rounded,
              color: AppPalette.primary,
              size: 28,
            ),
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
            child: const Icon(
              Icons.chevron_right_rounded,
              color: AppPalette.primary,
              size: 28,
            ),
          ),
        ],
      ),
    );
  }

  // ─── Full calendar grid ─────────────────────────────────────
  Widget _buildCalendarGrid() {
    final today = DateTime.now();
    final year = _displayedMonth.year;
    final month = _displayedMonth.month;

    // First day of month & days in month
    final firstDay = DateTime(year, month, 1);
    final daysInMonth = DateTime(year, month + 1, 0).day;

    // Monday = 1, Sunday = 7 → offset for leading empty cells
    // We start the grid on Monday
    final startWeekday = firstDay.weekday; // 1 = Mon, 7 = Sun
    final leadingBlanks = startWeekday - 1;

    // Previous month days (grey)
    final prevMonthLastDay = DateTime(year, month, 0).day;

    // Build cells
    final cells = <Widget>[];

    // Day-of-week headers
    const dayHeaders = ['MO', 'TU', 'WE', 'TH', 'FR', 'SA', 'SU'];
    for (final dh in dayHeaders) {
      cells.add(
        Center(
          child: Text(
            dh,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: Colors.grey[400],
              letterSpacing: 0.5,
            ),
          ),
        ),
      );
    }

    // Previous month trailing days (greyed out)
    for (int i = leadingBlanks - 1; i >= 0; i--) {
      final day = prevMonthLastDay - i;
      cells.add(
        Center(
          child: Text(
            '$day',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Colors.grey[300],
            ),
          ),
        ),
      );
    }

    // Current month days
    for (int d = 1; d <= daysInMonth; d++) {
      final date = DateTime(year, month, d);
      final isSelected = _isSameDay(date, _selectedDate);
      final isToday = _isSameDay(date, today);

      cells.add(
        GestureDetector(
          onTap: () => setState(() => _selectedDate = date),
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? AppPalette.primary : Colors.transparent,
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: AppPalette.primary.withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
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
        ),
      );
    }

    // Trailing days from next month
    final totalCells = cells.length; // headers + days
    final remainder = (totalCells - 7) % 7; // exclude header row
    if (remainder > 0) {
      final trailingCount = 7 - remainder;
      for (int i = 1; i <= trailingCount; i++) {
        cells.add(
          Center(
            child: Text(
              '$i',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Colors.grey[300],
              ),
            ),
          ),
        );
      }
    }

    return GridView.count(
      crossAxisCount: 7,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 6,
      crossAxisSpacing: 0,
      children: cells,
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
            onTap: () => Navigator.of(context).pop(_selectedDate),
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

// ─── Quick action circular button ────────────────────────────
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
