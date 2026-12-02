import 'package:flutter/material.dart';
import '../models/class_session.dart';
import '../services/schedule_store.dart';
import '../theme/app_theme.dart';
import '../widgets/fade_slide_in.dart';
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
      messenger.showSnackBar(const SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text('Class deleted'),
      ));
    } catch (e) {
      messenger.showSnackBar(SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text('Delete failed: $e'),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = colorForCourse(session.code);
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
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [color, Color.lerp(color, Colors.black, 0.3)!],
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.35),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              children: [
                Hero(
                  tag: 'avatar-${session.id}',
                  child: CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.white.withOpacity(0.2),
                    child: Icon(iconForSubject(session.subject),
                        color: Colors.white, size: 30),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        session.subject,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(session.code,
                          style: const TextStyle(color: Colors.white70)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          FadeSlideIn(
            index: 1,
            child: _InfoTile(
              icon: Icons.calendar_today_rounded,
              label: 'Day',
              value: dayNames[session.weekday - 1],
              color: color,
            ),
          ),
          FadeSlideIn(
            index: 2,
            child: _InfoTile(
              icon: Icons.schedule_rounded,
              label: 'Time',
              value:
                  '${formatTime(session.start)} – ${formatTime(session.end)}',
              color: color,
            ),
          ),
          FadeSlideIn(
            index: 3,
            child: _InfoTile(
              icon: Icons.meeting_room_rounded,
              label: 'Room',
              value: session.room,
              color: color,
            ),
          ),
          FadeSlideIn(
            index: 4,
            child: _InfoTile(
              icon: Icons.person_rounded,
              label: 'Teacher',
              value: session.teacher,
              color: color,
            ),
          ),
          FadeSlideIn(
            index: 5,
            child: _InfoTile(
              icon: Icons.notifications_active_rounded,
              label: 'Reminder',
              value: '10 minutes before (${formatTime(reminder)})',
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color),
        ),
        title: Text(
          label,
          style: theme.textTheme.bodySmall
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        subtitle: Text(
          value,
          style: theme.textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}