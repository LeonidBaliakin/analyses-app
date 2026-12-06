import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medical_domain/medical_domain.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../presentation/demo_catalog.dart';
import '../../../../presentation/reference_labels.dart';
import '../../../../presentation/reference_widgets.dart';
import '../../../history/history.dart';
import 'result_detail_view.dart';
import 'system_results_view.dart';
import '../demo_history.dart';

Color _statusColor(BuildContext context, String status) {
  final p = OrangePalette.of(context);
  return status == 'high'
      ? p.red
      : status == 'low'
      ? p.blue
      : p.green;
}

String _statusLabel(BuildContext context, String status) {
  final l = AppLocalizations.of(context);
  return status == 'high'
      ? l.aboveRange
      : status == 'low'
      ? l.belowRange
      : l.inRange;
}

Future<void> showSystemResults(
  BuildContext context,
  DemoCatalog catalog,
  DemoSystem system, {
  bool readOnly = false,
}) => showReferenceSheet(
  context,
  systemTitle(context, system.id),
  SystemResultsView(catalog: catalog, system: system, readOnly: readOnly),
  orange: true,
  maxWidth: 1050,
  contentPadding: EdgeInsets.zero,
);

Future<void> showResultFilter(
  BuildContext context,
  DemoCatalog catalog,
  int filter, {
  bool readOnly = false,
}) {
  final l = AppLocalizations.of(context);
  final rows = catalog.results
      .where(
        (r) => filter == 2
            ? catalog.olderIds.contains(r.id)
            : catalog.latestIds.contains(r.id) &&
                  (filter == 0
                      ? r.status == 'ok'
                      : filter == 1
                      ? (r.status == 'high' || r.status == 'low')
                      : true),
      )
      .toList();
  return showReferenceSheet(
    context,
    [l.inRange, l.outOfRange, l.notRecently, l.allResults][filter],
    _FilteredResults(
      catalog: catalog,
      results: rows,
      readOnly: readOnly,
      search: filter == 3,
    ),
  );
}

Future<void> showComparison(
  BuildContext context,
  DemoCatalog catalog, {
  bool readOnly = false,
}) {
  final l = AppLocalizations.of(context);
  return showReferenceSheet(
    context,
    l.visitCompare(catalog.dates[catalog.dates.length - 2]),
    _ResultList(
      catalog: catalog,
      results: catalog.results
          .where((r) => catalog.latestIds.contains(r.id))
          .toList(),
      compare: true,
      readOnly: readOnly,
    ),
    fullscreen: true,
  );
}

class _FilteredResults extends StatefulWidget {
  const _FilteredResults({
    required this.catalog,
    required this.results,
    required this.readOnly,
    required this.search,
  });
  final DemoCatalog catalog;
  final List<DemoResult> results;
  final bool readOnly, search;
  @override
  State<_FilteredResults> createState() => _FilteredResultsState();
}

class _FilteredResultsState extends State<_FilteredResults> {
  String query = '';
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context), p = OrangePalette.of(context);
    final rows = widget.results
        .where((r) => r.name.toLowerCase().contains(query.trim().toLowerCase()))
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.search)
          TextField(
            key: const Key('result-filter-name'),
            onChanged: (v) => setState(() => query = v),
            decoration: InputDecoration(
              hintText: l.resultUIFilterName,
              prefixIcon: const Icon(Icons.search, size: 18),
            ),
          ),
        if (rows.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(l.noMatches),
          ),
        for (final system in widget.catalog.systems)
          if (rows.any((r) => r.systemId == system.id)) ...[
            Padding(
              padding: const EdgeInsets.only(top: 14, bottom: 6),
              child: Text(
                systemTitle(context, system.id),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: p.muted,
                ),
              ),
            ),
            _ResultList(
              catalog: widget.catalog,
              results: rows.where((r) => r.systemId == system.id).toList(),
              readOnly: widget.readOnly,
            ),
          ],
      ],
    );
  }
}

