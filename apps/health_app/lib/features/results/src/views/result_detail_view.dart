import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../presentation/demo_catalog.dart';
import '../../../../presentation/reference_labels.dart';
import '../../../../presentation/result_actions.dart';
import '../view_models/result_detail_state.dart';
import '../view_models/result_explanation.dart';
import '../view_models/result_presentation.dart';
import '../widgets/result_actions_view.dart';
import '../../../../presentation/context_chart_data.dart';
import '../../../charts/charts.dart';
import 'result_synthetic_blank.dart';

class ResultDetailView extends StatefulWidget {
  const ResultDetailView({
    required this.catalog,
    required this.result,
    this.readOnly = false,
    super.key,
  });
  final DemoCatalog catalog;
  final DemoResult result;
  final bool readOnly;
  @override
  State<ResultDetailView> createState() => _ResultDetailViewState();
}

class _ResultDetailViewState extends State<ResultDetailView> {
  bool _explain = false;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context),
        p = OrangePalette.of(context),
        result = widget.result,
        state = ResultDetailState(widget.catalog, result),
        dates = result.points.map((p) => demoCalendarDate(p.date)).toList();
    final actions = ResultActionsScope.maybeOf(context);
    Future<void> open(DemoPoint point) => widget.readOnly
        ? showResultSyntheticBlank(
            context,
            widget.catalog,
            point.visit,
            readOnly: true,
            allowedResultIds: {result.id},
          )
        : actions != null
        ? actions.openVisit(context, point.visit)
        : showResultSyntheticBlank(context, widget.catalog, point.visit);
    final main = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ResultHistoryTable(
          catalog: widget.catalog,
          result: result,
          onOpen: open,
        ),
        const SizedBox(height: 6),
        Text(
          '${l.labReference}: ${result.reference}',
          style: TextStyle(color: p.secondary, fontSize: 12),
        ),
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            key: ValueKey('result-explain-${result.id}'),
            onPressed: () => setState(() => _explain = !_explain),
            icon: const Icon(Icons.auto_awesome_outlined, size: 17),
            label: Text(l.resultUIExplain),
          ),
        ),
        Offstage(
          offstage: !_explain,
          child: _Explanation(catalog: widget.catalog, result: result),
        ),
        ContextChart(
          data: state.chart,
          optionKey: 'result.${result.id}',
          layers: true,
        ),
        const SizedBox(height: 12),
        MedicineContextView(courses: state.medications, dates: dates),
        const SizedBox(height: 12),
        Text(
          l.sourceDisclaimer,
          style: TextStyle(fontSize: 11, color: p.muted),
        ),
      ],
    );
    return LayoutBuilder(
      builder: (context, c) {
        final wide =
            !widget.readOnly &&
            c.maxWidth >= 760 &&
            MediaQuery.textScalerOf(context).scale(13) < 20;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (wide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 3, child: main),
                  const SizedBox(width: 18),
                  Expanded(child: ResultActionsView(result: result)),
                ],
              )
            else
              main,
            if (!widget.readOnly && !wide) ...[
              const SizedBox(height: 16),
              ResultActionsView(result: result),
            ],
          ],
        );
      },
    );
  }
}

