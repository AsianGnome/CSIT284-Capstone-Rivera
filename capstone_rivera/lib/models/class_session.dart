import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class ClassSession {
  final String id; // Firebase key ('' until saved)
  final String code;
  final String subject;
  final String room;
  final String teacher;
  final int weekday; // DateTime.monday (1) .. DateTime.sunday (7)
  final TimeOfDay start;
  final TimeOfDay end;
  final String? iconKey; // null = Auto (guessed from the subject)
  final int? colorValue; // null = Auto (based on the course code)
  final String notes;
  final String? alertType; // 'quiz' | 'exam' | 'due'; null = none
  final DateTime? alertDate; // date only

  const ClassSession({
    this.id = '',
    required this.code,
    required this.subject,
    required this.room,
    required this.teacher,
    required this.weekday,
    required this.start,
    required this.end,
    this.iconKey,
    this.colorValue,
    this.notes = '',
    this.alertType,
    this.alertDate,
  });

  /// The color to display for this class.
  Color get color =>
      colorValue != null ? Color(colorValue!) : colorForCourse(code);

  /// The icon to display for this class.
  IconData get icon => iconByKey(iconKey) ?? iconForSubject(subject);

  factory ClassSession.fromJson(String id, Map<String, dynamic> json) {
    return ClassSession(
      id: id,
      code: json['code'] as String? ?? '',
      subject: json['subject'] as String? ?? '',
      room: json['room'] as String? ?? '',
      teacher: json['teacher'] as String? ?? '',
      weekday: (json['weekday'] as num?)?.toInt() ?? DateTime.monday,
      start: _fromMinutes((json['startMinutes'] as num?)?.toInt() ?? 480),
      end: _fromMinutes((json['endMinutes'] as num?)?.toInt() ?? 540),
      iconKey: json['iconKey'] as String?,
      colorValue: (json['color'] as num?)?.toInt(),
      notes: json['notes'] as String? ?? '',
      alertType: json['alertType'] as String?,
      alertDate: DateTime.tryParse(json['alertDate'] as String? ?? ''),
    );
  }

  Map<String, dynamic> toJson() => {
        'code': code,
        'subject': subject,
        'room': room,
        'teacher': teacher,
        'weekday': weekday,
        'startMinutes': startMinutes,
        'endMinutes': endMinutes,
        'iconKey': iconKey,
        'color': colorValue,
        'notes': notes,
        'alertType': alertType,
        'alertDate': alertDate == null ? null : _dateKey(alertDate!),
      };

  int get startMinutes => start.hour * 60 + start.minute;
  int get endMinutes => end.hour * 60 + end.minute;
}

String _dateKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

TimeOfDay _fromMinutes(int m) => TimeOfDay(hour: (m ~/ 60) % 24, minute: m % 60);

enum ClassStatus { done, ongoing, upcoming }

ClassStatus statusOf(ClassSession s, DateTime now) {
  final m = now.hour * 60 + now.minute;
  if (m >= s.endMinutes) return ClassStatus.done;
  if (m >= s.startMinutes) return ClassStatus.ongoing;
  return ClassStatus.upcoming;
}

const dayNames = [
  'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'
];

String formatTime(TimeOfDay t) {
  final h = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
  final m = t.minute.toString().padLeft(2, '0');
  final p = t.period == DayPeriod.am ? 'AM' : 'PM';
  return '$h:$m $p';
}