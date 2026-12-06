import 'package:medical_domain/medical_domain.dart';

/// Older records and the sample can still use a date-only column.
typedef HistoryVisit = ({
  CalendarDate date,
  String? id,
  String? source,
  int? minuteOfDay,
});

String historyVisitTime(HistoryVisit visit) {
  final minute = visit.minuteOfDay;
  if (minute == null) return '';
  return '${(minute ~/ 60).toString().padLeft(2, '0')}:${(minute % 60).toString().padLeft(2, '0')}';
}

/// Presentation data. Medical identity and compatibility are resolved upstream.
final class HistoryPoint {
  const HistoryPoint({
    required this.date,
    required this.value,
    this.unit = '',
    this.reference = '',
    this.source = '',
    this.status = '',
    this.details = '',
    this.visitId,
    this.visitMinuteOfDay,
  });
  final CalendarDate date;
  final String? visitId;
  final int? visitMinuteOfDay;
  HistoryVisit get visit => (
    date: date,
    id: visitId,
    source: visitId == null ? null : source,
    minuteOfDay: visitMinuteOfDay,
  );
  final String value, unit, reference, source, status, details;
}

final class HistoryRow {
  const HistoryRow({
    required this.id,
    required this.name,
    required this.group,
    required this.points,
    this.context = '',
  });
  final String id, name, group, context;
  final List<HistoryPoint> points;
}

enum HistoryEventKind { medication, illness, complaint, measurement }

final class HistoryEvent {
  const HistoryEvent({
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
  final HistoryEventKind kind;
}

final class HistoryData {
  const HistoryData({
    required this.rows,
    this.events = const [],
    this.isDemo = false,
  });
  final List<HistoryRow> rows;
  final List<HistoryEvent> events;
  final bool isDemo;
}

DateTime historyDate(CalendarDate date) =>
    DateTime.utc(date.year, date.month, date.day);

/// Immutable export boundary: changing live filters while the platform dialog is
/// open cannot widen the report or add newly arriving records.
final class HistoryPrintSnapshot {
  HistoryPrintSnapshot({
    required Iterable<HistoryRow> rows,
    required Iterable<CalendarDate> dates,
    Iterable<HistoryVisit>? visits,
    required Iterable<HistoryEvent> events,
    required this.period,
    required this.isDemo,
    this.profile = '',
  }) : rows = List.unmodifiable(rows),
       dates = List.unmodifiable(dates),
       visits = List.unmodifiable(
         visits ??
             dates.map(
               (date) =>
                   (date: date, id: null, source: null, minuteOfDay: null),
             ),
       ),
       events = List.unmodifiable(events);
  final List<HistoryRow> rows;
  final List<CalendarDate> dates;
  final List<HistoryVisit> visits;
  final List<HistoryEvent> events;
  final ReportPeriod period;
  final bool isDemo;
  final String profile;
}

typedef HistoryPdfExporter = Future<bool> Function(
  HistoryPrintSnapshot snapshot,
  String language,
  bool share,
);
