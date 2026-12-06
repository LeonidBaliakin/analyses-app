import 'package:medical_domain/medical_domain.dart';

import '../features/charts/charts.dart';
import 'demo_catalog.dart';

CalendarDate demoCalendarDate(String text) {
  if (text.contains('-')) return CalendarDate.parse(text);
  final p = text.split('.').map(int.parse).toList();
  return CalendarDate(p[2] < 100 ? 2000 + p[2] : p[2], p[1], p[0]);
}

ContextChartData demoContextChart(DemoCatalog catalog, {DemoResult? result}) =>
    ContextChartData(
      dates: catalog.dates.map(demoCalendarDate).toList(),
      points: result == null
          ? const []
          : [
              for (final p in result.points)
                TrendPoint(
                  demoCalendarDate(p.date),
                  p.value,
                  p.raw,
                  detail: catalog.labs[p.visit],
                  position: switch (p.status) {
                    'low' => ReferencePosition.below,
                    'high' => ReferencePosition.above,
                    _ => null,
                  },
                ),
            ],
      low: result?.low,
      high: result?.high,
      unit: result?.unit == '—' ? '' : result?.unit ?? '',
      reference: result?.reference ?? '',
      events: [
        for (final pair in [
          ('med', ContextKind.medication),
          ('ill', ContextKind.illness),
          ('hosp', ContextKind.hospitalization),
        ])
          for (final (i, e) in (catalog.events[pair.$1] as List).indexed)
            ContextEvent(
              id: '${pair.$1}-$i',
              name: e['n'] as String,
              start: demoCalendarDate(e['f'] as String),
              end: (e['t'] as String? ?? '').isEmpty
                  ? null
                  : demoCalendarDate(e['t'] as String),
              kind: pair.$2,
              detail: [
                e['m'],
                e['who'],
                e['why'],
                e['tmax'],
                e['w'],
              ].whereType<String>().where((s) => s.isNotEmpty).join(' · '),
            ),
      ],
      weight: [
        for (final e in catalog.events['weight'] as List)
          TrendPoint(
            demoCalendarDate(e['d'] as String),
            double.parse(e['kg'].toString().replaceAll(',', '.')),
            e['kg'].toString(),
          ),
      ],
    );

ContextChartData profileContextChart({
  MedicalProfile? profile,
  List<MedicationCourse> courses = const [],
  List<HomeMeasurement> measurements = const [],
  List<CalendarDate> dates = const [],
  ProfileEventKind? kind,
}) {
  final weight = <TrendPoint>[];
  for (final m in measurements) {
    // Explicit source name and kg only; never combine unrelated measurements.
    if (!['weight', 'вес'].contains(m.name.toLowerCase()) ||
        !['kg', 'кг'].contains(m.unit.toLowerCase()) ||
        m.value.kind != ResultValueKind.numeric) {
      continue;
    }
    final value = double.tryParse(m.value.raw.replaceAll(',', '.'));
    if (value != null && value.isFinite) {
      weight.add(TrendPoint(m.date, value, m.value.raw, detail: m.source));
    }
  }
  weight.sort((a, b) => a.date.compareTo(b.date));
  final events = <ContextEvent>[
    for (final c in courses)
      ContextEvent(
        id: c.id,
        name: c.name,
        start: c.start,
        end: c.end,
        kind: ContextKind.medication,
        detail: [
          c.dosage,
          c.schedule,
          c.prescribedBy,
          c.reason,
        ].where((s) => s.isNotEmpty).join(' · '),
      ),
    for (final e in profile?.details?.events ?? <ProfileEvent>[])
      if (e.start != null &&
          (kind == null || kind == e.kind) &&
          (e.kind == ProfileEventKind.illness ||
              e.kind == ProfileEventKind.hospitalization))
        ContextEvent(
          id: e.id,
          name: e.name,
          start: e.start!,
          end: e.end,
          kind: e.kind == ProfileEventKind.hospitalization
              ? ContextKind.hospitalization
              : ContextKind.illness,
          detail: e.fields.values.where((s) => s.isNotEmpty).join(' · '),
        ),
  ];
  return ContextChartData(
    dates: [
      ...dates,
      ...events.expand((e) => [e.start, if (e.end != null) e.end!]),
      ...weight.map((p) => p.date),
    ],
    weight: weight,
    events: events,
  );
}

/// ResultSeries already enforces medical identity, source scope and unit
/// compatibility. Comparison/qualitative raw values stay in the source table.
ContextChartData localResultContextChart(
  HealthReport report,
  ResultSeries series,
  ReportPeriod period,
) {
  final records = series.results.where((r) => period.includes(r.date)).toList()
    ..sort((a, b) => a.date.compareTo(b.date));
  final points = <TrendPoint>[];
  for (final r in records) {
    if (r.value.kind != ResultValueKind.numeric) continue;
    final n = double.tryParse(r.value.raw.replaceAll(',', '.'));
    if (n != null && n.isFinite) {
      points.add(
        TrendPoint(
          r.date,
          n,
          r.value.raw,
          position: LabReferenceRange.parse(r.reference)?.positionOf(r.value),
          detail: [
            r.laboratory,
            r.unit,
            r.reference,
            r.method,
            r.specimen,
          ].where((s) => s.isNotEmpty).join(' · '),
        ),
      );
    }
  }
  final context = profileContextChart(
    profile: report.profile,
    courses: report.medications,
    measurements: report.measurements,
  );
  return ContextChartData(
    points: points,
    dates: records.map((r) => r.date).toList(),
    unit: records.firstOrNull?.unit ?? '',
    events: context.events,
    weight: context.weight,
  );
}
