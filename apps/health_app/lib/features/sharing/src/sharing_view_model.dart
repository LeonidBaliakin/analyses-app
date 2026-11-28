import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:medical_domain/medical_domain.dart';

import '../../history/history.dart';
import 'access_models.dart';

/// Device-only demonstration. This model has no network and grants no rights.
final class SharingViewModel extends ChangeNotifier {
  SharingViewModel({CalendarDate? today}) : today = today ?? _today();
  static CalendarDate _today() {
    final d = DateTime.now();
    return CalendarDate(d.year, d.month, d.day);
  }

  final CalendarDate today;
  int duration = 0, scope = 0, period = 0;
  bool events = false;
  String from = '', to = '';
  final Set<int> _groups = {};
  Set<int> get groups => Set.unmodifiable(_groups);
  late final List<DemoAccessEntry> _entries = [
    DemoAccessEntry(
      id: 'out-1',
      name: 'Петрова Е. В., эндокринолог',
      status: AccessStatus.open,
      opened: CalendarDate(2026, 3, 14),
      lastViewed: '06.10.26, 18:42',
    ),
    DemoAccessEntry(
      id: 'out-2',
      name: '',
      status: AccessStatus.expired,
      opened: CalendarDate(2026, 8, 2),
      permanent: false,
      lastViewed: '02.08.26, 10:15',
    ),
    DemoAccessEntry(
      id: 'out-3',
      name: '',
      relation: 'mother',
      status: AccessStatus.closed,
      opened: CalendarDate(2026, 6, 1),
      lastViewed: '20.06.26, 21:03',
    ),
    DemoAccessEntry(
      id: 'in-1',
      name: 'Иванов А.',
      relation: 'patient',
      incoming: true,
      status: AccessStatus.open,
      opened: CalendarDate(2026, 10, 6),
      lastAnalysis: '06.10.26',
    ),
    DemoAccessEntry(
      id: 'in-2',
      name: 'Белова К.',
      relation: 'mother',
      incoming: true,
      status: AccessStatus.open,
      opened: CalendarDate(2026, 6, 1),
      lastAnalysis: '21.10.26',
    ),
    DemoAccessEntry(
      id: 'in-3',
      name: 'Сергеева М.',
      relation: 'patient',
      incoming: true,
      status: AccessStatus.closed,
      opened: CalendarDate(2026, 9, 14),
      closed: CalendarDate(2026, 9, 21),
    ),
    DemoAccessEntry(
      id: 'in-4',
      name: 'Орлов Д.',
      relation: 'patient',
      incoming: true,
      status: AccessStatus.closed,
      opened: CalendarDate(2026, 7, 2),
      closed: CalendarDate(2026, 8, 2),
    ),
  ];
  List<DemoAccessEntry> entries({required bool incoming}) =>
      List.unmodifiable(_entries.where((e) => e.incoming == incoming));
  void _change(String id, AccessStatus status) {
    final i = _entries.indexWhere((e) => e.id == id);
    if (i < 0) return;
    final old = _entries[i];
    if (status == AccessStatus.open && (old.incoming || !old.permanent)) return;
    if (status == AccessStatus.requested &&
        (!old.incoming || old.status == AccessStatus.open)) {
      return;
    }
    if (status == AccessStatus.closed &&
        (old.incoming || old.status != AccessStatus.open)) {
      return;
    }
    _entries[i] = old.withStatus(status, today);
    notifyListeners();
  }

  void closeAccess(String id) => _change(id, AccessStatus.closed);
  void reopenAccess(String id) => _change(id, AccessStatus.open);
  void requestAccess(String id) => _change(id, AccessStatus.requested);
  void selectDuration(int value) {
    if (value < 0 || value > 2) return;
    duration = value;
    notifyListeners();
  }

  void selectScope(int value) {
    if (value < 0 || value > 2) return;
    scope = value;
    notifyListeners();
  }

