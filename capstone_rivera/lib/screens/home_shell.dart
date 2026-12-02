import 'dart:async';
import 'package:flutter/material.dart';
import '../services/schedule_store.dart';
import 'add_edit_class_screen.dart';
import 'today_screen.dart';
import 'weekly_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;
  late DateTime _now;
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _ticker = Timer.periodic(const Duration(minutes: 1), (_) {
      setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _openAdd() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddEditClassScreen()),
    );
  }

  Future<void> _toggleReminders() async {
    await scheduleStore.toggleReminders();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      behavior: SnackBarBehavior.floating,
      content: Text(scheduleStore.remindersOn
          ? 'Reminders on (10 min before class)'
          : 'Reminders off'),
    ));
  }

  Future<void> _seed() async {
    try {
      await scheduleStore.seedSample();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text('Could not load sample: $e'),
      ));
    }
  }

  Widget _body() {
    final s = scheduleStore;
    if (s.loading && s.sessions.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (s.error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off, size: 56),
              const SizedBox(height: 12),
              Text(s.error!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton(onPressed: s.load, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }
    if (s.sessions.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.event_note, size: 56),
              const SizedBox(height: 12),
              const Text('No classes yet.', textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton(
                  onPressed: _seed, child: const Text('Load sample schedule')),
              const SizedBox(height: 8),
              OutlinedButton(
                  onPressed: _openAdd, child: const Text('Add a class')),
            ],
          ),
        ),
      );
    }
    return _tab == 0 ? TodayScreen(now: _now) : WeeklyScreen(now: _now);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: scheduleStore,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: Text(
                _tab == 0 ? 'Today' : 'Weekly Timetable',
                key: ValueKey(_tab),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            actions: [
              IconButton(
                tooltip: 'Refresh',
                icon: const Icon(Icons.refresh),
                onPressed: scheduleStore.load,
              ),
              IconButton(
                tooltip: 'Toggle reminders',
                icon: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  transitionBuilder: (child, anim) =>
                      ScaleTransition(scale: anim, child: child),
                  child: Icon(
                    scheduleStore.remindersOn
                        ? Icons.notifications_active
                        : Icons.notifications_off_outlined,
                    key: ValueKey(scheduleStore.remindersOn),
                  ),
                ),
                onPressed: _toggleReminders,
              ),
            ],
          ),
          body: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: KeyedSubtree(
              key: ValueKey(_tab),
              child: _body(),
            ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _openAdd,
            icon: const Icon(Icons.add),
            label: const Text('Add class'),
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _tab,
            onDestinationSelected: (i) => setState(() => _tab = i),
            destinations: const [
              NavigationDestination(icon: Icon(Icons.today), label: 'Today'),
              NavigationDestination(
                  icon: Icon(Icons.calendar_view_week), label: 'Week'),
            ],
          ),
        );
      },
    );
  }
}