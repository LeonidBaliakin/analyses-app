import 'package:flutter/foundation.dart';
import 'package:medical_domain/medical_domain.dart';

import 'history_models.dart';

enum HistoryPeriod { latest, recent, all, custom }

final class HistoryViewModel extends ChangeNotifier {
  HistoryViewModel(
    this._data, {
    required this.today,
    ReportPeriod? period,
    this.allPeriod,
    List<String>? preferences,
    this.savePreferences,
  }) : _period = period {
    if (period != null) periodKind = HistoryPeriod.custom;
    if (preferences != null && preferences.length >= 5) {
      final [periodName, start, end, events, rotation, ...ids] = preferences;
      final kind = HistoryPeriod.values
          .where((v) => v.name == periodName)
          .firstOrNull;
      if (kind == HistoryPeriod.custom) {
        _setCustomPeriod(
          start.replaceFirst('from:', ''),
          end.replaceFirst('to:', ''),
        );
        if (invalidPeriod) _selectPeriod(HistoryPeriod.all);
      } else if (kind != null) {
        _selectPeriod(kind);
      }
      showEvents = events == 'events';
      manualRotation = rotation;
      _selected.addAll(
        ids.where((id) => id.startsWith('row:')).map((id) => id.substring(4)),
      );
    }
    addListener(_remember);
  }

  final ValueChanged<List<String>>? savePreferences;
  String manualRotation = 'auto';

  void setManualRotation(String value) {
    if (manualRotation == value) return;
    manualRotation = value;
    _remember();
  }

  void _remember() {
    if (invalidPeriod) return;
    savePreferences?.call([
      periodKind.name,
      'from:${period.start}',
      'to:${period.end}',
      showEvents ? 'events' : 'no-events',
      manualRotation,
      ..._selected.map((id) => 'row:$id'),
    ]);
  }

  HistoryData _data;
  HistoryData get data => _data;
  final CalendarDate today;

  /// Explicit bounds of a supplied snapshot, including events before its first
  /// sample. Reset must keep the snapshot's complete permitted period.
  final ReportPeriod? allPeriod;
  ReportPeriod? _period;
  HistoryPeriod periodKind = HistoryPeriod.all;
  bool invalidPeriod = false, showEvents = false;
  String query = '';
  String? group;
  final Set<String> _selected = {};
  List<HistoryVisit>? _visits;
  Set<String> get selected => Set.unmodifiable(_selected);
  List<HistoryVisit> get allVisits => _visits ??=
      (_data.rows
          .expand((row) => row.points)
          .map((p) => p.visit)
          .toSet()
          .toList()
        ..sort((a, b) {
          final day = a.date.compareTo(b.date);
          if (day != 0) return day;
          final time = (a.minuteOfDay ?? -1).compareTo(b.minuteOfDay ?? -1);
          if (time != 0) return time;
          return (a.id ?? '').compareTo(b.id ?? '');
        }));
  List<CalendarDate> get allDates =>
      allVisits.map((v) => v.date).toSet().toList();
  ReportPeriod get period =>
      _period ??
      allPeriod ??
      ReportPeriod(
        allVisits.firstOrNull?.date ?? today,
        allVisits.lastOrNull?.date ?? today,
      );
  List<HistoryVisit> get visits => switch (periodKind) {
    HistoryPeriod.latest => allVisits.reversed.take(1).toList(),
    HistoryPeriod.recent =>
      allVisits.reversed.take(2).toList().reversed.toList(),
    _ => allVisits.where((v) => period.includes(v.date)).toList(),
  };
  List<CalendarDate> get dates => visits.map((v) => v.date).toSet().toList();
  List<String> get groups => _data.rows.map((r) => r.group).toSet().toList();
  List<HistoryRow> get suggestions {
    final words = query
        .toLowerCase()
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty);
    return _data.rows
        .where(
          (r) => words.every(
            '${r.name} ${r.context} ${r.group}'.toLowerCase().contains,
          ),
        )
        .toList();
  }

  List<HistoryRow> get rows {
    final visible = visits.toSet();
    return _data.rows
        .where(
          (r) =>
              (group == null || r.group == group) &&
              (_selected.isEmpty || _selected.contains(r.id)) &&
              r.points.any((p) => visible.contains(p.visit)),
        )
        .toList();
  }

  List<HistoryEvent> get events =>
      (_data.events
          .where(
            (e) =>
                e.start.compareTo(period.end) <= 0 &&
                (e.end == null
                    ? e.kind == HistoryEventKind.medication ||
                          period.includes(e.start)
                    : e.end!.compareTo(period.start) >= 0),
          )
          .toList()
        ..sort((a, b) => b.start.compareTo(a.start)));
  List<HistoryPoint> points(HistoryRow row, CalendarDate date) =>
      row.points.where((p) => p.date == date).toList();
  List<HistoryPoint> visitPoints(HistoryRow row, HistoryVisit visit) =>
      row.points.where((p) => p.visit == visit).toList();

  HistoryPrintSnapshot printSnapshot({String profile = ''}) {
    final visible = visits.toSet();
    return HistoryPrintSnapshot(
      rows: [
        for (final row in rows)
          HistoryRow(
            id: row.id,
            name: row.name,
            group: row.group,
            context: row.context,
            points: List.unmodifiable(
              row.points.where((p) => visible.contains(p.visit)),
            ),
          ),
      ],
      dates: dates,
      visits: visits,
      events: showEvents ? events : const [],
      period: period,
      isDemo: data.isDemo,
      profile: profile,
    );
  }

  void updateData(HistoryData value) {
    _data = value;
    _visits = null;
    // An update must not widen an explicitly selected report to all records
    // when the selected record disappears. Reset remains an explicit action.
    if (!groups.contains(group)) group = null;
    if (periodKind != HistoryPeriod.custom) _selectPeriod(periodKind);
    notifyListeners();
  }

  void setQuery(String value) {
    query = value;
    notifyListeners();
  }

  void select(String id) {
    if (!_data.rows.any((r) => r.id == id)) return;
    if (!_selected.remove(id)) _selected.add(id);
    notifyListeners();
  }

  void selectGroup(String? value) {
    group = value;
    notifyListeners();
  }

  void toggleEvents() {
    showEvents = !showEvents;
    notifyListeners();
  }

  void _selectPeriod(HistoryPeriod value) {
    final values = allVisits;
    periodKind = value;
    invalidPeriod = false;
    _period = values.isEmpty || value == HistoryPeriod.all
        ? null
        : ReportPeriod(
            value == HistoryPeriod.latest
                ? values.last.date
                : values[values.length > 1 ? values.length - 2 : 0].date,
            values.last.date,
          );
  }

  void selectPeriod(HistoryPeriod value) {
    if (value == HistoryPeriod.custom) return;
    _selectPeriod(value);
    notifyListeners();
  }

  void _setCustomPeriod(String start, String end) {
    try {
      _period = ReportPeriod(
        CalendarDate.parse(start),
        CalendarDate.parse(end),
      );
      periodKind = HistoryPeriod.custom;
      invalidPeriod = false;
    } on Exception {
      invalidPeriod = true;
    }
  }

  void setPeriod(String start, String end) {
    _setCustomPeriod(start, end);
    notifyListeners();
  }

  void dismissPeriodError() {
    invalidPeriod = false;
    notifyListeners();
  }

  void reset() {
    _selected.clear();
    group = null;
    query = '';
    _selectPeriod(HistoryPeriod.all);
    notifyListeners();
  }
}
