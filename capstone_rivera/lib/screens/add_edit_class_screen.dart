import 'package:flutter/material.dart';
import '../models/class_session.dart';
import '../services/schedule_store.dart';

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
  late int _weekday;
  late TimeOfDay _start;
  late TimeOfDay _end;
  bool _saving = false;
  String? _timeError;

  bool get _editing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _code = TextEditingController(text: e?.code ?? '');
    _subject = TextEditingController(text: e?.subject ?? '');
    _room = TextEditingController(text: e?.room ?? '');
    _teacher = TextEditingController(text: e?.teacher ?? '');
    _weekday = e?.weekday ?? DateTime.monday;
    _start = e?.start ?? const TimeOfDay(hour: 8, minute: 0);
    _end = e?.end ?? const TimeOfDay(hour: 9, minute: 0);
  }

  @override
  void dispose() {
    _code.dispose();
    _subject.dispose();
    _room.dispose();
    _teacher.dispose();
    super.dispose();
  }

  Future<void> _pickTime(bool isStart) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isStart ? _start : _end,
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _start = picked;
      } else {
        _end = picked;
      }
      _timeError = null;
    });
  }

  Future<void> _save() async {
    var valid = _formKey.currentState!.validate();
    final startM = _start.hour * 60 + _start.minute;
    final endM = _end.hour * 60 + _end.minute;
    if (endM <= startM) {
      setState(() => _timeError = 'End time must be after start time');
      valid = false;
    }
    if (!valid) return;

    setState(() => _saving = true);
    final session = ClassSession(
      id: widget.existing?.id ?? '',
      code: _code.text.trim(),
      subject: _subject.text.trim(),
      room: _room.text.trim(),
      teacher: _teacher.text.trim(),
      weekday: _weekday,
      start: _start,
      end: _end,
    );

    try {
      if (_editing) {
        await scheduleStore.update(session);
      } else {
        await scheduleStore.add(session);
      }
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Save failed: $e')));
    }
  }

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Required' : null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_editing ? 'Edit class' : 'Add class')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _code,
              decoration: const InputDecoration(
                  labelText: 'Course code (e.g. CSIT284)',
                  border: OutlineInputBorder()),
              validator: _required,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _subject,
              decoration: const InputDecoration(
                  labelText: 'Subject', border: OutlineInputBorder()),
              validator: _required,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _room,
              decoration: const InputDecoration(
                  labelText: 'Room', border: OutlineInputBorder()),
              validator: _required,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _teacher,
              decoration: const InputDecoration(
                  labelText: 'Teacher', border: OutlineInputBorder()),
              validator: _required,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              value: _weekday,
              decoration: const InputDecoration(
                  labelText: 'Day', border: OutlineInputBorder()),
              items: [
                for (var d = 1; d <= 6; d++)
                  DropdownMenuItem(value: d, child: Text(dayNames[d - 1])),
              ],
              onChanged: (v) => setState(() => _weekday = v ?? _weekday),
            ),
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.schedule),
                    title: const Text('Start time'),
                    trailing: Text(formatTime(_start)),
                    onTap: () => _pickTime(true),
                  ),
                  ListTile(
                    leading: const Icon(Icons.schedule),
                    title: const Text('End time'),
                    trailing: Text(formatTime(_end)),
                    onTap: () => _pickTime(false),
                  ),
                ],
              ),
            ),
            if (_timeError != null)
              Padding(
                padding: const EdgeInsets.only(top: 8, left: 4),
                child: Text(_timeError!,
                    style: TextStyle(
                        color: Theme.of(context).colorScheme.error)),
              ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.save),
              label: Text(_editing ? 'Save changes' : 'Add class'),
            ),
          ],
        ),
      ),
    );
  }
}