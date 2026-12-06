import 'package:medical_domain/medical_domain.dart';

/// Prepared presentation values. No inference of units, identity or references.
final class TrendPoint {
  const TrendPoint(
    this.date,
    this.value,
    this.raw, {
    this.detail = '',
    this.position,
  });
  final CalendarDate date;
  final double value;
  final String raw, detail;
  final ReferencePosition? position;
}

enum ContextKind { medication, illness, hospitalization, weight, travel }

final class ContextEvent {
  const ContextEvent({
    required this.id,
    required this.name,
    required this.start,
    required this.kind,
    this.end,
    this.detail = '',
  });
  final String id, name, detail;
  final CalendarDate start;
  final CalendarDate? end;
  final ContextKind kind;
}

final class ContextChartData {
  const ContextChartData({
    this.points = const [],
    this.dates = const [],
    this.events = const [],
    this.weight = const [],
    this.low,
    this.high,
    this.unit = '',
    this.reference = '',
  });
  final List<TrendPoint> points, weight;
  final List<CalendarDate> dates;
  final List<ContextEvent> events;
  final double? low, high;
  final String unit, reference;
}

DateTime chartDate(CalendarDate date) =>
    DateTime.utc(date.year, date.month, date.day);
