import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medical_domain/medical_domain.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../presentation/category_presentation.dart';
import '../../../../presentation/demo_catalog.dart';
import '../../../../presentation/reference_labels.dart';
import '../../../capture/capture.dart'
    show DiaryKind, DiaryPressurePart, diarySource;

enum HomeWidgetKind { latest, events, history, diary, system, metric }

enum HomePreview { chart, comparison }

typedef HomePoint = ({String date, String raw, double? value, String status});

final class HomeWidgetData {
  const HomeWidgetData({
    required this.id,
    required this.kind,
    required this.title,
    required this.icon,
    this.description = '',
    this.iconAsset,
    this.headerColor,
    this.updatedDate,
    this.metrics = const [],
    this.unit = '',
    this.points = const [],
    this.low,
    this.high,
    this.aliases = const [],
    this.fromExample = false,
  });

  final String id, title, description, unit;
  final HomeWidgetKind kind;
  final IconData icon;
  final String? iconAsset, updatedDate;

  /// Group color for the system card header, mirroring the HTML demo
  /// (.system-widget-header / homeSystemFace). Null keeps the default surface.
  final Color? headerColor;
  final List<HomeWidgetData> metrics;
  final List<HomePoint> points;
  final double? low, high;
  final List<String> aliases;
  final bool fromExample;

  String displayValue(HomePoint point, String locale) =>
      fromExample && locale == 'ru' && point.value != null
      ? point.raw.replaceFirst('.', ',')
      : point.raw;

  Color pointColor(OrangePalette palette, String status) => fromExample
      ? exampleHomePointColor(palette, status)
      : homePointColor(palette, status);

  HomeWidgetData? get highlight =>
      metrics
          .where(
            (m) =>
                m.points.length > 1 &&
                m.points.last.value != null &&
                m.points[m.points.length - 2].value != null,
          )
          .firstOrNull ??
      metrics.firstOrNull;
}

List<HomeWidgetData> homeSpecialWidgets(AppLocalizations l) => [
  HomeWidgetData(
    id: 'latest',
    kind: HomeWidgetKind.latest,
    title: l.latestVisit,
    icon: Icons.schedule_outlined,
  ),
  HomeWidgetData(
    id: 'events',
    kind: HomeWidgetKind.events,
    title: l.visitEvents,
    icon: Icons.event_note_outlined,
    description: l.homeEventHint,
  ),
  HomeWidgetData(
    id: 'history',
    kind: HomeWidgetKind.history,
    title: l.analysisHistory,
    icon: Icons.table_chart_outlined,
    description: l.openTable,
  ),
  HomeWidgetData(
    id: 'diary',
    kind: HomeWidgetKind.diary,
    title: l.measurementDiary,
    icon: Icons.monitor_heart_outlined,
    description: l.diaryTileSubtitle,
  ),
];

HomeWidgetData demoHomeMetric(DemoResult r, {String description = ''}) =>
    HomeWidgetData(
      id: 'metric:${r.id}',
      kind: HomeWidgetKind.metric,
      title: r.id == '0-0' ? 'HbA1c' : r.name,
      icon: Icons.show_chart,
      description: description,
      unit: r.unit,
      low: r.low,
      high: r.high,
      fromExample: true,
      points: [
        for (final p in r.points)
          (
            date: p.date,
            raw: p.raw,
            value: p.value,
            status: r.low != null || r.high != null ? p.status : '',
          ),
      ],
    );

List<HomeWidgetData> demoHomeWidgets(
  BuildContext context,
  DemoCatalog catalog,
) => [
  ...homeSpecialWidgets(AppLocalizations.of(context)),
  for (final system in catalog.systems)
    _demoSystemData(context, catalog, system),
];

