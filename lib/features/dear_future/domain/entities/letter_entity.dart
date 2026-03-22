import 'package:flutter/material.dart';

/// Represents a time-capsule letter to your future self.
class LetterEntity {
  final String id;
  final String title;
  final String content;
  final DateTime createdAt;
  final DateTime unlockDate;
  final IconData icon;

  const LetterEntity({
    required this.id,
    required this.title,
    required this.content,
    required this.createdAt,
    required this.unlockDate,
    this.icon = Icons.spa,
  });

  bool get isReleased => DateTime.now().isAfter(unlockDate);

  int get daysUntilUnlock {
    final diff = unlockDate.difference(DateTime.now()).inDays;
    return diff > 0 ? diff : 0;
  }

  int get daysAgo => DateTime.now().difference(createdAt).inDays;

  /// Mock data for the UI
  static List<LetterEntity> mockLetters() {
    final now = DateTime.now();
    return [
      LetterEntity(
        id: '1',
        title: 'Morning Intentions',
        content:
            'The stillness of the dawn brings a clarity I haven\'t felt in weeks. '
            'I hope you still find time for the tea ceremony. Remember that the '
            'small rituals are what anchor us to presence. Don\'t let the noise '
            'of the world drown out your inner voice.',
        createdAt: now.subtract(const Duration(days: 30)),
        unlockDate: now.add(const Duration(days: 12)),
        icon: Icons.lock,
      ),
      LetterEntity(
        id: '2',
        title: 'Sunset Reflections',
        content:
            'The stillness of the dawn brings a clarity I haven\'t felt in weeks. '
            'I hope you still find time for the tea ceremony and those quiet '
            'moments by the window watching the world wake up slowly.',
        createdAt: now.subtract(const Duration(days: 45)),
        unlockDate: now.subtract(const Duration(days: 3)),
        icon: Icons.spa,
      ),
      LetterEntity(
        id: '3',
        title: 'Productivity Note',
        content:
            'Remember that productivity is not just output, but the quality of '
            'your presence. The digital sanctuary is working — keep nurturing it. '
            'Every small step forward is still progress, even when it doesn\'t '
            'feel like it.',
        createdAt: now.subtract(const Duration(days: 60)),
        unlockDate: now.subtract(const Duration(days: 15)),
        icon: Icons.wb_twilight,
      ),
      LetterEntity(
        id: '4',
        title: 'Letter to Self',
        content:
            'Dear future me, I hope you\'ve found the courage to pursue what '
            'truly matters. The path may be uncertain, but your heart knows '
            'the way. Trust in the journey.',
        createdAt: now.subtract(const Duration(days: 10)),
        unlockDate: now.add(const Duration(days: 45)),
        icon: Icons.lock,
      ),
    ];
  }
}
