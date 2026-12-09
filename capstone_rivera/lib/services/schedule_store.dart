import 'package:flutter/foundation.dart';
import '../data/seed_data.dart';
import '../models/alert_info.dart';
import '../models/class_session.dart';
import 'firebase_config.dart';
import 'notification_service.dart';
import 'schedule_repository.dart';

/// Holds the schedule in memory and keeps it in sync with Firebase.
/// Screens listen to this and rebuild when it changes.
class ScheduleStore extends ChangeNotifier {
  final _repo = ScheduleRepository();

  List<ClassSession> sessions = [];
  bool loading = false;
  String? error;
  bool remindersOn = true;

  List<ClassSession> sessionsFor(int weekday) {
    final list = sessions.where((s) => s.weekday == weekday).toList()
      ..sort((a, b) => a.startMinutes.compareTo(b.startMinutes));
    return list;
  }

  /// Quizzes / exams / deadlines from today up to [withinDays] days ahead,
  /// soonest first.
  List<ClassSession> upcomingAlerts(DateTime now, {int withinDays = 14}) {
    final list = sessions.where((s) {
      if (!s.hasAlert) return false;
      final d = daysUntil(s.alertDate!, now);
      return d >= 0 && d <= withinDays;
    }).toList()
      ..sort((a, b) => a.alertDate!.compareTo(b.alertDate!));
    return list;
  }

  Future<void> load() async {
    if (firebaseDatabaseUrl.contains('YOUR-PROJECT')) {
      error = 'Set your Firebase database URL in\n'
          'lib/services/firebase_config.dart';
      notifyListeners();
      return;
    }
    loading = true;
    error = null;
    notifyListeners();
    try {
      sessions = await _repo.fetchAll();
      await _reschedule();
    } catch (e) {
      error = 'Could not load the schedule.\n'
          'Check your internet connection and database URL.\n\n$e';
    }
    loading = false;
    notifyListeners();
  }

  Future<void> add(ClassSession s) async {
    await _repo.create(s);
    await load();
  }

  /// Adds several entries at once (one per day) and reloads once.
  Future<void> addMany(List<ClassSession> list) async {
    await Future.wait(list.map(_repo.create));
    await load();
  }

  Future<void> update(ClassSession s) async {
    await _repo.update(s);
    await load();
  }

  Future<void> remove(String id) async {
    await _repo.delete(id);
    await load();
  }

  /// Uploads the 12 dummy classes to Firebase.
  Future<void> seedSample() async {
    await Future.wait(sampleSchedule.map(_repo.create));
    await load();
  }

  Future<void> toggleReminders() async {
    remindersOn = !remindersOn;
    await _reschedule();
    notifyListeners();
  }

  Future<void> _reschedule() async {
    if (remindersOn) {
      await NotificationService.scheduleAll(sessions);
    } else {
      await NotificationService.cancelAll();
    }
  }
}

final scheduleStore = ScheduleStore();