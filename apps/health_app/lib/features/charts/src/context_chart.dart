import 'dart:math' as math;

import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medical_domain/medical_domain.dart';

import '../../../l10n/generated/app_localizations.dart';
import 'chart_models.dart';
import 'chart_options.dart';

/// Shared presentation for result context and profile timelines. Widget state
/// keeps selection on resize; persisted visibility belongs to ChartOptions.
class ContextChart extends StatefulWidget {
  const ContextChart({
    required this.data,
    required this.optionKey,
    this.layers = false,
    super.key,
  });
  final ContextChartData data;
  final String optionKey;
  final bool layers;
  @override
  State<ContextChart> createState() => _ContextChartState();
}

class _ContextChartState extends State<ContextChart> {
  final _local = ChartOptions();
  String? _selected;
  @override
  void dispose() {
    _local.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final options = ChartOptionsScope.maybeOf(context) ?? _local;
    return ListenableBuilder(
      listenable: options,
      builder: (context, _) {
        final l = AppLocalizations.of(context),
            p = OrangePalette.of(context),
            d = widget.data;
        final show = options.visible(widget.optionKey, fallback: false);
        final events = d.events
            .where(
              (e) =>
                  !widget.layers ||
                  options.visible(
                    e.kind == ContextKind.medication
                        ? 'layer.med'
                        : 'layer.ill',
                  ),
            )
            .toList();
        final allWeight = !widget.layers || options.visible('layer.weight')
            ? d.weight
            : <TrendPoint>[];
        final dates = [...d.dates, ...d.points.map((p) => p.date)];
        if (dates.isEmpty || !widget.layers) {
          dates.addAll([
            ...events.expand((e) => [e.start, e.end ?? e.start]),
            ...allWeight.map((p) => p.date),
          ]);
        }
        dates.sort((a, b) => a.compareTo(b));
        final start = dates.isEmpty ? null : dates.first,
            end = dates.isEmpty ? null : dates.last;
        final weight = allWeight
            .where(
              (p) =>
                  start != null &&
                  p.date.compareTo(start) >= 0 &&
                  p.date.compareTo(end!) <= 0,
            )
            .toList();
        final inRange = events
            .where(
              (e) =>
                  start != null &&
                  e.start.compareTo(end!) <= 0 &&
                  (e.end ?? (e.kind == ContextKind.medication ? end : e.start))
                          .compareTo(start) >=
                      0,
            )
            .toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CheckboxListTile(
              key: ValueKey('chart-toggle-${widget.optionKey}'),
              contentPadding: EdgeInsets.zero,
              dense: true,
              controlAffinity: ListTileControlAffinity.leading,
              value: show,
              title: Text(l.chartShow, style: const TextStyle(fontSize: 12)),
              onChanged: (v) => options.set(widget.optionKey, v!),
            ),
            if (options.failed)
              Text(
                l.chartPreferenceError,
                style: TextStyle(color: p.red, fontSize: 12),
              ),
            Offstage(
              offstage: !show,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (widget.layers)
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        for (final pair in [
                          ('layer.med', l.chartMedicines),
                          ('layer.ill', l.chartIllnesses),
                          ('layer.weight', l.profileWeight),
                        ])
                          InkWell(
                            onTap: () =>
                                options.set(pair.$1, !options.visible(pair.$1)),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Checkbox(
                                  value: options.visible(pair.$1),
                                  visualDensity: VisualDensity.compact,
                                  onChanged: (v) => options.set(pair.$1, v!),
                                ),
                                Flexible(
                                  child: Text(
                                    pair.$2,
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  if (start == null)
                    Text(l.historyNoEvents)
                  else
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final scale =
                            MediaQuery.textScalerOf(context).scale(12) / 12;
                        final width = math.max(
                          constraints.maxWidth,
                          scale > 1.3 ? 440.0 * scale : constraints.maxWidth,
                        );
                        return SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Container(
                            width: width,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: p.card,
                              border: Border.all(color: p.line),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (d.points.isNotEmpty)
                                  _plot(
                                    context,
                                    d.points,
                                    start,
                                    end!,
                                    width - 20,
                                    low: d.low,
                                    high: d.high,
                                    unit: d.unit,
                                  ),
                                if (d.reference.isNotEmpty)
                                  Text(
                                    '${l.labReference}: ${d.reference}',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: p.muted,
                                    ),
                                  ),
                                if (!widget.layers &&
                                    d.points.isEmpty &&
                                    weight.isEmpty)
                                  _timeline(
                                    context,
                                    inRange,
                                    start,
                                    end!,
                                    width - 20,
                                  ),
                                for (final e
                                    in widget.layers
                                        ? inRange
                                        : <ContextEvent>[])
                                  Padding(
                                    padding: const EdgeInsets.only(top: 6),
                                    child: _event(
                                      context,
                                      e,
                                      start,
                                      end!,
                                      width - 20,
                                    ),
                                  ),
                                if (weight.isNotEmpty) ...[
                                  Text(
                                    l.profileWeight,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: p.muted,
                                    ),
                                  ),
                                  _plot(
                                    context,
                                    weight,
                                    start,
                                    end!,
                                    width - 20,
                                    unit: 'kg',
                                    compact: true,
                                  ),
                                ],
                                if (d.points.isEmpty &&
                                    inRange.isEmpty &&
                                    weight.isEmpty)
                                  Text(l.historyNoEvents),
                                _dates(context, start, end!),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  if (_selected != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Semantics(
                        liveRegion: true,
                        child: Text(
                          _selected!,
                          key: const Key('chart-selection'),
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ),
                  Wrap(
                    spacing: 12,
                    runSpacing: 4,
                    children: [
                      if (d.points.isNotEmpty)
                        Text(
                          '● ${l.chartLatest}',
                          style: TextStyle(fontSize: 11, color: p.accent),
                        ),
                      if (d.points.length > 1)
                        Text(
                          '● ${l.chartPrevious}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: OrangePalette.orange,
                          ),
                        ),
                      if (d.low != null || d.high != null)
                        Text(
                          '▧ ${l.labReference}',
                          style: TextStyle(fontSize: 11, color: p.green),
                        ),
                      Text(
                        '│ ${l.chartAnalysisDates}',
                        style: TextStyle(fontSize: 11, color: p.muted),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _timeline(
    BuildContext context,
    List<ContextEvent> events,
    CalendarDate start,
    CalendarDate end,
    double width,
  ) {
    final p = OrangePalette.of(context),
        height = math.max(100.0, events.length * 32.0 + 40);
    return SizedBox(
      height: height,
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _DateGridPainter(widget.data.dates, start, end, p),
            ),
          ),
          for (final (i, e) in events.indexed)
            Positioned(
              left: 0,
              right: 0,
              top: 22 + i * 32.0,
              height: 32,
              child: InkWell(
                key: ValueKey('chart-event-${e.id}'),
                onTap: () => setState(
                  () =>
                      _selected = '${e.name} · ${_date(e.start)} · ${e.detail}',
                ),
                child: LayoutBuilder(
                  builder: (context, c) {
                    final a = _x(e.start, start, end, width),
                        b = _x(
                          e.end ??
                              (e.kind == ContextKind.medication
                                  ? end
                                  : e.start),
                          start,
                          end,
                          width,
                        ),
                        color = e.kind == ContextKind.hospitalization
                            ? p.blue
                            : e.kind == ContextKind.medication
                            ? p.accent
                            : OrangePalette.orange;
                    return Semantics(
                      label: '${e.name} · ${e.start} · ${e.end ?? ""}',
                      button: true,
                      child: Stack(
                        children: [
                          Positioned(
                            left: (a - 2).clamp(0, math.max(0, width - 180)),
                            top: 0,
                            width: math.min(width, 220),
                            child: Text(
                              '${e.name} ${_date(e.start)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 10, color: color),
                            ),
                          ),
                          Positioned(
                            left: a,
                            top: 21,
                            width: math.max(6, b - a),
                            height: 6,
                            child: Container(
                              decoration: BoxDecoration(
                                color: color,
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _dates(BuildContext context, CalendarDate start, CalendarDate end) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      spacing: 12,
      runSpacing: 4,
      children: [
        Text(_date(start), style: const TextStyle(fontSize: 10)),
        Text(_date(end), style: const TextStyle(fontSize: 10)),
      ],
    );
  }

  String _date(CalendarDate d) =>
      '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';
  Widget _event(
    BuildContext context,
    ContextEvent event,
    CalendarDate start,
    CalendarDate end,
    double width,
  ) {
    final p = OrangePalette.of(context), l = AppLocalizations.of(context);
    final color = switch (event.kind) {
      ContextKind.medication => p.accent,
      ContextKind.hospitalization => p.blue,
      ContextKind.illness => OrangePalette.orange,
      _ => p.muted,
    };
    final a = _x(event.start, start, end, width),
        b = _x(
          event.end ??
              (event.kind == ContextKind.medication ? end : event.start),
          start,
          end,
          width,
        );
    final label =
        '${event.name} · ${_date(event.start)}–${event.end == null ? l.profileNotStated : _date(event.end!)}${event.detail.isEmpty ? '' : ' · ${event.detail}'}';
    return Semantics(
      label: label,
      button: true,
      child: InkWell(
        key: ValueKey('chart-event-${event.id}'),
        onTap: () => setState(() => _selected = label),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              event.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11, color: color),
            ),
            SizedBox(
              height: 20,
              child: Stack(
                children: [
                  Positioned(
                    left: a,
                    top: 2,
                    width: math.max(6, b - a),
                    height: 14,
                    child: Container(
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: .18),
                        border: Border.all(color: color),
                        borderRadius: BorderRadius.circular(7),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _plot(
    BuildContext context,
    List<TrendPoint> points,
    CalendarDate start,
    CalendarDate end,
    double width, {
    double? low,
    double? high,
    String unit = '',
    bool compact = false,
  }) {
    final p = OrangePalette.of(context), h = compact ? 110.0 : 210.0;
    final values = [...points.map((p) => p.value), ?low, ?high];
    final min = values.reduce(math.min),
        max = values.reduce(math.max),
        pad = math.max((max - min) * .18, 1.0);
    final bottom = min - pad, top = max + pad;
    double y(double v) => h - 28 - (v - bottom) / (top - bottom) * (h - 52);
    return SizedBox(
      height: h,
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _TrendPainter(
                points,
                widget.data.dates,
                start,
                end,
                bottom,
                top,
                p,
                low,
                high,
                widget.data.events
                    .where(
                      (e) =>
                          (e.kind == ContextKind.illness ||
                              e.kind == ContextKind.hospitalization) &&
                          (ChartOptionsScope.maybeOf(context)
                                  ?.visible('layer.ill') ??
                              _local.visible('layer.ill')),
                    )
                    .toList(),
              ),
            ),
          ),
          for (final (i, point) in points.indexed)
            Positioned(
              left: (_x(point.date, start, end, width) - 18).clamp(
                0,
                width - 36,
              ),
              top: (y(point.value) - 18).clamp(0, h - 36),
              width: 36,
              height: 36,
              child: Semantics(
                label: '${_date(point.date)}: ${point.raw} $unit',
                button: true,
                child: InkWell(
                  key: ValueKey(
                    'chart-point-${widget.optionKey}-${compact ? 'weight' : 'main'}-$i',
                  ),
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => setState(
                    () => _selected =
                        '${_date(point.date)}: ${point.raw} $unit${point.detail.isEmpty ? '' : ' · ${point.detail}'}',
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

double _x(
  CalendarDate date,
  CalendarDate start,
  CalendarDate end,
  double width,
) {
  final span = chartDate(end).difference(chartDate(start)).inDays;
  final fraction = span == 0
      ? 0.5
      : chartDate(date).difference(chartDate(start)).inDays / span;
  return 42 + (width - 58) * fraction.clamp(0, 1);
}

class _TrendPainter extends CustomPainter {
  _TrendPainter(
    this.points,
    this.dates,
    this.start,
    this.end,
    this.min,
    this.max,
    this.p,
    this.low,
    this.high,
    this.events,
  );
  final List<TrendPoint> points;
  final List<ContextEvent> events;
  final List<CalendarDate> dates;
  final CalendarDate start, end;
  final double min, max;
  final OrangePalette p;
  final double? low, high;
  @override
  void paint(Canvas canvas, Size size) {
    double y(double v) =>
        size.height - 28 - (v - min) / (max - min) * (size.height - 52);
    void text(String text, Offset at, Color color) {
      final t = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            fontSize: 10,
            color: color,
            fontFamily: 'packages/design_system/Manrope',
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: 120);
      t.paint(
        canvas,
        Offset(at.dx.clamp(0, math.max(0, size.width - t.width)), at.dy),
      );
    }

    for (final event in events) {
      if (event.start.compareTo(end) > 0 ||
          (event.end ?? event.start).compareTo(start) < 0) {
        continue;
      }
      final a = _x(event.start, start, end, size.width),
          b = _x(event.end ?? event.start, start, end, size.width);
      canvas.drawRect(
        Rect.fromLTWH(a, 24, math.max(4, b - a), size.height - 52),
        Paint()
          ..color = (event.kind == ContextKind.hospitalization
              ? p.blueSoft
              : p.orangeSoft),
      );
    }
    if (low != null || high != null) {
      final a = low == null ? size.height - 28 : y(low!),
          b = high == null ? 24.0 : y(high!);
      canvas.drawRect(
        Rect.fromLTRB(42, math.min(a, b), size.width - 16, math.max(a, b)),
        Paint()..color = p.greenSoft.withValues(alpha: .5),
      );
      for (final v in [low, high].whereType<double>()) {
        canvas.drawLine(
          Offset(42, y(v)),
          Offset(size.width - 16, y(v)),
          Paint()
            ..color = p.green
            ..strokeWidth = .7,
        );
        text('$v', Offset(0, y(v) - 6), p.green);
      }
    }
    var previousDateX = double.negativeInfinity;
    for (final d in dates.toSet()) {
      final x = _x(d, start, end, size.width);
      if (x - previousDateX >= 42 && size.width - x >= 36) {
        text(
          '${d.month.toString().padLeft(2, "0")}.${(d.year % 100).toString().padLeft(2, "0")}',
          Offset(x - 13, size.height - 17),
          p.muted,
        );
        previousDateX = x;
      }
      canvas.drawLine(
        Offset(x, 24),
        Offset(x, size.height - 28),
        Paint()..color = p.line,
      );
    }
    Color colorOf(TrendPoint point) => switch (point.position) {
      ReferencePosition.above => p.red,
      ReferencePosition.below => p.blue,
      ReferencePosition.within || null => p.accent,
    };
    for (var i = 1; i < points.length; i++) {
      final a = points[i - 1], b = points[i];
      if (a.date == b.date) continue;
      final startPoint = Offset(_x(a.date, start, end, size.width), y(a.value));
      final endPoint = Offset(_x(b.date, start, end, size.width), y(b.value));
      final paint = Paint()..strokeWidth = 1.65;
      final startColor = colorOf(a), endColor = colorOf(b);
      if (startColor == endColor || startPoint == endPoint) {
        paint.color = endColor;
      } else {
        paint.shader = LinearGradient(colors: [startColor, endColor])
            .createShader(
              Rect.fromLTRB(startPoint.dx, 0, endPoint.dx, size.height),
            );
      }
      canvas.drawLine(startPoint, endPoint, paint);
    }
    for (final (i, point) in points.indexed) {
      final x = _x(point.date, start, end, size.width), color = colorOf(point);
      canvas.drawCircle(
        Offset(x, y(point.value)),
        i >= points.length - 2 ? 5 : 3,
        Paint()..color = color,
      );
      final near =
          i > 0 && x - _x(points[i - 1].date, start, end, size.width) < 32;
      if (!near || i >= points.length - 2) {
        text(
          '${point.raw}${switch (point.position) {
            ReferencePosition.above => ' ↑',
            ReferencePosition.below => ' ↓',
            _ => '',
          }}',
          Offset(x - 12, y(point.value) + (i == points.length - 2 ? 7 : -18)),
          color,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_TrendPainter old) => true;
}

class _DateGridPainter extends CustomPainter {
  _DateGridPainter(this.dates, this.start, this.end, this.p);
  final List<CalendarDate> dates;
  final CalendarDate start, end;
  final OrangePalette p;
  @override
  void paint(Canvas canvas, Size size) {
    for (final d in dates.toSet()) {
      final x = _x(d, start, end, size.width);
      canvas.drawLine(
        Offset(x, 8),
        Offset(x, size.height),
        Paint()
          ..color = p.line
          ..strokeWidth = .7,
      );
      canvas.drawPath(
        Path()
          ..moveTo(x - 3, 2)
          ..lineTo(x + 3, 2)
          ..lineTo(x, 7)
          ..close(),
        Paint()..color = p.accent,
      );
    }
  }

  @override
  bool shouldRepaint(_DateGridPainter old) =>
      old.dates != dates || old.p != p || old.start != start || old.end != end;
}
