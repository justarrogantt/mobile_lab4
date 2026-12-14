import 'package:flutter/material.dart';

import '../models/event.dart';

class EventForm extends StatefulWidget {
  const EventForm({super.key, required this.event, required this.editing});

  final Event event;
  final bool editing;

  @override
  State<EventForm> createState() => _EventFormState();
}

class _EventFormState extends State<EventForm> {
  final _titleField = GlobalKey<FormFieldState<String>>();
  late DateTime _date = DateUtils.dateOnly(widget.event.start);
  late TimeOfDay _start = TimeOfDay.fromDateTime(widget.event.start);
  late TimeOfDay? _end = switch (widget.event.end) {
    final end? => TimeOfDay.fromDateTime(end),
    null => null,
  };
  late EventCategory _category = widget.event.category;

  DateTime _atTime(TimeOfDay time) =>
      _date.copyWith(hour: time.hour, minute: time.minute);

  bool get _invalidEnd {
    final end = _end;
    return end != null && !_atTime(end).isAfter(_atTime(_start));
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(_date.year - 100),
      lastDate: DateTime(_date.year + 100, 12, 31),
    );
    if (date != null && mounted) setState(() => _date = date);
  }

  Future<void> _pickTime({bool isEnd = false}) async {
    final time = await showTimePicker(
      context: context,
      initialTime: isEnd ? _end ?? _start : _start,
    );
    if (time == null || !mounted) return;

    setState(() {
      if (isEnd) {
        _end = time;
      } else {
        _start = time;
      }
    });
  }

  void _save() {
    final titleField = _titleField.currentState!;
    if (!titleField.validate() || _invalidEnd) return;

    final end = _end;
    Navigator.pop(
      context,
      Event(
        id: widget.event.id,
        title: titleField.value!.trim(),
        start: _atTime(_start),
        end: end == null ? null : _atTime(end),
        category: _category,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    final end = _end;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        24,
        4,
        24,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.editing ? 'Редактировать событие' : 'Новое событие',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                tooltip: 'Закрыть',
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          const SizedBox(height: 24),
          TextFormField(
            key: _titleField,
            initialValue: widget.event.title,
            textCapitalization: TextCapitalization.sentences,
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Введите название'
                : null,
            decoration: const InputDecoration(
              labelText: 'Название события',
              prefixIcon: Icon(Icons.edit_outlined),
            ),
          ),
          const SizedBox(height: 16),
          _field(
            Icons.calendar_today_outlined,
            'Дата',
            localizations.formatCompactDate(_date),
            _pickDate,
          ),
          _field(
            Icons.schedule_rounded,
            'Начало',
            localizations.formatTimeOfDay(_start, alwaysUse24HourFormat: true),
            _pickTime,
          ),
          _field(
            Icons.timelapse_rounded,
            'Окончание',
            end == null
                ? 'Не указано'
                : localizations.formatTimeOfDay(
                    end,
                    alwaysUse24HourFormat: true,
                  ),
            () => _pickTime(isEnd: true),
            trailing: end == null
                ? null
                : IconButton(
                    onPressed: () => setState(() => _end = null),
                    tooltip: 'Убрать время окончания',
                    icon: const Icon(Icons.close_rounded),
                  ),
          ),
          if (_invalidEnd)
            Text(
              'Окончание должно быть позже начала',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          const SizedBox(height: 12),
          DropdownButtonFormField<EventCategory>(
            initialValue: _category,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Категория',
              prefixIcon: Icon(Icons.sell_outlined),
            ),
            items: [
              for (final category in EventCategory.values)
                DropdownMenuItem(
                  value: category,
                  child: Text(
                    category.label,
                    style: TextStyle(color: category.color),
                  ),
                ),
            ],
            onChanged: (category) => _category = category ?? EventCategory.none,
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            style: FilledButton.styleFrom(padding: const EdgeInsets.all(16)),
            onPressed: _save,
            icon: const Icon(Icons.check_rounded),
            label: const Text('Сохранить'),
          ),
        ],
      ),
    );
  }

  Widget _field(
    IconData icon,
    String label,
    String value,
    VoidCallback onTap, {
    Widget? trailing,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon),
      title: Text(label),
      subtitle: Text(value),
      trailing: trailing ?? const Icon(Icons.chevron_right_rounded),
      onTap: onTap,
    );
  }
}