HomeWidgetData _demoSystemData(
  BuildContext context,
  DemoCatalog catalog,
  DemoSystem system,
) {
  final title = systemTitle(context, system.id);
  final section = catalog.sections.indexWhere((ids) => ids.contains(system.id));
  final colors = OrangePalette.systemColors;
  final results = system.results
      .where((result) => result.current != null)
      .toList();
  final latest = results.fold<DemoPoint?>(null, (latest, result) {
    final point = result.current!;
    return latest == null || point.visit > latest.visit ? point : latest;
  });
  return HomeWidgetData(
    id: 'system:${system.id}',
    kind: HomeWidgetKind.system,
    fromExample: true,
    title: title,
    description: systemSubtitle(context, system.id),
    icon: Icons.dashboard_outlined,
    iconAsset: 'assets/icons/${system.icon}.svg',
    headerColor: section >= 0 && section < colors.length
        ? colors[section]
        : null,
    updatedDate: latest?.date,
    metrics: [
      for (final result in results) demoHomeMetric(result, description: title),
    ],
  );
}

List<HomeWidgetData> localHomeWidgets(
  BuildContext context,
  HealthReport? report,
) {
  final byCategory = <AnalysisCategory, List<HomeWidgetData>>{};
  for (final series in report?.series ?? const <ResultSeries>[]) {
    final latest = series.latest;
    final anchor = series.results.last.id;
    final duplicateDates = <CalendarDate>{};
    final seen = <CalendarDate>{};
    for (final result in series.results) {
      if (!seen.add(result.date)) duplicateDates.add(result.date);
    }
    final points = [
      for (final result in series.results.reversed)
        (
          date: result.date.toString(),
          raw: result.value.raw,
          value:
              result.value.kind == ResultValueKind.numeric &&
                  !duplicateDates.contains(result.date) &&
                  result.unit == latest.unit
              ? _numeric(result.value.raw)
              : null,
          status: switch (LabReferenceRange.parse(result.reference)
              ?.positionOf(result.value)) {
            ReferencePosition.below => 'low',
            ReferencePosition.above => 'high',
            ReferencePosition.within => 'ok',
            null => '',
          },
        ),
    ];
    byCategory
        .putIfAbsent(latest.category, () => [])
        .add(
          HomeWidgetData(
            id: 'metric:$anchor',
            kind: HomeWidgetKind.metric,
            title: latest.name,
            icon: Icons.show_chart,
            description: [
              latest.laboratory,
              latest.specimen,
              latest.method,
            ].where((part) => part.isNotEmpty).join(' · '),
            unit: latest.unit,
            points: points,
            aliases: [
              for (final result in series.results)
                if (result.id != anchor) 'metric:${result.id}',
            ],
          ),
        );
  }
  return [
    ...homeSpecialWidgets(AppLocalizations.of(context)),
    for (final category in AnalysisCategory.values)
      HomeWidgetData(
        id: 'system:${category.name}',
        kind: HomeWidgetKind.system,
        title: categoryPresentation(context, category).title,
        icon: categoryPresentation(context, category).icon,
        headerColor: categoryPresentation(context, category).color,
        metrics: byCategory[category] ?? const [],
      ),
  ];
}

typedef HomeDiaryReading = ({HomePoint primary, HomePoint? secondary});

final class HomeDiarySeries {
  const HomeDiarySeries(this.title, this.unit, this.readings);
  final String title, unit;
  final List<HomeDiaryReading> readings;
}

