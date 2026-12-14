import 'package:flutter/material.dart';

enum EventCategory {
  none('Без категории'),
  study('Учёба', Color(0xFF7545D9)),
  work('Работа', Color(0xFF176B58)),
  personal('Личное', Color(0xFF9A4F24));

  const EventCategory(this.label, [this.color]);

  final String label;
  final Color? color;
}

class Event {
  final String id;
  final String title;
  final DateTime start;
  final DateTime? end;
  final EventCategory category;

  Event({
    required this.id,
    required this.title,
    required this.start,
    this.end,
    this.category = EventCategory.none,
  });
}
