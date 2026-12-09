import 'package:flutter/material.dart';
import '../models/alert_info.dart';
import '../models/class_session.dart';
import '../services/schedule_store.dart';
import '../theme/app_theme.dart';
import '../widgets/fade_slide_in.dart';

/// Start / end time for one day.
class _Slot {
  TimeOfDay start;
  TimeOfDay end;
  _Slot(this.start, this.end);
}

String _durLabel(int m) {
  final h = m ~/ 60;
  final mm = m % 60;
  final parts = <String>[];
  if (h > 0) parts.add('$h hr${h == 1 ? '' : 's'}');
  if (mm > 0) parts.add('$mm min');
  return parts.join(' ');
}

int _min(TimeOfDay t) => t.hour * 60 + t.minute;
TimeOfDay _tod(int m) => TimeOfDay(hour: (m ~/ 60) % 24, minute: m % 60);

class AddEditClassScreen extends StatefulWidget {
  final ClassSession? existing; // null = add, not null = edit
  const AddEditClassScreen({super.key, this.existing});

  @override
  State<AddEditClassScreen> createState() => _AddEditClassScreenState();
}

class _AddEditClassScreenState extends State<AddEditClassScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _code;
  late final TextEditingController _subject;
  late final TextEditingController _room;
  late final TextEditingController _teacher;
  late final TextEditingController _notes;

  /// Selected days (1 = Monday ... 6 = Saturday) with their own times.
  final Map<int, _Slot> _slots = {};

  String? _iconKey; // null = Auto
  int? _colorValue; // null = Auto
  String? _alertType; // null = none
  DateTime? _alertDate;
  bool _saving = false;
  String? _timeError;

  bool get _editing => widget.existing != null;

  List<int> get _days => _slots.keys.toList()..sort();

  Color get _color => _colorValue != null
      ? Color(_colorValue!)
      : colorForCourse(_code.text.trim());

  IconData get _icon => iconByKey(_iconKey) ?? iconForSubject(_subject.text);

  AlertKind? get _alertKind => alertKindByKey(_alertType);

  bool _bad(_Slot s) => _min(s.end) <= _min(s.start);

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _code = TextEditingController(text: e?.code ?? '');
    _subject = TextEditingController(text: e?.subject ?? '');
    _room = TextEditingController(text: e?.room ?? '');
    _teacher = TextEditingController(text: e?.teacher ?? '');
    _notes = TextEditingController(text: e?.notes ?? '');
    if (e != null) {
      _slots[e.weekday] = _Slot(e.start, e.end);
    } else {
      _slots[DateTime.monday] = _Slot(
        const TimeOfDay(hour: 8, minute: 0),
        const TimeOfDay(hour: 9, minute: 0),
      );
    }
    _iconKey = e?.iconKey;
    _colorValue = e?.colorValue;
    _alertType = e?.alertType;
    _alertDate = e?.alertDate;
    for (final c in [_code, _subject, _room, _teacher]) {
      c.addListener(_refresh);
    }
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    _code.dispose();
    _subject.dispose();
    _room.dispose();
    _teacher.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      behavior: SnackBarBehavior.floating,
      content: Text(msg),
    ));
  }

  // ---- days ----

  /// Add mode: tap to add / remove a day.
  void _toggleDay(int d) {
    if (_slots.containsKey(d)) {
      if (_slots.length == 1) {
        _snack('Pick at least one day');
        return;
      }
      setState(() {
        _slots.remove(d);
        _timeError = null;
      });
    } else {
      // New days start with the same times as the first selected day.
      final ref = _slots[_days.first]!;
      setState(() {
        _slots[d] = _Slot(ref.start, ref.end);
        _timeError = null;
      });
    }
  }

  /// Edit mode: the class lives on exactly one day.
  void _selectSingleDay(int d) {
    final slot = _slots.values.first;
    setState(() {
      _slots.clear();
      _slots[d] = slot;
    });
  }

  void _copyToAll(int day) {
    final src = _slots[day]!;
    setState(() {
      for (final s in _slots.values) {
        s.start = src.start;
        s.end = src.end;
      }
      _timeError = null;
    });
    _snack("Copied ${dayNames[day - 1]}'s times to all days");
  }

  // ---- time ----

  Future<void> _pickTime(int day, bool isStart) async {
    final slot = _slots[day]!;
    final picked = await showTimePicker(
      context: context,
      initialTime: isStart ? slot.start : slot.end,
      helpText:
          '${dayNames[day - 1].toUpperCase()}: ${isStart ? 'STARTS' : 'ENDS'}',
      builder: (ctx, child) {
        final base = Theme.of(ctx);
        return Theme(
          data: base.copyWith(
            colorScheme: ColorScheme.fromSeed(
              seedColor: _color,
              brightness: base.brightness,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (isStart) {
        // Keep the same duration when the start time moves.
        final duration = _min(slot.end) - _min(slot.start);
        slot.start = picked;
        if (duration > 0) {
          final newEnd = _min(picked) + duration;
          slot.end = _tod(newEnd > 1439 ? 1439 : newEnd);
        }
      } else {
        slot.end = picked;
      }
      _timeError = null;
    });
  }

  void _setDuration(int day, int minutes) {
    final slot = _slots[day]!;
    final newEnd = _min(slot.start) + minutes;
    setState(() {
      slot.end = _tod(newEnd > 1439 ? 1439 : newEnd);
      _timeError = null;
    });
  }

  /// Text for the preview card: days with identical times are grouped.
  String _whenText() {
    final days = _days;
    if (days.length == 1) {
      final s = _slots[days.first]!;
      return '${dayNames[days.first - 1]} • '
          '${formatTime(s.start)} – ${formatTime(s.end)}';
    }
    final groups = <String, List<int>>{};
    for (final d in days) {
      final s = _slots[d]!;
      final key = '${formatTime(s.start)} – ${formatTime(s.end)}';
      groups.putIfAbsent(key, () => []).add(d);
    }
    return groups.entries.map((e) {
      final names = e.value.map((d) => dayNames[d - 1].substring(0, 3));
      return '${names.join(', ')} • ${e.key}';
    }).join('\n');
  }

  // ---- heads-up (quiz / exam / deadline) ----

  /// The next date that falls on the first selected weekday (today counts).
  DateTime _nextClassDate() {
    final n = DateTime.now();
    var d = DateTime(n.year, n.month, n.day);
    final target = _days.first;
    while (d.weekday != target) {
      d = d.add(const Duration(days: 1));
    }
    return d;
  }

  void _setAlertType(String? key) {
    setState(() {
      _alertType = key;
      if (key == null) {
        _alertDate = null;
      } else {
        _alertDate ??= _nextClassDate();
      }
    });
  }

  Future<void> _pickAlertDate() async {
    final kind = _alertKind;
    if (kind == null) return;
    final n = DateTime.now();
    final today = DateTime(n.year, n.month, n.day);
    final initial = _alertDate ?? _nextClassDate();

    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isBefore(today) ? today : initial,
      firstDate: today,
      lastDate: today.add(const Duration(days: 730)),
      helpText: 'WHEN IS THE ${kind.label.toUpperCase()}?',
      builder: (ctx, child) {
        final base = Theme.of(ctx);
        return Theme(
          data: base.copyWith(
            colorScheme: ColorScheme.fromSeed(
              seedColor: kind.color,
              brightness: base.brightness,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked == null) return;
    setState(() {
      _alertDate = DateTime(picked.year, picked.month, picked.day);
    });
  }

  // ---- save ----

  Future<void> _save() async {
    var valid = _formKey.currentState!.validate();
    final badDays = _days.where((d) => _bad(_slots[d]!)).toList();
    if (badDays.isNotEmpty) {
      final names = badDays.map((d) => dayNames[d - 1].substring(0, 3));
      setState(() => _timeError =
          'End time must be after start time (${names.join(', ')})');
      valid = false;
    }
    if (!valid) return;

    setState(() => _saving = true);

    final days = _days;
    final hasAlert = _alertType != null && _alertDate != null;
    // The quiz / exam is saved on one day only, so it is listed once.
    final int? alertDay = hasAlert
        ? (_slots.containsKey(_alertDate!.weekday)
            ? _alertDate!.weekday
            : days.first)
        : null;

    final sessions = [
      for (final d in days)
        ClassSession(
          id: _editing ? widget.existing!.id : '',
          code: _code.text.trim(),
          subject: _subject.text.trim(),
          room: _room.text.trim(),
          teacher: _teacher.text.trim(),
          weekday: d,
          start: _slots[d]!.start,
          end: _slots[d]!.end,
          iconKey: _iconKey,
          colorValue: _colorValue,
          notes: _notes.text.trim(),
          alertType: d == alertDay ? _alertType : null,
          alertDate: d == alertDay ? _alertDate : null,
        ),
    ];

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      if (_editing) {
        await scheduleStore.update(sessions.first);
      } else {
        await scheduleStore.addMany(sessions);
      }
      if (!mounted) return;
      navigator.pop(true);
      if (!_editing && sessions.length > 1) {
        messenger.showSnackBar(SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(
            'Added ${sessions.first.subject} to ${sessions.length} days',
          ),
        ));
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      messenger.showSnackBar(SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text('Save failed: $e'),
      ));
    }
  }

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Required' : null;

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 10),
        child: Text(
          text,
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
      );

  Widget _field(
    TextEditingController c,
    String label,
    IconData icon, {
    TextCapitalization caps = TextCapitalization.words,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: c,
        textCapitalization: caps,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          filled: true,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        ),
        validator: _required,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context);
    final color = _color;
    final themed = base.copyWith(
      colorScheme: ColorScheme.fromSeed(
        seedColor: color,
        brightness: base.brightness,
      ),
    );
    final days = _days;
    final kind = _alertKind;
    final alertDays = (kind != null && _alertDate != null)
        ? daysUntil(_alertDate!, DateTime.now())
        : null;

    final String dayHint = _editing
        ? 'Editing this day only. To add the class to more days, use Add class.'
        : days.length > 1
            ? '${days.length} days selected. Each day has its own times below.'
            : 'Tap more days to add the same class to them.';

    return AnimatedTheme(
      data: themed,
      duration: const Duration(milliseconds: 350),
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            _editing ? 'Edit class' : 'Add class',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        body: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ---- Live preview ----
                FadeSlideIn(
                  index: 0,
                  child: _PreviewCard(
                    color: color,
                    icon: _icon,
                    subject: _subject.text.trim(),
                    code: _code.text.trim(),
                    room: _room.text.trim(),
                    teacher: _teacher.text.trim(),
                    when: _whenText(),
                    badgeIcon: kind?.icon,
                    badge: (kind != null && alertDays != null)
                        ? '${kind.label} • ${countdownLabel(alertDays)}'
                        : null,
                  ),
                ),

                // ---- Details ----
                FadeSlideIn(
                  index: 1,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _label('Class details'),
                      _field(_code, 'Course code (e.g. CSIT284)',
                          Icons.tag_rounded,
                          caps: TextCapitalization.characters),
                      _field(_subject, 'Subject', Icons.menu_book_rounded),
                      _field(_room, 'Room', Icons.meeting_room_rounded),
                      _field(_teacher, 'Teacher', Icons.person_rounded),
                    ],
                  ),
                ),

                // ---- Days ----
                FadeSlideIn(
                  index: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _label(_editing ? 'Day' : 'Days'),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (var d = 1; d <= 6; d++)
                            FilterChip(
                              label: Text(dayNames[d - 1].substring(0, 3)),
                              selected: _slots.containsKey(d),
                              selectedColor: color.withOpacity(0.2),
                              checkmarkColor: color,
                              side: BorderSide(
                                color: _slots.containsKey(d)
                                    ? color
                                    : base.colorScheme.outlineVariant,
                              ),
                              onSelected: (_) => _editing
                                  ? _selectSingleDay(d)
                                  : _toggleDay(d),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 250),
                        child: Text(
                          dayHint,
                          key: ValueKey(dayHint),
                          style: TextStyle(
                              color: base.colorScheme.onSurfaceVariant),
                        ),
                      ),
                    ],
                  ),
                ),

                // ---- Times (one card per day) ----
                FadeSlideIn(
                  index: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _label(_editing ? 'Time' : 'Times'),
                      AnimatedSize(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeOut,
                        alignment: Alignment.topCenter,
                        child: Column(
                          children: [
                            for (final d in days)
                              FadeSlideIn(
                                key: ValueKey('slot$d'),
                                child: _DaySlotCard(
                                  dayName: dayNames[d - 1],
                                  slot: _slots[d]!,
                                  color: color,
                                  onPickStart: () => _pickTime(d, true),
                                  onPickEnd: () => _pickTime(d, false),
                                  onDuration: (m) => _setDuration(d, m),
                                  onCopyToAll: days.length > 1
                                      ? () => _copyToAll(d)
                                      : null,
                                ),
                              ),
                          ],
                        ),
                      ),
                      AnimatedSize(
                        duration: const Duration(milliseconds: 200),
                        child: _timeError == null
                            ? const SizedBox(width: double.infinity)
                            : Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(
                                  _timeError!,
                                  style: TextStyle(
                                      color: base.colorScheme.error),
                                ),
                              ),
                      ),
                    ],
                  ),
                ),

                // ---- Notes & heads-up ----
                FadeSlideIn(
                  index: 4,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _label('Notes'),
                      TextFormField(
                        controller: _notes,
                        minLines: 3,
                        maxLines: 6,
                        keyboardType: TextInputType.multiline,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: InputDecoration(
                          hintText:
                              'Topics to review, things to bring, reminders...',
                          filled: true,
                          alignLabelWithHint: true,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                      _label('Heads-up'),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          ChoiceChip(
                            label: const Text('None'),
                            selected: _alertType == null,
                            showCheckmark: false,
                            selectedColor: color.withOpacity(0.2),
                            side: BorderSide(
                              color: _alertType == null
                                  ? color
                                  : base.colorScheme.outlineVariant,
                            ),
                            onSelected: (_) => _setAlertType(null),
                          ),
                          for (final k in alertKinds)
                            ChoiceChip(
                              avatar: Icon(k.icon,
                                  size: 18,
                                  color: _alertType == k.key ? k.color : null),
                              label: Text(k.label),
                              selected: _alertType == k.key,
                              showCheckmark: false,
                              selectedColor: k.color.withOpacity(0.2),
                              side: BorderSide(
                                color: _alertType == k.key
                                    ? k.color
                                    : base.colorScheme.outlineVariant,
                              ),
                              onSelected: (_) => _setAlertType(k.key),
                            ),
                        ],
                      ),
                      AnimatedSize(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeOut,
                        child: (kind == null || _alertDate == null)
                            ? const SizedBox(width: double.infinity)
                            : Padding(
                                padding: const EdgeInsets.only(top: 12),
                                child: _DateCard(
                                  kind: kind,
                                  date: _alertDate!,
                                  days: alertDays ?? 0,
                                  onTap: _pickAlertDate,
                                ),
                              ),
                      ),
                    ],
                  ),
                ),

                // ---- Icon ----
                FadeSlideIn(
                  index: 5,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _label('Icon'),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          _Choice(
                            selected: _iconKey == null,
                            color: color,
                            icon: Icons.auto_awesome,
                            onTap: () => setState(() => _iconKey = null),
                          ),
                          for (final entry in classIcons.entries)
                            _Choice(
                              selected: _iconKey == entry.key,
                              color: color,
                              icon: entry.value,
                              onTap: () =>
                                  setState(() => _iconKey = entry.key),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _iconKey == null
                            ? 'Auto: picked from the subject name'
                            : 'Custom icon',
                        style: TextStyle(
                            color: base.colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),

                // ---- Color ----
                FadeSlideIn(
                  index: 6,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _label('Color'),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          _ColorDot(
                            color: colorForCourse(_code.text.trim()),
                            selected: _colorValue == null,
                            isAuto: true,
                            onTap: () => setState(() => _colorValue = null),
                          ),
                          for (final c in classColors)
                            _ColorDot(
                              color: c,
                              selected: _colorValue == colorToInt(c),
                              onTap: () => setState(
                                  () => _colorValue = colorToInt(c)),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _colorValue == null
                            ? 'Auto: based on the course code'
                            : 'Custom color',
                        style: TextStyle(
                            color: base.colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),
                FadeSlideIn(
                  index: 7,
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(54),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: _saving ? null : _save,
                      icon: _saving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child:
                                  CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.save_rounded),
                      label: Text(
                        _editing
                            ? 'Save changes'
                            : days.length > 1
                                ? 'Add to ${days.length} days'
                                : 'Add class',
                      ),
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

// ---------------------------------------------------------------------------

/// Start / end times (plus duration chips) for one day.
class _DaySlotCard extends StatelessWidget {
  final String dayName;
  final _Slot slot;
  final Color color;
  final VoidCallback onPickStart;
  final VoidCallback onPickEnd;
  final ValueChanged<int> onDuration;
  final VoidCallback? onCopyToAll;

  const _DaySlotCard({
    required this.dayName,
    required this.slot,
    required this.color,
    required this.onPickStart,
    required this.onPickEnd,
    required this.onDuration,
    this.onCopyToAll,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final duration = _min(slot.end) - _min(slot.start);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.04),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  dayName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Spacer(),
              if (onCopyToAll != null)
                TextButton.icon(
                  onPressed: onCopyToAll,
                  icon: const Icon(Icons.copy_all_rounded, size: 18),
                  label: const Text('Copy to all days'),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _TimeCard(
                  label: 'Starts',
                  icon: Icons.play_arrow_rounded,
                  time: slot.start,
                  color: color,
                  onTap: onPickStart,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Icon(Icons.arrow_forward_rounded, color: color),
              ),
              Expanded(
                child: _TimeCard(
                  label: 'Ends',
                  icon: Icons.flag_rounded,
                  time: slot.end,
                  color: color,
                  onTap: onPickEnd,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: Text(
              duration > 0
                  ? 'Duration: ${_durLabel(duration)}'
                  : 'End time must be after the start time',
              key: ValueKey(duration),
              style: TextStyle(
                color: duration > 0
                    ? theme.colorScheme.onSurfaceVariant
                    : theme.colorScheme.error,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final m in const [60, 90, 120, 180])
                ChoiceChip(
                  avatar: Icon(Icons.timer_outlined,
                      size: 16, color: duration == m ? color : null),
                  label: Text(_durLabel(m)),
                  selected: duration == m,
                  selectedColor: color.withOpacity(0.2),
                  showCheckmark: false,
                  side: BorderSide(
                    color: duration == m
                        ? color
                        : theme.colorScheme.outlineVariant,
                  ),
                  onSelected: (_) => onDuration(m),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PreviewCard extends StatelessWidget {
  final Color color;
  final IconData icon;
  final String subject;
  final String code;
  final String room;
  final String teacher;
  final String when;
  final IconData? badgeIcon;
  final String? badge;

  const _PreviewCard({
    required this.color,
    required this.icon,
    required this.subject,
    required this.code,
    required this.room,
    required this.teacher,
    required this.when,
    this.badgeIcon,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    final details = [code, room, teacher].where((s) => s.isNotEmpty).join(' • ');

    return AnimatedContainer(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOut,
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (child, anim) => ScaleTransition(
              scale: anim,
              child: child,
            ),
            child: CircleAvatar(
              key: ValueKey(icon.codePoint),
              radius: 28,
              backgroundColor: Colors.white.withOpacity(0.2),
              child: Icon(icon, color: Colors.white, size: 28),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  subject.isEmpty ? 'Your class name' : subject,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  details.isEmpty ? 'Course code • Room • Teacher' : details,
                  style: const TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 1),
                      child: Icon(Icons.schedule_rounded,
                          size: 14, color: Colors.white),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: AnimatedSize(
                        duration: const Duration(milliseconds: 250),
                        alignment: Alignment.topLeft,
                        child: Text(
                          when,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                if (badge != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.22),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (badgeIcon != null)
                          Icon(badgeIcon, size: 14, color: Colors.white),
                        const SizedBox(width: 4),
                        Text(
                          badge!,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DateCard extends StatelessWidget {
  final AlertKind kind;
  final DateTime date;
  final int days;
  final VoidCallback onTap;

  const _DateCard({
    required this.kind,
    required this.date,
    required this.days,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = formatDate(date);

    return Material(
      color: kind.color.withOpacity(0.1),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: kind.color.withOpacity(0.35)),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(kind.icon, color: kind.color, size: 28),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${kind.label} date',
                      style: TextStyle(
                        color: kind.color,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      transitionBuilder: (child, anim) => FadeTransition(
                        opacity: anim,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, 0.4),
                            end: Offset.zero,
                          ).animate(anim),
                          child: child,
                        ),
                      ),
                      child: Text(
                        text,
                        key: ValueKey(text),
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: kind.color,
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      days < 0 ? 'Already passed' : countdownLabel(days),
                      style: TextStyle(
                          color: theme.colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              Icon(Icons.edit_calendar_rounded, color: kind.color),
            ],
          ),
        ),
      ),
    );
  }
}

class _TimeCard extends StatefulWidget {
  final String label;
  final IconData icon;
  final TimeOfDay time;
  final Color color;
  final VoidCallback onTap;

  const _TimeCard({
    required this.label,
    required this.icon,
    required this.time,
    required this.color,
    required this.onTap,
  });

  @override
  State<_TimeCard> createState() => _TimeCardState();
}

class _TimeCardState extends State<_TimeCard> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final timeText = formatTime(widget.time);

    return AnimatedScale(
      scale: _down ? 0.95 : 1,
      duration: const Duration(milliseconds: 120),
      child: Material(
        color: widget.color.withOpacity(0.1),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: widget.color.withOpacity(0.35)),
        ),
        child: InkWell(
          onTapDown: (_) => setState(() => _down = true),
          onTapUp: (_) => setState(() => _down = false),
          onTapCancel: () => setState(() => _down = false),
          onTap: widget.onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(widget.icon, size: 18, color: widget.color),
                    const SizedBox(width: 4),
                    Text(
                      widget.label,
                      style: TextStyle(
                        color: widget.color,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  transitionBuilder: (child, anim) => FadeTransition(
                    opacity: anim,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.4),
                        end: Offset.zero,
                      ).animate(anim),
                      child: child,
                    ),
                  ),
                  child: Text(
                    timeText,
                    key: ValueKey(timeText),
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: widget.color,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Tap to change',
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  final bool selected;
  final Color color;
  final IconData icon;
  final VoidCallback onTap;

  const _Choice({
    required this.selected,
    required this.color,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          color: selected ? color : color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? color : Colors.transparent,
            width: 2,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: color.withOpacity(0.4),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [],
        ),
        child: AnimatedScale(
          scale: selected ? 1.15 : 1,
          duration: const Duration(milliseconds: 200),
          child: Icon(icon, color: selected ? Colors.white : color),
        ),
      ),
    );
  }
}

class _ColorDot extends StatelessWidget {
  final Color color;
  final bool selected;
  final bool isAuto;
  final VoidCallback onTap;

  const _ColorDot({
    required this.color,
    required this.selected,
    required this.onTap,
    this.isAuto = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: selected
                ? Theme.of(context).colorScheme.onSurface
                : Colors.transparent,
            width: 3,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: color.withOpacity(0.5),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [],
        ),
        child: AnimatedScale(
          scale: selected || isAuto ? 1 : 0,
          duration: const Duration(milliseconds: 200),
          child: Icon(
            isAuto && !selected ? Icons.auto_awesome : Icons.check_rounded,
            color: Colors.white,
            size: 20,
          ),
        ),
      ),
    );
  }
}