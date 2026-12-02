import 'package:flutter/material.dart';
import '../models/class_session.dart';
import '../services/schedule_store.dart';
import '../widgets/alert_banner.dart';
import '../widgets/empty_state.dart';
import '../widgets/fade_slide_in.dart';
import '../widgets/next_class_banner.dart';
import '../widgets/session_card.dart';

const _months = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December'
];

class TodayScreen extends StatelessWidget {
  final DateTime now;
  const TodayScreen({super.key, required this.now});

  @override
  Widget build(BuildContext context) {
    final today = scheduleStore.sessionsFor(now.weekday);
    final alerts = scheduleStore.upcomingAlerts(now);
    final theme = Theme.of(context);
    final remaining =
        today.where((s) => statusOf(s, now) != ClassStatus.done).toList();
    final next = remaining.isEmpty ? null : remaining.first;

    return RefreshIndicator(
      onRefresh: scheduleStore.load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [
          FadeSlideIn(
            index: 0,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  dayNames[now.weekday - 1],
                  style: theme.textTheme.headlineMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                Text(
                  '${_months[now.month - 1]} ${now.day} • '
                  '${today.length} class${today.length == 1 ? '' : 'es'} today',
                  style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (alerts.isNotEmpty) ...[
            FadeSlideIn(
              index: 1,
              child: AlertBanner(items: alerts, now: now),
            ),
            const SizedBox(height: 16),
          ],
          if (today.isEmpty)
            const FadeSlideIn(index: 2, child: EmptyState())
          else ...[
            if (next != null)
              FadeSlideIn(
                index: 2,
                child: NextClassBanner(session: next, now: now),
              ),
            const SizedBox(height: 16),
            for (var i = 0; i < today.length; i++)
              FadeSlideIn(
                index: i + 3,
                child: SessionCard(session: today[i], now: now),
              ),
          ],
        ],
      ),
    );
  }
}