  void selectPeriod(int value) {
    if (value < 0 || value > 3) return;
    period = value;
    notifyListeners();
  }

  void setFrom(String value) {
    from = value;
    notifyListeners();
  }

  void setTo(String value) {
    to = value;
    notifyListeners();
  }

  void includeEvents(bool value) {
    events = value;
    notifyListeners();
  }

  void selectGroup(int value) {
    if (!_groups.remove(value)) _groups.add(value);
    notifyListeners();
  }

  bool get validPeriod {
    if (period != 3) return true;
    try {
      return CalendarDate.parse(from).compareTo(CalendarDate.parse(to)) <= 0;
    } catch (_) {
      return false;
    }
  }

  /// Reserved .invalid address: the QR can be decoded but cannot expose data.
  String? get demoLink {
    if (!validPeriod) return null;
    final groups = _groups.toList()..sort();
    final canonical = jsonEncode([
      duration,
      scope,
      period,
      events,
      from,
      to,
      groups,
    ]);
    var hash = 0x811c9dc5;
    for (final b in utf8.encode(canonical)) {
      hash = ((hash ^ b) * 0x01000193) & 0xffffffff;
    }
    return 'https://orange-health.invalid/demo/${hash.toRadixString(36).toUpperCase()}';
  }

  ReportPeriod previewPeriod(HistoryData source) {
    if (period == 3 && validPeriod) {
      return ReportPeriod(CalendarDate.parse(from), CalendarDate.parse(to));
    }
    if (period == 1 || period == 2) {
      final start = DateTime.utc(
        today.year,
        today.month,
        today.day,
      ).subtract(Duration(days: period == 1 ? 30 : 180));
      return ReportPeriod(
        CalendarDate(start.year, start.month, start.day),
        today,
      );
    }
    final dates = [
      ...source.rows.expand((r) => r.points).map((p) => p.date),
      if (events)
        for (final event in source.events) ...[
          event.start,
          if (event.end != null) event.end!,
        ],
    ]..sort();
    return ReportPeriod(dates.firstOrNull ?? today, dates.lastOrNull ?? today);
  }

  HistoryData preview(HistoryData source) {
    if (!validPeriod) return const HistoryData(rows: [], isDemo: true);
    CalendarDate? lower, upper;
    if (period == 3) {
      lower = CalendarDate.parse(from);
      upper = CalendarDate.parse(to);
    } else if (period == 1 || period == 2) {
      final start = DateTime.utc(
        today.year,
        today.month,
        today.day,
      ).subtract(Duration(days: period == 1 ? 30 : 180));
      lower = CalendarDate(start.year, start.month, start.day);
      upper = today;
    }
    bool includes(CalendarDate d) =>
        (lower == null || d.compareTo(lower) >= 0) &&
        (upper == null || d.compareTo(upper) <= 0);
    final rows = <HistoryRow>[];
    for (final row in source.rows) {
      final system = int.tryParse(row.id.split('-').first);
      if (scope == 2 && !_groups.contains(system)) continue;
      final points = row.points.where((p) => includes(p.date)).toList()
        ..sort((a, b) => a.date.compareTo(b.date));
      if (points.isEmpty) continue;
      if (scope == 1 &&
          !points
              .where((p) => p.date == points.last.date)
              .any((p) => ['high', 'low'].contains(p.status))) {
        continue;
      }
      rows.add(
        HistoryRow(
          id: row.id,
          name: row.name,
          group: row.group,
          context: row.context,
          points: List.unmodifiable(points),
        ),
      );
    }
    return HistoryData(
      rows: List.unmodifiable(rows),
      isDemo: true,
      events: events
          ? List.unmodifiable(
              source.events.where(
                (e) =>
                    (upper == null || e.start.compareTo(upper) <= 0) &&
                    (lower == null ||
                        (e.end ?? e.start).compareTo(lower) >= 0 ||
                        e.kind == HistoryEventKind.medication && e.end == null),
              ),
            )
          : const [],
    );
  }
}