class _ResultHistoryTable extends StatelessWidget {
  const _ResultHistoryTable({
    required this.catalog,
    required this.result,
    required this.onOpen,
  });
  final DemoCatalog catalog;
  final DemoResult result;
  final Future<void> Function(DemoPoint) onOpen;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context),
        p = OrangePalette.of(context),
        points = result.points.reversed.toList(),
        unit = result.unit == '—' ? '' : result.unit;
    final scale = MediaQuery.textScalerOf(context).scale(11) / 11;
    return LayoutBuilder(
      builder: (context, c) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          width: c.maxWidth < 330 * scale ? 330 * scale : c.maxWidth,
          child: Table(
            columnWidths: const {
              0: FlexColumnWidth(1.1),
              1: FlexColumnWidth(1),
              2: FlexColumnWidth(.7),
              3: FlexColumnWidth(1.3),
            },
            defaultVerticalAlignment: TableCellVerticalAlignment.middle,
            border: TableBorder(horizontalInside: BorderSide(color: p.line)),
            children: [
              TableRow(
                decoration: BoxDecoration(color: p.paper),
                children: [
                  for (final (index, label) in [
                    l.resultUIDate,
                    l.resultUIValue,
                    l.resultUIChange,
                    l.resultUILaboratory,
                  ].indexed)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 8,
                        horizontal: 4,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            label,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: p.muted,
                            ),
                          ),
                          if (index == 1 && unit.isNotEmpty)
                            Text(
                              unit,
                              style: TextStyle(fontSize: 10, color: p.muted),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
              for (final (i, point) in points.indexed)
                TableRow(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 7,
                        horizontal: 2,
                      ),
                      child: TextButton(
                        key: ValueKey(
                          'result-blank-${result.id}-${point.visit}',
                        ),
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(0, 32),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        onPressed: () => onOpen(point),
                        child: Text(
                          point.date,
                          style: const TextStyle(fontSize: 11),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(4),
                      child: Text(
                        '${point.raw}${point.status == 'high'
                            ? ' ↑'
                            : point.status == 'low'
                            ? ' ↓'
                            : ''}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: point.status == 'high'
                              ? p.red
                              : point.status == 'low'
                              ? p.blue
                              : p.green,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(4),
                      child: Text(
                        demoResultDelta(
                              point,
                              i + 1 < points.length ? points[i + 1] : null,
                            ) ??
                            '—',
                        style: TextStyle(fontSize: 11, color: p.secondary),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(4),
                      child: Text(
                        catalog.labs[point.visit],
                        style: TextStyle(fontSize: 10, color: p.secondary),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Explanation extends StatelessWidget {
  const _Explanation({required this.catalog, required this.result});
  final DemoCatalog catalog;
  final DemoResult result;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context),
        p = OrangePalette.of(context),
        entry = resultExplanation(l, result.name),
        delta = demoResultDelta(result.current, result.previous);
    Widget section(String heading, String body) => Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            heading,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(body, style: TextStyle(fontSize: 12, color: p.secondary)),
        ],
      ),
    );
    return Container(
      key: ValueKey('result-explanation-${result.id}'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.accentSoft,
        border: Border.all(color: p.line),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l.resultUIExplanation,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
          Text(
            l.resultUIReferenceDemo,
            style: TextStyle(fontSize: 10, color: p.muted),
          ),
          section(
            l.resultUIWhat,
            entry?.what ??
                l.resultUIGroupFallback(systemTitle(context, result.systemId)),
          ),
          section(
            l.resultUIFacts,
            [
              if (result.current != null)
                l.resultUILatestFact(
                  result.current!.raw,
                  result.unit == '—' ? '' : result.unit,
                  result.reference,
                ),
              l.resultUIOutsideCount(
                result.points.length,
                result.points
                    .where((p) => p.status == 'high' || p.status == 'low')
                    .length,
              ),
              if (delta != null) l.resultUIChangeFact(delta),
            ].join(' '),
          ),
          section(l.resultUIWhy, entry?.why ?? l.resultUIExplainFallback),
          section(
            l.resultUIInfluences,
            entry?.influences ?? l.resultUIInfluencesFallback,
          ),
          section(
            l.resultUIQuestions,
            '• ${l.resultUIQuestionRepeat}\n• ${l.resultUIQuestionContext}\n• ${l.resultUIQuestionMore}',
          ),
          const SizedBox(height: 12),
          Text(
            '${l.resultUIExplainNotice}${entry == null ? ' ${l.resultUINoExplanation}' : ''}',
            style: TextStyle(fontSize: 11, color: p.muted),
          ),
        ],
      ),
    );
  }
}
