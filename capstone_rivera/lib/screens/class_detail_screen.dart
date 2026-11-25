import 'package:flutter/material.dart';
import '../models/class_session.dart';
import '../services/schedule_store.dart';
import 'add_edit_class_screen.dart';

class ClassDetailScreen extends StatelessWidget {
  final ClassSession session;
  const ClassDetailScreen({super.key, required this.session});

  Future<void> _edit(BuildContext context) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
          builder: (_) => AddEditClassScreen(existing: session)),
    );
    if (saved == true && context.mounted) Navigator.pop(context);
  }

  Future<void> _delete(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete class?'),
        content: Text(
            'Remove ${session.subject} (${dayNames[session.weekday - 1]}) from the schedule?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Delete')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await scheduleStore.remove(session.id);
      navigator.pop();
      messenger.showSnackBar(const SnackBar(content: Text('Class deleted')));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Delete failed: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reminderMin = session.startMinutes - 10;
    final reminder =
        TimeOfDay(hour: (reminderMin ~/ 60) % 24, minute: reminderMin % 60);

    return Scaffold(
      appBar: AppBar(
        title: Text(session.code),
        actions: [
          IconButton(
            tooltip: 'Edit',
            icon: const Icon(Icons.edit),
            onPressed: () => _edit(context),
          ),
          IconButton(
            tooltip: 'Delete',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _delete(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(session.subject, style: theme.textTheme.headlineMedium),
          const SizedBox(height: 16),
          _row(Icons.calendar_today, 'Day', dayNames[session.weekday - 1]),
          _row(Icons.schedule, 'Time',
              '${formatTime(session.start)} – ${formatTime(session.end)}'),
          _row(Icons.meeting_room, 'Room', session.room),
          _row(Icons.person, 'Teacher', session.teacher),
          _row(Icons.notifications_active, 'Reminder',
              '10 minutes before (${formatTime(reminder)})'),
        ],
      ),
    );
  }

  Widget _row(IconData icon, String label, String value) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      subtitle: Text(value),
    );
  }
}