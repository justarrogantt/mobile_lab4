import 'package:flutter/material.dart';

import '../models/event.dart';

class CalendarState {
  CalendarState({required this.selectedDate, required Iterable<Event> events})
    : events = List.unmodifiable(events);

  final DateTime selectedDate;
  final List<Event> events;

  List<Event> get dayEvents => events
      .where((event) => DateUtils.isSameDay(event.start, selectedDate))
      .toList();

  Set<DateTime> get eventDates => {
    for (final event in events) DateUtils.dateOnly(event.start),
  };

  CalendarState copyWith({DateTime? selectedDate, Iterable<Event>? events}) {
    return CalendarState(
      selectedDate: selectedDate ?? this.selectedDate,
      events: events ?? this.events,
    );
  }
}
