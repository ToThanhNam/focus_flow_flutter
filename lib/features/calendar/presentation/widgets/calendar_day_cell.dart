import 'package:flutter/material.dart';
import 'package:focus_flow_flutter/core/theme/app_palette.dart';

/// The visual state of a calendar day cell.
enum CalendarDayState {
  /// Day from previous or next month (gray text, no bg)
  otherMonth,

  /// Day with completed tasks (light green bg + check)
  completed,

  /// Day in an active streak (solid green bg + white check + connectors)
  streak,

  /// Today's date (dark green bg + "Today" label + pulse icon)
  today,

  /// Day with no completed tasks (dashed border)
  missed,

  /// Future day (white card bg)
  future,
}

class CalendarDayCell extends StatelessWidget {
  final int day;
  final CalendarDayState state;

  /// Whether to draw a horizontal connector on the left (streak continuation)
  final bool connectLeft;

  /// Whether to draw a horizontal connector on the right (streak continuation)
  final bool connectRight;

  /// Called when the day is tapped (e.g., to open daily performance)
  final VoidCallback? onTap;

  const CalendarDayCell({
    super.key,
    required this.day,
    required this.state,
    this.connectLeft = false,
    this.connectRight = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        height: state == CalendarDayState.today ? 60 : 56,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Left connector
            if (connectLeft)
              Positioned(
                left: -6,
                top: 0,
                bottom: 0,
                child: Center(
                  child: Container(
                    width: 8,
                    height: 4,
                    color: AppPalette.primary,
                  ),
                ),
              ),

            // Right connector
            if (connectRight)
              Positioned(
                right: -6,
                top: 0,
                bottom: 0,
                child: Center(
                  child: Container(
                    width: 8,
                    height: 4,
                    color: AppPalette.primary,
                  ),
                ),
              ),

            // Main cell
            Positioned.fill(child: _buildCell()),
          ],
        ),
      ),
    );
  }

  Widget _buildCell() {
    switch (state) {
      case CalendarDayState.otherMonth:
        return _plainCell(
          textColor: const Color(0xFFD1D5DB),
        );

      case CalendarDayState.completed:
        return _decoratedCell(
          bgColor: const Color(0xFFDCFCE7), // primary-light
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '$day',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppPalette.textMain,
                ),
              ),
              const SizedBox(height: 2),
              Icon(
                Icons.check_circle,
                size: 10,
                color: AppPalette.primary,
              ),
            ],
          ),
        );

      case CalendarDayState.streak:
        return _decoratedCell(
          bgColor: AppPalette.primary,
          shadow: BoxShadow(
            color: AppPalette.primary.withValues(alpha: 0.2),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '$day',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 2),
              Icon(
                Icons.check_circle,
                size: 10,
                color: Colors.white.withValues(alpha: 0.8),
              ),
            ],
          ),
        );

      case CalendarDayState.today:
        return _decoratedCell(
          bgColor: const Color(0xFF166534), // green-800
          border: Border.all(color: AppPalette.primary, width: 2),
          shadow: BoxShadow(
            color: const Color(0xFF14532D).withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: AppPalette.primary.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  'Today',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '$day',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 1),
              const Icon(
                Icons.timer,
                size: 10,
                color: Colors.white,
              ),
            ],
          ),
        );

      case CalendarDayState.missed:
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: const Color(0xFFD1D5DB),
              style: BorderStyle.solid,
            ),
          ),
          child: Center(
            child: Text(
              '$day',
              style: TextStyle(
                fontSize: 14,
                color: AppPalette.textSub,
              ),
            ),
          ),
        );

      case CalendarDayState.future:
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 4,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Center(
            child: Text(
              '$day',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppPalette.textMain,
              ),
            ),
          ),
        );
    }
  }

  Widget _plainCell({required Color textColor}) {
    return Center(
      child: Text(
        '$day',
        style: TextStyle(
          fontSize: 14,
          color: textColor,
        ),
      ),
    );
  }

  Widget _decoratedCell({
    required Color bgColor,
    BoxShadow? shadow,
    Border? border,
    required Widget child,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: border,
        boxShadow: shadow != null ? [shadow] : null,
      ),
      child: child,
    );
  }
}
