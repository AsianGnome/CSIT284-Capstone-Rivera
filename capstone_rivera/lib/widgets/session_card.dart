import 'package:flutter/material.dart';
import '../models/alert_info.dart';
import '../models/class_session.dart';
import '../screens/class_detail_screen.dart';
import 'pulsing_dot.dart';

class SessionCard extends StatelessWidget {
  final ClassSession session;
  final DateTime now;
  final bool showStatus;

  const SessionCard({
    super.key,
    required this.session,
    required this.now,
    this.showStatus = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final color = session.color;
    final status = showStatus ? statusOf(session, now) : ClassStatus.upcoming;
    final isNow = status == ClassStatus.ongoing;

    final alertKind = session.hasAlert ? session.alertKind : null;
    final alertDays =
        alertKind == null ? -1 : daysUntil(session.alertDate!, now);

    final Widget trailing = switch (status) {
      ClassStatus.ongoing => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            PulsingDot(color: color),
            const SizedBox(width: 6),
            Text('Now',
                style: TextStyle(color: color, fontWeight: FontWeight.bold)),
          ],
        ),
      ClassStatus.done =>
        Icon(Icons.check_circle_rounded, color: scheme.outline),
      ClassStatus.upcoming =>
        Icon(Icons.chevron_right_rounded, color: scheme.outline),
    };

    return Opacity(
      opacity: status == ClassStatus.done ? 0.55 : 1,
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        elevation: isNow ? 4 : 1,
        shadowColor: color.withOpacity(0.4),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: isNow ? BorderSide(color: color, width: 1.5) : BorderSide.none,
        ),
        child: InkWell(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ClassDetailScreen(session: session),
            ),
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(width: 6, color: color),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 14),
                    child: Row(
                      children: [
                        Hero(
                          tag: 'avatar-${session.id}',
                          child: CircleAvatar(
                            radius: 22,
                            backgroundColor: color.withOpacity(0.15),
                            child: Icon(session.icon, color: color),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                session.subject,
                                style: theme.textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${session.code} • ${session.room} • ${session.teacher}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Icon(Icons.schedule_rounded,
                                      size: 14, color: color),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${formatTime(session.start)} – ${formatTime(session.end)}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: color,
                                    ),
                                  ),
                                  if (session.notes.isNotEmpty) ...[
                                    const SizedBox(width: 10),
                                    Icon(Icons.sticky_note_2_outlined,
                                        size: 14, color: scheme.outline),
                                  ],
                                ],
                              ),
                              if (alertKind != null && alertDays >= 0) ...[
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: alertKind.color.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(alertKind.icon,
                                          size: 14, color: alertKind.color),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${alertKind.label} • ${countdownLabel(alertDays)}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: alertKind.color,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        trailing,
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}