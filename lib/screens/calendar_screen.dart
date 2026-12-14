import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/event.dart';
import '../state/calendar_cubit.dart';
import '../state/calendar_state.dart';
import '../widgets/event_form.dart';

class CalendarScreen extends StatelessWidget {
  const CalendarScreen({super.key});

  static const _months = [
    ('Январь', 'января'),
    ('Февраль', 'февраля'),
    ('Март', 'марта'),
    ('Апрель', 'апреля'),
    ('Май', 'мая'),
    ('Июнь', 'июня'),
    ('Июль', 'июля'),
    ('Август', 'августа'),
    ('Сентябрь', 'сентября'),
    ('Октябрь', 'октября'),
    ('Ноябрь', 'ноября'),
    ('Декабрь', 'декабря'),
  ];
  static const _weekdays = [
    'понедельник',
    'вторник',
    'среда',
    'четверг',
    'пятница',
    'суббота',
    'воскресенье',
  ];
  Future<void> _openEventForm(BuildContext context, [Event? event]) async {
    final cubit = context.read<CalendarCubit>();
    final draft = event ?? cubit.newEvent();
    final saved = await showModalBottomSheet<Event>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (context) => EventForm(event: draft, editing: event != null),
    );
    if (context.mounted && saved != null) cubit.saveEvent(saved);
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<CalendarCubit, CalendarState>(builder: _buildCalendar);

  Widget _buildCalendar(BuildContext context, CalendarState state) {
    final cubit = context.read<CalendarCubit>();
    final colors = Theme.of(context).colorScheme;
    final selectedDate = state.selectedDate;
    final year = selectedDate.year;
    final month = selectedDate.month;
    final (monthName, monthInDate) = _months[month - 1];
    final firstDayOffset = DateTime(year, month).weekday - DateTime.monday;
    final daysInMonth = DateUtils.getDaysInMonth(year, month);
    final weekday = _weekdays[selectedDate.weekday - DateTime.monday];
    final dayEvents = state.dayEvents;
    final eventDates = state.eventDates;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Календарь',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          TextButton(onPressed: cubit.goToToday, child: const Text('Сегодня')),
          const SizedBox(width: 12),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEventForm(context),
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Событие'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
              children: [
                Text(
                  'Всё важное — в одном месте',
                  style: TextStyle(color: colors.onSurfaceVariant),
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: colors.outlineVariant.withValues(alpha: 0.5),
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '$monthName $year',
                              style: const TextStyle(
                                fontSize: 21,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () => cubit.changeMonth(-1),
                            tooltip: 'Предыдущий месяц',
                            icon: const Icon(Icons.chevron_left_rounded),
                          ),
                          IconButton(
                            onPressed: () => cubit.changeMonth(1),
                            tooltip: 'Следующий месяц',
                            icon: const Icon(Icons.chevron_right_rounded),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          for (final day in [
                            'Пн',
                            'Вт',
                            'Ср',
                            'Чт',
                            'Пт',
                            'Сб',
                            'Вс',
                          ])
                            Expanded(
                              child: Center(
                                child: Text(
                                  day,
                                  style: TextStyle(
                                    color: colors.onSurfaceVariant,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: firstDayOffset + daysInMonth,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 7,
                              mainAxisSpacing: 6,
                              crossAxisSpacing: 3,
                              mainAxisExtent: 48,
                            ),
                        itemBuilder: (context, index) {
                          if (index < firstDayOffset) {
                            return const SizedBox.shrink();
                          }
                          final day = index - firstDayOffset + 1;
                          final date = DateTime(year, month, day);
                          return _DayCell(
                            day: day,
                            dateLabel: '$day $monthInDate $year',
                            selected: day == selectedDate.day,
                            hasEvents: eventDates.contains(date),
                            onTap: () => cubit.selectDate(date),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${selectedDate.day} $monthInDate, $weekday',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: colors.primaryContainer,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'Событий: ${dayEvents.length}',
                        style: TextStyle(
                          fontSize: 12,
                          color: colors.onPrimaryContainer,
                        ),
                      ),
                    ),
                  ],
                ),
                if (dayEvents.isNotEmpty) const SizedBox(height: 16),
                for (final event in dayEvents)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _eventCard(context, event),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _eventCard(BuildContext context, Event event) {
    final category = event.category;
    final color = category.color ?? Theme.of(context).colorScheme.primary;
    final localizations = MaterialLocalizations.of(context);
    final start = localizations.formatTimeOfDay(
      TimeOfDay.fromDateTime(event.start),
      alwaysUse24HourFormat: true,
    );

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _openEventForm(context, event),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 18, 4, 18),
          child: Row(
            children: [
              Column(
                children: [
                  Text(
                    start,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  if (event.end case final end?) ...[
                    const SizedBox(height: 4),
                    Text(
                      localizations.formatTimeOfDay(
                        TimeOfDay.fromDateTime(end),
                        alwaysUse24HourFormat: true,
                      ),
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(width: 16),
              Container(width: 3, height: 44, color: color),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.title,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    if (category != EventCategory.none)
                      Text(
                        category.label,
                        style: TextStyle(fontSize: 12, color: color),
                      ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Удалить событие',
                onPressed: () =>
                    context.read<CalendarCubit>().deleteEvent(event.id),
                icon: const Icon(Icons.delete_outline_rounded, size: 20),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.dateLabel,
    required this.selected,
    required this.hasEvents,
    required this.onTap,
  });

  final int day;
  final String dateLabel;
  final bool selected;
  final bool hasEvents;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final foreground = selected ? colors.onPrimary : colors.onSurface;
    return Semantics(
      selected: selected,
      button: true,
      label: '$dateLabel${hasEvents ? ', есть события' : ''}',
      excludeSemantics: true,
      child: Material(
        color: selected ? colors.primary : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '$day',
                style: TextStyle(
                  color: foreground,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                width: 4,
                height: 4,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: hasEvents
                      ? (selected ? colors.onPrimary : colors.primary)
                      : Colors.transparent,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
