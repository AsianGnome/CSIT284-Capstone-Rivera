import 'package:flutter/material.dart';
import 'class_session.dart';

class AlertKind {
  final String key;
  final String label;
  final IconData icon;
  final Color color;
  const AlertKind(this.key, this.label, this.icon, this.color);
}

const alertKinds = [
  AlertKind('quiz', 'Quiz', Icons.quiz_rounded, Color(0xFFD97706)),
  AlertKind('exam', 'Exam', Icons.assignment_rounded, Color(0xFFE5484D)),
  AlertKind(
      'due', 'Deadline', Icons.event_available_rounded, Color(0xFF8E4EC6)),
];

AlertKind? alertKindByKey(String? key) {
  for (final k in alertKinds) {
    if (k.key == key) return k;
  }
  return null;
}

/// Whole days from [now] to [date] (0 = today, 1 = tomorrow, negative = past).
int daysUntil(DateTime date, DateTime now) {
  final a = DateTime.utc(date.year, date.month, date.day);
  final b = DateTime.utc(now.year, now.month, now.day);
  return a.difference(b).inDays;
}

String countdownLabel(int days) {
  if (days < 0) return 'Past';
  if (days == 0) return 'Today';
  if (days == 1) return 'Tomorrow';
  return 'In $days days';
}

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
];

String formatDate(DateTime d) => '${_months[d.month - 1]} ${d.day}, ${d.year}';

extension ClassAlert on ClassSession {
  AlertKind? get alertKind => alertKindByKey(alertType);
  bool get hasAlert => alertKind != null && alertDate != null;
}