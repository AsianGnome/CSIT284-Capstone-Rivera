import 'package:flutter/material.dart';

class ClassSession {
  final String id; // Firebase key ('' until saved)
  final String code;
  final String subject;
  final String room;
  final String teacher;
  final int weekday; // DateTime.monday (1) .. DateTime.sunday (7)
  final TimeOfDay start;
  final TimeOfDay end;

  const ClassSession({
    this.id = '',
    required this.code,
    required this.subject,
    required this.room,
    required this.teacher,
    required this.weekday,
    required this.start,
    required this.end,
  });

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
      };

  int get startMinutes => start.hour * 60 + start.minute;
  int get endMinutes => end.hour * 60 + end.minute;
}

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