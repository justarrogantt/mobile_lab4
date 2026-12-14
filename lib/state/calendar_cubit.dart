import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/event.dart';
import 'calendar_state.dart';

class CalendarCubit extends Cubit<CalendarState> {
  CalendarCubit()
    : super(
        CalendarState(
          selectedDate: DateUtils.dateOnly(DateTime.now()),
          events: [
            Event(
              id: '1',
              title: 'Лабораторная работа',
              start: DateTime(2026, 11, 5, 9),
              end: DateTime(2026, 11, 5, 10, 30),
              category: EventCategory.study,
            ),
            Event(
              id: '2',
              title: 'Прогулка',
              start: DateTime(2026, 11, 5, 16),
              end: DateTime(2026, 11, 5, 17),
              category: EventCategory.personal,
            ),
          ],
        ),
      );

  int _nextEventId = 3;

  void selectDate(DateTime date) {
    emit(state.copyWith(selectedDate: DateUtils.dateOnly(date)));
  }

  void changeMonth(int offset) {
    final date = state.selectedDate;
    selectDate(DateTime(date.year, date.month + offset));
  }

  void goToToday() => selectDate(DateTime.now());

  Event newEvent() => Event(
    id: '${_nextEventId++}',
    title: '',
    start: state.selectedDate.copyWith(hour: 9),
  );

  void saveEvent(Event event) {
    final events = [...state.events];
    final index = events.indexWhere((item) => item.id == event.id);
    if (index == -1) {
      events.add(event);
    } else {
      events[index] = event;
    }

    emit(
      state.copyWith(
        selectedDate: DateUtils.dateOnly(event.start),
        events: events,
      ),
    );
  }

  void deleteEvent(String id) {
    emit(state.copyWith(events: state.events.where((event) => event.id != id)));
  }
}
