import 'package:flutter/material.dart';

/// Holds all state for the create-journey wizard.
class CreateJourneyData {
  String title;
  DateTime? startDate;
  DateTime? targetDate;
  List<JourneyTask> tasks;
  Color accentColor;

  CreateJourneyData({
    this.title = '',
    this.startDate,
    this.targetDate,
    List<JourneyTask>? tasks,
    this.accentColor = const Color(0xFF2DBE67),
  }) : tasks = tasks ?? [];
}

/// A single task within a journey.
class JourneyTask {
  String name;
  DateTime date;
  String? recurrence; // 'Daily', 'Mon/Wed/Fri', 'Weekdays', null
  int? drops; // Focus drops (each = 25 min)

  JourneyTask({
    required this.name,
    required this.date,
    this.recurrence,
    this.drops,
  });

  String get displayDrops {
    if (drops != null && drops! > 0) {
      return '$drops drop${drops! > 1 ? 's' : ''}';
    }
    return '';
  }

  String get displayLabel {
    final parts = <String>[];
    if (recurrence != null) parts.add(recurrence!);
    if (displayDrops.isNotEmpty) parts.add(displayDrops);
    return parts.join(' · ');
  }
}