class _ResultList extends StatelessWidget {
  const _ResultList({
    required this.catalog,
    required this.results,
    this.compare = false,
    this.readOnly = false,
  });
  final DemoCatalog catalog;
  final List<DemoResult> results;
  final bool compare, readOnly;
  @override
  Widget build(BuildContext context) {
    final p = OrangePalette.of(context);
    return Column(
      children: [
        for (final result in results)
          InkWell(
            onTap: () =>
                showResultDetails(context, catalog, result, readOnly: readOnly),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: p.line)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          result.name,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          systemTitle(context, result.systemId),
                          style: TextStyle(fontSize: 11, color: p.muted),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        if (compare && result.previous != null)
                          Text(
                            result.previous!.raw,
                            style: TextStyle(fontSize: 11, color: p.muted),
                          ),
                        Text(
                          '${result.current?.raw ?? '—'} ${result.unit}',
                          textAlign: TextAlign.end,
                          style: TextStyle(
                            color: _statusColor(context, result.status),
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          _statusLabel(context, result.status),
                          style: TextStyle(
                            fontSize: 10,
                            color: _statusColor(context, result.status),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(Icons.chevron_right, size: 17, color: p.muted),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

Future<void> showResultDetails(
  BuildContext context,
  DemoCatalog catalog,
  DemoResult result, {
  bool readOnly = false,
}) => showReferenceSheet(
  context,
  result.name,
  ResultDetailView(catalog: catalog, result: result, readOnly: readOnly),
  orange: true,
  maxWidth: 1050,
);

Future<void> showHistory(
  BuildContext context,
  DemoCatalog catalog, {
  Future<bool> Function(String, String)? export,
  bool readOnly = false,
}) => Navigator.of(context, rootNavigator: true).push<void>(
  MaterialPageRoute(
    fullscreenDialog: true,
    builder: (context) => Scaffold(
      body: SafeArea(
        child: DemoHistoryPage(
          catalog: catalog,
          export: export,
          readOnly: readOnly,
          onClose: () => Navigator.of(context).pop(),
        ),
      ),
    ),
  ),
);

class DemoHistoryPage extends StatefulWidget {
  const DemoHistoryPage({
    required this.catalog,
    this.export,
    this.exportPdf,
    this.selectedSystemIds,
    this.readOnly = false,
    this.onClose,
    this.onShareReport,
    this.historyPreferences,
    this.saveHistoryPreferences,
    super.key,
  });
  final DemoCatalog catalog;
  final Set<int>? selectedSystemIds;
  final bool readOnly;
  final HistoryPdfExporter? exportPdf;
  final Future<bool> Function(String, String)? export;
  final VoidCallback? onClose;
  final ValueChanged<HistoryPrintSnapshot>? onShareReport;
  final List<String>? historyPreferences;
  final ValueChanged<List<String>>? saveHistoryPreferences;
  @override
  State<DemoHistoryPage> createState() => _DemoHistoryPageState();
}

class _DemoHistoryPageState extends State<DemoHistoryPage> {
  HistoryViewModel? _model;
  bool _exporting = false;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final now = DateTime.now();
    if (_model == null) {
      _model = HistoryViewModel(
        demoHistoryData(context, widget.catalog),
        today: CalendarDate(now.year, now.month, now.day),
        preferences: widget.selectedSystemIds == null
            ? widget.historyPreferences
            : null,
        savePreferences: widget.selectedSystemIds == null
            ? widget.saveHistoryPreferences
            : null,
      );
      if (widget.selectedSystemIds case final ids?) {
        for (final result in widget.catalog.results.where(
          (r) => ids.contains(r.systemId),
        )) {
          _model!.select(result.id);
        }
      }
    } else {
      _model!.updateData(demoHistoryData(context, widget.catalog));
    }
  }

  @override
  void dispose() {
    _model?.dispose();
    super.dispose();
  }

  Future<void> _export({bool share = false}) async {
    if (_exporting) return;
    setState(() => _exporting = true);
    final l = AppLocalizations.of(context);
    try {
      final snapshot = _model!.printSnapshot();
      final saved = widget.exportPdf != null
          ? await widget.exportPdf!(snapshot, l.localeName, share)
          : await widget.export!(
              'analysis-history.html',
              historyDocument(_model!, l),
            );
      if (saved && mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l.historyExportHint)));
      }
    } on Exception {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l.reportExportError)));
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) => AnalysisHistoryView(
    model: _model!,
    onClose: widget.onClose,
    onShareReport: widget.onShareReport,
    onOpenRow: (row) => showResultDetails(
      context,
      widget.catalog,
      widget.catalog.result(row.id),
      readOnly: widget.readOnly,
    ),
    onExport: widget.export == null && widget.exportPdf == null
        ? null
        : _export,
    onShare: widget.exportPdf == null || widget.readOnly
        ? null
        : () => _export(share: true),
    exporting: _exporting,
  );
}

Future<void> showDemoActivity(
  BuildContext context,
  DemoCatalog catalog, {
  bool diary = false,
}) {
  final l = AppLocalizations.of(context);
  final events =
      demoHistoryData(context, catalog).events
          .where((e) => !diary || e.kind == HistoryEventKind.measurement)
          .toList()
        ..sort((a, b) => b.start.compareTo(a.start));
  return showReferenceSheet(
    context,
    diary ? l.measurementDiary : l.visitEvents,
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.demoTitle),
        for (var i = 0; i < events.length; i++) ...[
          if (i == 0 ||
              events[i - 1].start.month != events[i].start.month ||
              events[i - 1].start.year != events[i].start.year)
            Padding(
              padding: const EdgeInsets.only(top: 16, bottom: 8),
              child: Text(
                '${events[i].start.year}-${events[i].start.month.toString().padLeft(2, '0')}',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(events[i].name),
            subtitle: Text('${events[i].start} · ${events[i].detail}'),
          ),
        ],
        if (events.isEmpty) Text(l.historyNoEvents),
      ],
    ),
    fullscreen: true,
  );
}