List<HomeDiarySeries> homeDiarySeries(
  Iterable<HomeMeasurement> entries,
  AppLocalizations l,
) {
  final groups = <DiaryKind, List<HomeMeasurement>>{
    for (final kind in DiaryKind.values) kind: [],
  };
  for (final entry in entries) {
    if (entry.value.kind != ResultValueKind.numeric ||
        _numeric(entry.value.raw) == null) {
      continue;
    }
    for (final kind in DiaryKind.values) {
      if (entry.source == diarySource(kind) &&
          entry.unit ==
              switch (kind) {
                DiaryKind.glucose => 'mmol/L',
                DiaryKind.pressure => 'mmHg',
                DiaryKind.sleep => 'h',
              }) {
        groups[kind]!.add(entry);
      }
    }
  }

  final pressure =
      <
        (String, CalendarDate, int?, int?, String),
        List<(HomeMeasurement, DiaryPressurePart)>
      >{};
  for (final entry in groups[DiaryKind.pressure]!) {
    final part = DiaryPressurePart.of(entry);
    if (part != null) {
      final key = (
        entry.profileId,
        entry.date,
        entry.minuteOfDay,
        entry.utcOffsetMinutes,
        part.pairId(entry.id),
      );
      pressure.putIfAbsent(key, () => []).add((entry, part));
    }
  }
  final paired = <(HomeMeasurement, HomeMeasurement?)>[];
  final unpaired = <DiaryPressurePart, List<HomeMeasurement>>{};
  for (final group in pressure.values) {
    final upper = group.where((r) => r.$2 == DiaryPressurePart.systolic);
    final lower = group.where((r) => r.$2 == DiaryPressurePart.diastolic);
    if (upper.length == 1 && lower.length == 1) {
      paired.add((upper.single.$1, lower.single.$1));
    } else {
      for (final (entry, part) in group) {
        unpaired.putIfAbsent(part, () => []).add(entry);
      }
    }
  }
  final a = groups[DiaryKind.glucose]!;
  final b = groups[DiaryKind.sleep]!;
  return [
    if (a.isNotEmpty)
      _diarySeries(l.diaryGlucose, a.first.unit, [
        for (final r in a) (r, null),
      ]),
    if (paired.isNotEmpty) _diarySeries(l.diaryPressure, 'mmHg', paired),
    for (final part in DiaryPressurePart.values)
      if (unpaired[part] case final readings?)
        _diarySeries(
          part == DiaryPressurePart.systolic ? l.homeSystolic : l.homeDiastolic,
          'mmHg',
          [for (final r in readings) (r, null)],
        ),
    if (b.isNotEmpty)
      _diarySeries(l.diarySleep, b.first.unit, [for (final r in b) (r, null)]),
  ];
}

HomeDiarySeries _diarySeries(
  String title,
  String unit,
  List<(HomeMeasurement, HomeMeasurement?)> rows,
) {
  rows.sort((a, b) {
    final date = a.$1.date.compareTo(b.$1.date);
    if (date != 0) return date;
    final aMinute = a.$1.minuteOfDay;
    final bMinute = b.$1.minuteOfDay;
    if (aMinute == null || bMinute == null) {
      return (aMinute ?? -1).compareTo(bMinute ?? -1);
    }
    return (aMinute - a.$1.utcOffsetMinutes!).compareTo(
      bMinute - b.$1.utcOffsetMinutes!,
    );
  });
  HomePoint point(HomeMeasurement item) => (
    date: item.minuteOfDay == null
        ? item.date.toString()
        : '${item.date} · ${(item.minuteOfDay! ~/ 60).toString().padLeft(2, '0')}:${(item.minuteOfDay! % 60).toString().padLeft(2, '0')}',
    raw: item.value.raw,
    value: _numeric(item.value.raw),
    status: '',
  );
  return HomeDiarySeries(title, unit, [
    for (final (first, second) in rows.skip(
      rows.length > 5 ? rows.length - 5 : 0,
    ))
      (primary: point(first), secondary: second == null ? null : point(second)),
  ]);
}

double? _numeric(String raw) {
  final value = double.tryParse(raw.replaceAll(',', '.'));
  return value?.isFinite == true ? value : null;
}

Color homePointColor(OrangePalette p, String status) => switch (status) {
  'ok' => p.green,
  'low' => p.blue,
  'high' => p.red,
  _ => p.accent,
};

Color exampleHomePointColor(OrangePalette palette, String status) {
  final dark = palette.card.computeLuminance() < .18;
  return switch (status) {
    'ok' => dark ? palette.green : const Color(0xFF11804E),
    'high' => dark ? const Color(0xFFFFBB78) : const Color(0xFFAB5300),
    'low' => dark ? palette.blue : const Color(0xFF275D9B),
    _ => palette.muted,
  };
}
