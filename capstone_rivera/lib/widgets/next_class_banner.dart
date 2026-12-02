import 'package:flutter/material.dart';
import '../models/class_session.dart';
import '../theme/app_theme.dart';
import 'pulsing_dot.dart';

class NextClassBanner extends StatelessWidget {
  final ClassSession session;
  final DateTime now;
  const NextClassBanner({super.key, required this.session, required this.now});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = colorForCourse(session.code);
    final nowMin = now.hour * 60 + now.minute;
    final ongoing = statusOf(session, now) == ClassStatus.ongoing;
    final minsLeft = session.startMinutes - nowMin;

    String label;
    if (ongoing) {
      label = 'Happening now';
    } else if (minsLeft < 60) {
      label = 'Next class in $minsLeft min';
    } else {
      label = 'Next class at ${formatTime(session.start)}';
    }

    final total = session.endMinutes - session.startMinutes;
    final progress =
        total <= 0 ? 0.0 : ((nowMin - session.startMinutes) / total).clamp(0.0, 1.0);

    return Container(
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
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (ongoing) ...[
                      const PulsingDot(color: Colors.white, size: 8),
                      const SizedBox(width: 8),
                    ],
                    Text(
                      label,
                      style: theme.textTheme.labelLarge
                          ?.copyWith(color: Colors.white70),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  session.subject,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${session.room} • ${session.teacher}',
                  style: const TextStyle(color: Colors.white70),
                ),
                if (ongoing) ...[
                  const SizedBox(height: 14),
                  TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: progress),
                    duration: const Duration(milliseconds: 800),
                    curve: Curves.easeOut,
                    builder: (context, value, child) => ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: value,
                        minHeight: 6,
                        backgroundColor: Colors.white24,
                        valueColor:
                            const AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          Icon(
            iconForSubject(session.subject),
            size: 56,
            color: Colors.white.withOpacity(0.35),
          ),
        ],
      ),
    );
  }
}