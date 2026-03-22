import 'package:flutter/material.dart';

/// A journey/plan that the user is tracking.
class JourneyEntity {
  final String id;
  final String title;
  final double progress; // 0.0 to 1.0
  final String nextTask;
  final String? nextTaskDue; // e.g. "in 2 days"
  final IconData nextTaskIcon;
  final Color accentColor;

  const JourneyEntity({
    required this.id,
    required this.title,
    required this.progress,
    required this.nextTask,
    this.nextTaskDue,
    this.nextTaskIcon = Icons.calendar_today,
    this.accentColor = const Color(0xFF2DBE67),
  });

  int get progressPercent => (progress * 100).round();

  static List<JourneyEntity> mockJourneys() {
    return const [
      JourneyEntity(
        id: '1',
        title: 'TOEIC 600',
        progress: 0.45,
        nextTask: 'Grammar Foundation',
        nextTaskDue: 'in 2 days',
        nextTaskIcon: Icons.calendar_today,
        accentColor: Color(0xFF2DBE67),
      ),
      JourneyEntity(
        id: '2',
        title: 'Fitness Master',
        progress: 0.20,
        nextTask: '5km Morning Run',
        nextTaskIcon: Icons.directions_run,
        accentColor: Color(0xFF818CF8),
      ),
    ];
  }
}
