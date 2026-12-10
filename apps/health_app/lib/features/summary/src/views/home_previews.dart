import 'dart:math' as math;

import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../presentation/reference_widgets.dart';
import '../view_models/home_dashboard_data.dart';

class HomePreviewView extends StatelessWidget {
  const HomePreviewView({
    required this.metric,
    this.format = HomePreview.chart,
    this.showTitle = true,
    this.comparisonAt = 2,
    this.fullTrend = false,
    super.key,
  });

  final HomeWidgetData metric;
  final HomePreview format;
  final bool showTitle, fullTrend;
  final int comparisonAt;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = OrangePalette.of(context);
    final points = metric.points;
    final latest = points.lastOrNull;
    final preview = fullTrend
        ? points
        : points.skip(math.max(0, points.length - 3)).toList();
    final chart =
        format == HomePreview.chart &&
        preview.length >= comparisonAt &&
        preview.every((point) => point.value != null);
    final comparison =
        points.length > 1 &&
        latest?.value != null &&
        points[points.length - 2].value != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showTitle)
          Text(
            [
              metric.title,
              if ((chart || metric.fromExample) && metric.unit.isNotEmpty)
                metric.unit,
            ].join(' · '),
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
          ),
        if (latest == null)
          Text(l.noData, style: TextStyle(color: p.secondary))
        else if (chart) ...[
          Semantics(
            label: preview
                .map(
                  (point) =>
                      '${point.date}: ${metric.displayValue(point, l.localeName)} ${metric.unit}',
                )
                .join('. '),
            child: ExcludeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: fullTrend ? (metric.fromExample ? 99 : 106) : 54,
                    child: CustomPaint(
                      painter: _Sparkline(
                        preview,
                        p,
                        metric.low,
                        metric.high,
                        pointLabels: true,
                        exampleLocale: metric.fromExample ? l.localeName : null,
                        textDirection: Directionality.of(context),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      for (final point
                          in preview.length <= 5
                              ? preview
                              : [
                                  preview.first,
                                  preview[preview.length ~/ 2],
                                  preview.last,
                                ])
                        Expanded(
                          child: Text(
                            _shortDate(point.date),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.visible,
                            style: TextStyle(color: p.secondary, fontSize: 10),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ] else if (comparison)
          Row(
            children: [
              Expanded(child: _reading(context, points[points.length - 2])),
              Icon(Icons.arrow_forward, size: 13, color: p.accent),
              Expanded(child: _reading(context, latest)),
            ],
          )
        else
          _reading(context, latest),
      ],
    );
  }

  Widget _reading(BuildContext context, HomePoint point) {
    final p = OrangePalette.of(context);
    final l = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 3,
        vertical: 4,
      ),
      child: Column(
        children: [
          Text(
            [
              metric.displayValue(point, l.localeName),
              if (!metric.fromExample || !showTitle) metric.unit,
            ].where((part) => part.isNotEmpty).join(' '),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: metric.pointColor(p, point.status),
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            metric.fromExample ? _shortDate(point.date) : point.date,
            textAlign: TextAlign.center,
            style: TextStyle(color: p.secondary, fontSize: 10),
          ),
        ],
      ),
    );
  }
}

String _shortDate(String date) {
  if (date.contains(' · ')) return date.split(' · ').last;
  if (date.length == 10 && date[4] == '-') return date.substring(5);
  return date.length > 5 ? date.substring(0, 5) : date;
}

