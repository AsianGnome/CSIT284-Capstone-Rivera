import 'package:flutter/material.dart';
import '../models/class_session.dart';

// Dummy data (12 classes). Uploaded to Firebase with the
// "Load sample schedule" button when the database is empty.
const List<ClassSession> sampleSchedule = [
  // Monday
  ClassSession(code: 'CSIT284', subject: 'Capstone Project', room: 'Lab 3',
      teacher: 'Mr. Reyes', weekday: DateTime.monday,
      start: TimeOfDay(hour: 8, minute: 0), end: TimeOfDay(hour: 10, minute: 0)),
  ClassSession(code: 'CSIT221', subject: 'Data Structures', room: 'Rm 204',
      teacher: 'Ms. Santos', weekday: DateTime.monday,
      start: TimeOfDay(hour: 10, minute: 30), end: TimeOfDay(hour: 12, minute: 0)),
  // Tuesday
  ClassSession(code: 'CSIT231', subject: 'Database Systems', room: 'Lab 1',
      teacher: 'Mr. Cruz', weekday: DateTime.tuesday,
      start: TimeOfDay(hour: 9, minute: 0), end: TimeOfDay(hour: 11, minute: 0)),
  ClassSession(code: 'GE102', subject: 'Ethics', room: 'Rm 110',
      teacher: 'Dr. Lim', weekday: DateTime.tuesday,
      start: TimeOfDay(hour: 13, minute: 0), end: TimeOfDay(hour: 14, minute: 30)),
  // Wednesday
  ClassSession(code: 'CSIT284', subject: 'Capstone Project', room: 'Lab 3',
      teacher: 'Mr. Reyes', weekday: DateTime.wednesday,
      start: TimeOfDay(hour: 8, minute: 0), end: TimeOfDay(hour: 10, minute: 0)),
  ClassSession(code: 'CSIT221', subject: 'Data Structures', room: 'Rm 204',
      teacher: 'Ms. Santos', weekday: DateTime.wednesday,
      start: TimeOfDay(hour: 10, minute: 30), end: TimeOfDay(hour: 12, minute: 0)),
  ClassSession(code: 'GE105', subject: 'Physical Education', room: 'Gym',
      teacher: 'Coach Ramos', weekday: DateTime.wednesday,
      start: TimeOfDay(hour: 14, minute: 0), end: TimeOfDay(hour: 16, minute: 0)),
  // Thursday
  ClassSession(code: 'CSIT231', subject: 'Database Systems', room: 'Lab 1',
      teacher: 'Mr. Cruz', weekday: DateTime.thursday,
      start: TimeOfDay(hour: 9, minute: 0), end: TimeOfDay(hour: 11, minute: 0)),
  ClassSession(code: 'CSIT241', subject: 'Mobile Development', room: 'Lab 2',
      teacher: 'Ms. Garcia', weekday: DateTime.thursday,
      start: TimeOfDay(hour: 13, minute: 0), end: TimeOfDay(hour: 16, minute: 0)),
  // Friday
  ClassSession(code: 'GE102', subject: 'Ethics', room: 'Rm 110',
      teacher: 'Dr. Lim', weekday: DateTime.friday,
      start: TimeOfDay(hour: 8, minute: 0), end: TimeOfDay(hour: 9, minute: 30)),
  ClassSession(code: 'CSIT241', subject: 'Mobile Development', room: 'Lab 2',
      teacher: 'Ms. Garcia', weekday: DateTime.friday,
      start: TimeOfDay(hour: 10, minute: 0), end: TimeOfDay(hour: 12, minute: 0)),
  ClassSession(code: 'CSIT251', subject: 'Web Systems', room: 'Lab 4',
      teacher: 'Mr. Dela Cruz', weekday: DateTime.friday,
      start: TimeOfDay(hour: 13, minute: 0), end: TimeOfDay(hour: 15, minute: 0)),
];