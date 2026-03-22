import 'package:equatable/equatable.dart';
import '../widgets/calendar_day_cell.dart';

enum CalendarStatus { loading, loaded, error }

class CalendarState extends Equatable {
  final CalendarStatus status;
  final DateTime selectedMonth; // e.g. DateTime(2024, 6, 1)

  // ── Summary cards ──
  final int monthlyCompletedTasks;
  final int monthlyTotalTasks;
  final int monthlyFocusSeconds;
  final int previousMonthFocusSeconds;

  // ── Calendar grid ──
  /// Map of day-of-month (1–31) → visual state
  final Map<int, CalendarDayState> dayStates;

  // ── Error ──
  final String? errorMessage;

  const CalendarState({
    this.status = CalendarStatus.loading,
    DateTime? selectedMonth,
    this.monthlyCompletedTasks = 0,
    this.monthlyTotalTasks = 0,
    this.monthlyFocusSeconds = 0,
    this.previousMonthFocusSeconds = 0,
    this.dayStates = const {},
    this.errorMessage,
  }) : selectedMonth = selectedMonth ?? const _DefaultMonth();

  // ── Derived getters ──

  double get monthlyGoalPercent =>
      monthlyTotalTasks > 0 ? monthlyCompletedTasks / monthlyTotalTasks : 0.0;

  double get totalFocusHours => monthlyFocusSeconds / 3600.0;

  double get avgDailyFocusHours {
    final now = DateTime.now();
    final isCurrentMonth =
        selectedMonth.year == now.year && selectedMonth.month == now.month;
    final daysElapsed = isCurrentMonth ? now.day : _daysInMonth;
    return daysElapsed > 0 ? totalFocusHours / daysElapsed : 0.0;
  }

  double get percentChangeVsLastMonth {
    if (previousMonthFocusSeconds > 0) {
      return ((monthlyFocusSeconds - previousMonthFocusSeconds) /
              previousMonthFocusSeconds) *
          100;
    }
    return monthlyFocusSeconds > 0 ? 100.0 : 0.0;
  }

  int get _daysInMonth =>
      DateTime(selectedMonth.year, selectedMonth.month + 1, 0).day;

  CalendarState copyWith({
    CalendarStatus? status,
    DateTime? selectedMonth,
    int? monthlyCompletedTasks,
    int? monthlyTotalTasks,
    int? monthlyFocusSeconds,
    int? previousMonthFocusSeconds,
    Map<int, CalendarDayState>? dayStates,
    String? errorMessage,
  }) {
    return CalendarState(
      status: status ?? this.status,
      selectedMonth: selectedMonth ?? this.selectedMonth,
      monthlyCompletedTasks:
          monthlyCompletedTasks ?? this.monthlyCompletedTasks,
      monthlyTotalTasks: monthlyTotalTasks ?? this.monthlyTotalTasks,
      monthlyFocusSeconds: monthlyFocusSeconds ?? this.monthlyFocusSeconds,
      previousMonthFocusSeconds:
          previousMonthFocusSeconds ?? this.previousMonthFocusSeconds,
      dayStates: dayStates ?? this.dayStates,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        selectedMonth,
        monthlyCompletedTasks,
        monthlyTotalTasks,
        monthlyFocusSeconds,
        previousMonthFocusSeconds,
        dayStates,
        errorMessage,
      ];
}

/// Workaround to allow `DateTime.now()` default in const constructor.
class _DefaultMonth implements DateTime {
  const _DefaultMonth();

  DateTime get _now {
    final n = DateTime.now();
    return DateTime(n.year, n.month, 1);
  }

  // Forward all DateTime members to _now
  @override
  int get year => _now.year;
  @override
  int get month => _now.month;
  @override
  int get day => _now.day;
  @override
  int get hour => _now.hour;
  @override
  int get minute => _now.minute;
  @override
  int get second => _now.second;
  @override
  int get millisecond => _now.millisecond;
  @override
  int get microsecond => _now.microsecond;
  @override
  int get weekday => _now.weekday;
  @override
  bool get isUtc => _now.isUtc;
  @override
  Duration get timeZoneOffset => _now.timeZoneOffset;
  @override
  String get timeZoneName => _now.timeZoneName;
  @override
  int get millisecondsSinceEpoch => _now.millisecondsSinceEpoch;
  @override
  int get microsecondsSinceEpoch => _now.microsecondsSinceEpoch;
  @override
  DateTime add(Duration duration) => _now.add(duration);
  @override
  DateTime subtract(Duration duration) => _now.subtract(duration);
  @override
  Duration difference(DateTime other) => _now.difference(other);
  @override
  DateTime toLocal() => _now.toLocal();
  @override
  DateTime toUtc() => _now.toUtc();
  @override
  bool isAfter(DateTime other) => _now.isAfter(other);
  @override
  bool isBefore(DateTime other) => _now.isBefore(other);
  @override
  bool isAtSameMomentAs(DateTime other) => _now.isAtSameMomentAs(other);
  @override
  int compareTo(DateTime other) => _now.compareTo(other);
  @override
  String toIso8601String() => _now.toIso8601String();
  @override
  String toString() => _now.toString();
  @override
  bool operator ==(Object other) =>
      other is DateTime &&
      year == other.year &&
      month == other.month &&
      day == other.day;
  @override
  int get hashCode => Object.hash(year, month, day);
}