class HomeDiaryPreview extends StatelessWidget {
  const HomeDiaryPreview({required this.series, super.key});
  final HomeDiarySeries series;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = OrangePalette.of(context);
    final points = [for (final row in series.readings) row.primary];
    final lower = [for (final row in series.readings) ?row.secondary];
    final paired = lower.isNotEmpty;
    final latest = series.readings.last;
    final value = paired
        ? '${latest.primary.raw}/${latest.secondary!.raw}'
        : latest.primary.raw;
    final details = series.readings
        .map((row) {
          final secondary = row.secondary;
          final values = secondary == null
              ? row.primary.raw
              : '${l.homeSystolic} ${row.primary.raw}, ${l.homeDiastolic} ${secondary.raw}';
          return '${row.primary.date}: $values ${series.unit}';
        })
        .join('. ');
    final label = '${series.title}. $details';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          series.title,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
        ),
        Text(
          '$value ${series.unit}',
          style: TextStyle(
            fontSize: 20,
            color: p.accent,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          latest.primary.date,
          style: TextStyle(color: p.secondary, fontSize: 11),
        ),
        if (points.length > 1)
          Semantics(
            label: label,
            child: ExcludeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: paired ? 74 : 52,
                    child: CustomPaint(
                      painter: _Sparkline(
                        points,
                        p,
                        null,
                        null,
                        secondary: lower,
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      for (final point in points)
                        Expanded(
                          child: Text(
                            _shortDate(point.date),
                            textAlign: TextAlign.center,
                            style: TextStyle(color: p.secondary, fontSize: 10),
                          ),
                        ),
                    ],
                  ),
                  if (paired)
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 10,
                      children: [
                        for (final (name, color) in [
                          (l.homeSystolic, p.accent),
                          (l.homeDiastolic, p.blue),
                        ])
                          Text(
                            name,
                            style: TextStyle(
                              color: color,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _Sparkline extends CustomPainter {
  const _Sparkline(
    this.points,
    this.palette,
    this.low,
    this.high, {
    this.secondary = const [],
    this.pointLabels = false,
    this.exampleLocale,
    this.textDirection = TextDirection.ltr,
  });
  final List<HomePoint> points, secondary;
  final OrangePalette palette;
  final double? low, high;
  final bool pointLabels;
  final String? exampleLocale;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    if (exampleLocale case final locale?) {
      _paintExample(canvas, size, locale);
      return;
    }
    final limits = [
      low,
      high,
    ].whereType<double>().where((value) => value.isFinite);
    final values = [
      ...[...points, ...secondary].map((p) => p.value!),
      if (pointLabels) ...limits,
    ];
    final magnifier = math.max(
      1.0,
      values.map((v) => v.abs()).reduce(math.max),
    );
    final min = values.reduce(math.min) / magnifier;
    final max = values.reduce(math.max) / magnifier;
    final margin = math.max((max - min) * .25, .01);
    final span = max - min + 2 * margin;
    final top = pointLabels ? 17.0 : 4.0;
    double y(double scaled) =>
        size.height -
        4 -
        (scaled - min + margin) / span * (size.height - top - 4);
    for (final value in limits) {
      final limit = value / magnifier;
      if (limit >= min - margin && limit <= max + margin) {
        final line = Paint()..color = palette.muted;
        final ruleY = y(limit);
        for (double x = 0; x < size.width; x += 6) {
          canvas.drawLine(
            Offset(x, ruleY),
            Offset(math.min(x + 3, size.width), ruleY),
            line,
          );
        }
      }
    }
    void draw(List<HomePoint> series, Color Function(HomePoint) color) {
      Offset locate(int i) => Offset(
        size.width * (i + .5) / series.length,
        y(series[i].value! / magnifier),
      );
      for (final (i, reading) in series.indexed) {
        final paint = Paint()
          ..color = color(reading)
          ..strokeWidth = 2;
        if (i > 0) canvas.drawLine(locate(i - 1), locate(i), paint);
        final point = locate(i);
        canvas.drawCircle(point, 3, paint);
        if (pointLabels &&
            (series.length <= 5 ||
                i == 0 ||
                i == series.length ~/ 2 ||
                i == series.length - 1)) {
          final label = TextPainter(
            text: TextSpan(
              text: reading.raw,
              style: TextStyle(
                color: paint.color,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
            textDirection: textDirection,
            maxLines: 1,
            ellipsis: '…',
          )..layout(maxWidth: size.width / math.min(series.length, 5));
          final x = (point.dx - label.width / 2).clamp(
            0.0,
            size.width - label.width,
          );
          label.paint(
            canvas,
            Offset(x, math.max(0, point.dy - label.height - 4)),
          );
          label.dispose();
        }
      }
    }

    draw(points, (point) => homePointColor(palette, point.status));
    if (secondary.isNotEmpty) draw(secondary, (_) => palette.blue);
  }

  void _paintExample(Canvas canvas, Size size, String locale) {
    if (size.width < 60) return;
    final values = [for (final point in points) point.value!];
    var lower = values.reduce(math.min);
    var upper = values.reduce(math.max);
    final span = math.max(upper - lower, math.max(upper.abs() * .035, .01));
    final limits = [?low, ?high];
    for (final limit in limits) {
      if (limit >= lower - span * .7 && limit <= upper + span * .7) {
        lower = math.min(lower, limit);
        upper = math.max(upper, limit);
      }
    }
    lower -= span * .12;
    upper += span * .12;
    final left = limits.isEmpty ? 17.0 : 28.0;
    final right = size.width - 17;
    final baseline = size.height - 2;
    double y(double value) =>
        baseline - 2 - (value - lower) / (upper - lower) * (baseline - 19);
    String number(String value) =>
        locale == 'ru' ? value.replaceFirst('.', ',') : value;
    final positions = [
      for (final (i, value) in values.indexed)
        Offset(left + i * (right - left) / (values.length - 1), y(value)),
    ];
    final axis = Paint()..color = palette.line;
    canvas.drawLine(
      Offset(left - 2, baseline),
      Offset(right + 2, baseline),
      axis,
    );
    for (final limit in limits.where(
      (value) => value >= lower && value <= upper,
    )) {
      final position = y(limit);
      final rule = Paint()..color = palette.muted.withValues(alpha: .65);
      for (double x = left - 2; x < right + 2; x += 6) {
        canvas.drawLine(
          Offset(x, position),
          Offset(math.min(x + 3, right + 2), position),
          rule,
        );
      }
      final raw = limit.toString().replaceFirst(RegExp(r'\.0$'), '');
      final label = TextPainter(
        text: TextSpan(
          text: number(raw),
          style: TextStyle(color: palette.secondary, fontSize: 8),
        ),
        textDirection: textDirection,
        maxLines: 1,
        ellipsis: '…',
      )..layout(maxWidth: left - 4);
      label.paint(
        canvas,
        Offset(left - 4 - label.width, position - label.height / 2),
      );
      label.dispose();
    }
    final slopes = [
      for (var i = 1; i < positions.length; i++)
        positions[i].dy - positions[i - 1].dy,
    ];
    final tangents = [
      slopes.first,
      for (var i = 1; i < slopes.length; i++)
        slopes[i - 1] * slopes[i] > 0
            ? 2 * slopes[i - 1] * slopes[i] / (slopes[i - 1] + slopes[i])
            : 0.0,
      slopes.last,
    ];
    for (var i = 1; i < positions.length; i++) {
      final from = positions[i - 1], to = positions[i];
      final dx = (to.dx - from.dx) / 3;
      final fromColor = exampleHomePointColor(palette, points[i - 1].status);
      final toColor = exampleHomePointColor(palette, points[i].status);
      final line = Paint()
        ..color = fromColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.75
        ..strokeCap = StrokeCap.round;
      if (fromColor != toColor) {
        line.shader = LinearGradient(colors: [fromColor, toColor])
            .createShader(Rect.fromLTRB(from.dx, 0, to.dx, size.height));
      }
      canvas.drawPath(
        Path()
          ..moveTo(from.dx, from.dy)
          ..cubicTo(
            from.dx + dx,
            from.dy + tangents[i - 1] / 3,
            to.dx - dx,
            to.dy - tangents[i] / 3,
            to.dx,
            to.dy,
          ),
        line,
      );
    }
    for (final (i, point) in positions.indexed) {
      final color = exampleHomePointColor(palette, points[i].status);
      canvas.drawCircle(point, 3.35, Paint()..color = color);
      if (i != positions.length - 1) {
        canvas.drawCircle(point, 2, Paint()..color = palette.card);
      }
      if (positions.length > 5 &&
          i != 0 &&
          i != positions.length ~/ 2 &&
          i != positions.length - 1) {
        continue;
      }
      final label = TextPainter(
        text: TextSpan(
          text: number(points[i].raw),
          style: TextStyle(
            color: color,
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: textDirection,
        maxLines: 1,
        ellipsis: '…',
      )..layout(maxWidth: size.width / math.min(positions.length, 5));
      final x = (point.dx - label.width / 2).clamp(
        0.0,
        size.width - label.width,
      );
      label.paint(canvas, Offset(x, math.max(0, point.dy - label.height - 4)));
      label.dispose();
    }
  }

  @override
  bool shouldRepaint(_Sparkline old) =>
      old.points != points ||
      old.secondary != secondary ||
      old.palette != palette ||
      old.low != low ||
      old.high != high ||
      old.pointLabels != pointLabels ||
      old.exampleLocale != exampleLocale ||
      old.textDirection != textDirection;
}

Future<void> showHomeWidgetDetails(
  BuildContext context,
  HomeWidgetData widget, {
  required VoidCallback onOpenHistory,
}) {
  final l = AppLocalizations.of(context);
  return showReferenceSheet(
    context,
    widget.title,
    Builder(
      builder: (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.kind == HomeWidgetKind.metric)
            HomePreviewView(metric: widget, showTitle: false),
          if (widget.kind == HomeWidgetKind.system && widget.metrics.isEmpty)
            Text(l.noData),
          for (final metric in widget.metrics) ...[
            HomePreviewView(metric: metric),
            const Divider(),
          ],
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                onOpenHistory();
              },
              child: Text(l.historyOpen),
            ),
          ),
        ],
      ),
    ),
    plainHeader: true,
  );
}

/// Compact reference band for a pinned indicator. The values and bounds are
/// supplied by the report projection. Unknown ranges leave the band neutral.
class HomeReferenceComparison extends StatelessWidget {
  const HomeReferenceComparison({required this.metric, super.key});
  final HomeWidgetData metric;

  @override
  Widget build(BuildContext context) {
    final p = OrangePalette.of(context);
    final l = AppLocalizations.of(context);
    final latest = metric.points.lastOrNull;
    if (latest?.value == null) return const SizedBox.shrink();
    final points = [
      if (metric.points.length > 1 &&
          metric.points[metric.points.length - 2].value != null)
        metric.points[metric.points.length - 2],
      latest!,
    ];
    final bounds = [metric.low, metric.high].whereType<double>().toList();
    final anchors = [...bounds, ...points.map((point) => point.value!)];
    final min = anchors.reduce(math.min);
    final max = anchors.reduce(math.max);
    final padding = metric.fromExample
        ? (max == min ? math.max(max.abs() * .1, .1) : max - min) * .16
        : math.max((max - min) * .16, math.max(max.abs() * .01, .01));
    double position(double value) =>
        (value - min + padding) / (max - min + 2 * padding);
    String boundLabel(double value) {
      if (!metric.fromExample) return value.toString();
      final raw = value.toString().replaceFirst(RegExp(r'\.0$'), '');
      return l.localeName == 'ru' ? raw.replaceFirst('.', ',') : raw;
    }

    final reference = bounds.map(boundLabel).join(' – ');
    return Semantics(
      label: [
        for (final point in points)
          '${point.date}: ${metric.displayValue(point, l.localeName)} ${metric.unit}',
        if (bounds.isNotEmpty) '${l.labReference}: $reference',
      ].join('. '),
      child: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              if (metric.fromExample) {
                return _exampleScale(
                  context,
                  points: points,
                  bounds: bounds,
                  position: position,
                  boundLabel: boundLabel,
                );
              }
              return Column(
                children: [
                  SizedBox(
                    height: 17,
                    child: Stack(
                      children: [
                        Positioned(
                          left: 0,
                          right: 0,
                          top: 5,
                          height: 7,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: p.line,
                              borderRadius: BorderRadius.circular(5),
                            ),
                          ),
                        ),
                        if (bounds.isNotEmpty)
                          Positioned(
                            left:
                                width *
                                (metric.low == null
                                    ? 0
                                    : position(metric.low!)),
                            right:
                                width *
                                (metric.high == null
                                    ? 0
                                    : 1 - position(metric.high!)),
                            top: 5,
                            height: 7,
                            child: ColoredBox(color: p.greenSoft),
                          ),
                        for (final (i, point) in points.indexed)
                          Positioned(
                            left: (width * position(point.value!) - 4).clamp(
                              0.0,
                              math.max(0.0, width - 8),
                            ),
                            top: i == points.length - 1 ? 2 : 5,
                            child: Icon(
                              Icons.circle,
                              size: 8,
                              color: i == points.length - 1
                                  ? metric.pointColor(p, point.status)
                                  : p.accent,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (points.length > 1)
                    Row(
                      children: [
                        Expanded(
                          child: _value(
                            metric.displayValue(points.first, l.localeName),
                            p.secondary,
                          ),
                        ),
                        Icon(Icons.arrow_forward, size: 10, color: p.muted),
                        Expanded(
                          child: _value(
                            metric.displayValue(points.last, l.localeName),
                            metric.pointColor(p, latest.status),
                          ),
                        ),
                      ],
                    ),
                  if (bounds.isNotEmpty)
                    Text(
                      reference,
                      style: TextStyle(color: p.secondary, fontSize: 10),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _exampleScale(
    BuildContext context, {
    required List<HomePoint> points,
    required List<double> bounds,
    required double Function(double) position,
    required String Function(double) boundLabel,
  }) {
    final p = OrangePalette.of(context);
    final locale = AppLocalizations.of(context).localeName;
    final latest = points.last;
    final previous = points.length > 1 ? points.first : null;
    final near =
        previous != null &&
        (position(latest.value!) - position(previous.value!)).abs() < .12;
    final currentColor = metric.pointColor(p, latest.status);
    final boundStyle = TextStyle(fontSize: 9, color: p.secondary);
    final textScaler = MediaQuery.textScalerOf(context);
    final limitLabels = bounds.map(boundLabel).toList();

    Widget at(double value, Widget child, {double y = 0}) =>
        Align(alignment: Alignment(2 * position(value) - 1, y), child: child);

    Widget reading(HomePoint point, Color color) => Text(
      metric.displayValue(point, locale),
      key: ValueKey('home-reference-reading-${point.date}'),
      style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: color),
    );

    Widget marker(HomePoint point, Color color, {required bool current}) => at(
      point.value!,
      Container(
        key: ValueKey('home-reference-marker-${point.date}'),
        width: 12,
        height: 12,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: current ? color : p.card,
          border: Border.all(color: current ? p.card : color, width: 1.5),
          boxShadow: [if (current) BoxShadow(color: color, spreadRadius: 1)],
        ),
      ),
      y: near ? (current ? .8 : -.8) : 0,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 7),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final lower = metric.low == null ? 0.0 : position(metric.low!);
          final upper = metric.high == null ? 1.0 : position(metric.high!);
          Widget limit(int index) =>
              at(bounds[index], Text(limitLabels[index], style: boundStyle));

          final separateLimits =
              bounds.length == 2 &&
              (upper - lower) * width <
                  textScaler.scale(9) *
                      ((limitLabels[0].length + limitLabels[1].length) / 2 + 1);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (previous != null)
                at(previous.value!, reading(previous, p.accent))
              else
                SizedBox(height: textScaler.scale(13)),
              SizedBox(
                height: 18,
                child: Stack(
                  children: [
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 5,
                      height: 8,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: Color.lerp(p.line, p.accent, .26),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                    if (bounds.isNotEmpty)
                      Positioned(
                        left: width * lower,
                        right: width * (1 - upper),
                        top: 5,
                        height: 8,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Color.lerp(p.greenSoft, p.green, .28)!,
                                Color.lerp(p.greenSoft, p.green, .66)!,
                              ],
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    if (previous != null)
                      marker(previous, p.accent, current: false),
                    marker(latest, currentColor, current: true),
                  ],
                ),
              ),
              at(latest.value!, reading(latest, currentColor)),
              if (separateLimits)
                for (final (index, _) in bounds.indexed) limit(index)
              else if (bounds.isNotEmpty)
                Stack(
                  children: [
                    for (final (index, _) in bounds.indexed) limit(index),
                  ],
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _value(String value, Color color) => Text(
    value,
    textAlign: TextAlign.center,
    style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w700),
  );
}
