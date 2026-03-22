import 'package:flutter/material.dart';

import '../../../task/domain/entities/task_entity.dart';

/// Categories for filtering tasks on the dashboard.
enum TaskCategory {
  today(
    label: 'Today',
    icon: Icons.wb_sunny_rounded,
  ),
  tomorrow(
    label: 'Tomorrow',
    icon: Icons.schedule_rounded,
  ),
  thisWeek(
    label: 'This Week',
    icon: Icons.calendar_today_rounded,
  ),
  planned(
    label: 'Planned',
    icon: Icons.cloud_rounded,
  ),
  journeys(
    label: 'Journeys',
    icon: Icons.spa_rounded,
  );

  final String label;
  final IconData icon;

  const TaskCategory({required this.label, required this.icon});

  /// Filter a list of tasks based on this category's date range.
  List<TaskEntity> filterTasks(List<TaskEntity> tasks) {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);

    switch (this) {
      case TaskCategory.today:
        return tasks.where((t) {
          if (t.dueDate == null) return true; // no due date → show in "today"
          final d = DateTime(t.dueDate!.year, t.dueDate!.month, t.dueDate!.day);
          return d.isAtSameMomentAs(todayStart);
        }).toList();

      case TaskCategory.tomorrow:
        final tomorrowStart = todayStart.add(const Duration(days: 1));
        return tasks.where((t) {
          if (t.dueDate == null) return false;
          final d = DateTime(t.dueDate!.year, t.dueDate!.month, t.dueDate!.day);
          return d.isAtSameMomentAs(tomorrowStart);
        }).toList();

      case TaskCategory.thisWeek:
        // Monday–Sunday of the current week
        final weekday = todayStart.weekday; // 1=Mon, 7=Sun
        final monday = todayStart.subtract(Duration(days: weekday - 1));
        final sundayEnd = monday.add(const Duration(days: 7));
        return tasks.where((t) {
          if (t.dueDate == null) return false;
          final d = DateTime(t.dueDate!.year, t.dueDate!.month, t.dueDate!.day);
          return !d.isBefore(monday) && d.isBefore(sundayEnd);
        }).toList();

      case TaskCategory.planned:
        // Tasks beyond this week
        final weekday = todayStart.weekday;
        final monday = todayStart.subtract(Duration(days: weekday - 1));
        final sundayEnd = monday.add(const Duration(days: 7));
        return tasks.where((t) {
          if (t.dueDate == null) return false;
          final d = DateTime(t.dueDate!.year, t.dueDate!.month, t.dueDate!.day);
          return !d.isBefore(sundayEnd);
        }).toList();

      case TaskCategory.journeys:
        return []; // placeholder — no journey backend yet
    }
  }

  /// Returns the appropriate due date when creating a task in this category.
  DateTime? get dueDateForNewTask {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    switch (this) {
      case TaskCategory.today:
        return today;
      case TaskCategory.tomorrow:
        return today.add(const Duration(days: 1));
      case TaskCategory.thisWeek:
        // Next upcoming Saturday (or today if already Sat/Sun)
        final daysUntilSat = (6 - today.weekday) % 7;
        return today.add(Duration(days: daysUntilSat == 0 ? 0 : daysUntilSat));
      case TaskCategory.planned:
        // 2 weeks from now as a reasonable default
        return today.add(const Duration(days: 14));
      case TaskCategory.journeys:
        return null;
    }
  }
}
