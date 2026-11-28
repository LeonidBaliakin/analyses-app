import 'dart:math' as math;

import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medical_domain/medical_domain.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../../presentation/reference_widgets.dart';
import '../../history/history.dart';
import '../../charts/charts.dart';
import 'access_models.dart';

/// An isolated synthetic snapshot. Never switches the editable local profile.
class ReadOnlySharedPage extends StatefulWidget {
  const ReadOnlySharedPage({
    required this.data,
    this.profileInfo,
    this.period,
    required this.today,
    required this.subject,
    this.exportPdf,
    super.key,
  });
  final HistoryData data;
  final ReadOnlyProfileInfo? profileInfo;
  final ReportPeriod? period;
  final CalendarDate today;
  final String subject;
  final HistoryPdfExporter? exportPdf;
  @override
  State<ReadOnlySharedPage> createState() => _ReadOnlySharedPageState();
}

class _ReadOnlySharedPageState extends State<ReadOnlySharedPage> {
  late final history = HistoryViewModel(
    widget.data,
    today: widget.today,
    period: widget.period,
    allPeriod: widget.period,
  );
  int tab = 0;
  bool exporting = false, failed = false;
  @override
  void initState() {
    super.initState();
    if (widget.data.events.isNotEmpty) history.toggleEvents();
  }

  @override
  void dispose() {
    history.dispose();
    super.dispose();
  }

  Future<void> export(bool share) async {
    if (exporting || widget.exportPdf == null) return;
    setState(() => exporting = true);
    final snapshot = history.printSnapshot(profile: widget.subject),
        language = AppLocalizations.of(context).localeName;
    try {
      final saved = await widget.exportPdf!(snapshot, language, share);
      if (mounted) setState(() => failed = !saved);
    } catch (_) {
      if (mounted) setState(() => failed = true);
    } finally {
      if (mounted) setState(() => exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context), p = OrangePalette.of(context);
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, c) => SingleChildScrollView(
            child: SizedBox(
              height: math.max(
                c.maxHeight,
                MediaQuery.textScalerOf(context).scale(220) + 180,
              ),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 8, 4),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.subject,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                l.accessReadOnlyNotice,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontSize: 11, color: p.muted),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          key: const Key('shared-view-close'),
                          onPressed: () => Navigator.of(context).pop(),
                          tooltip: l.accessExitView,
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        for (final (i, label) in [
                          l.summary,
                          if (widget.profileInfo != null) l.profile,
                          l.accessHistoryTab,
                        ].indexed)
                          OptionChip(
                            label: Text(label),
                            selected: tab == i,
                            onSelected: (_) => setState(() => tab = i),
                          ),
                      ],
                    ),
                  ),
                  if (failed)
                    Text(l.reportExportError, style: TextStyle(color: p.red)),
                  Expanded(
                    child: IndexedStack(
                      index: tab,
                      children: [
                        ReferencePage(
                          children: [
                            Text(
                              l.accessSameDemo,
                              style: TextStyle(color: p.muted, fontSize: 12),
                            ),
                            const SizedBox(height: 12),
                            PaperCard(
                              child: Text(
                                l.accessPreviewCount(widget.data.rows.length),
                              ),
                            ),
                            for (final group
                                in widget.data.rows.map((r) => r.group).toSet())
                              Padding(
                                padding: const EdgeInsets.only(top: 12),
                                child: PaperCard(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        group,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      for (final row in widget.data.rows.where(
                                        (r) => r.group == group,
                                      ))
                                        ListTile(
                                          contentPadding: EdgeInsets.zero,
                                          dense: true,
                                          title: Text(
                                            row.name,
                                            style: const TextStyle(
                                              fontSize: 12,
                                            ),
                                          ),
                                          subtitle: Text(
                                            row.points.lastOrNull == null
                                                ? '—'
                                                : '${row.points.last.date} · ${row.points.last.value} ${row.points.last.unit}',
                                            style: const TextStyle(
                                              fontSize: 11,
                                            ),
                                          ),
                                          onTap: () => showSharedRowDetails(
                                            context,
                                            row,
                                            widget.data.events,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                        if (widget.profileInfo != null)
                          ReferencePage(
                            children: [
                              PaperCard(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Text(
                                      l.profile,
                                      style: const TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    for (final pair in [
                                      (l.nameLabel, widget.profileInfo!.name),
                                      (
                                        l.birthDate,
                                        widget.profileInfo!.birthDate,
                                      ),
                                      (
                                        l.accessHeight,
                                        widget.profileInfo!.height,
                                      ),
                                      (l.accessCity, widget.profileInfo!.city),
                                    ])
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 6,
                                        ),
                                        child: Text('${pair.$1}: ${pair.$2}'),
                                      ),
                                    Text(
                                      l.accessSameDemo,
                                      style: TextStyle(
                                        color: p.muted,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        AnalysisHistoryView(
                          model: history,
                          onClose: () => Navigator.of(context).pop(),
                          onOpenRow: (r) => showSharedRowDetails(
                            context,
                            r,
                            widget.data.events,
                          ),
                          onExport: widget.exportPdf == null
                              ? null
                              : () => export(false),
                          onShare: widget.exportPdf == null
                              ? null
                              : () => export(true),
                          exporting: exporting,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The receiver can inspect only the already filtered snapshot. No lookup into
/// the sender's full catalog, original documents or global result navigation.
Future<void> showSharedRowDetails(
  BuildContext context,
  HistoryRow row,
  List<HistoryEvent> events,
) => showReferenceSheet(
  context,
  row.name,
  Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(AppLocalizations.of(context).accessReadOnlyNotice),
      ContextChart(
        optionKey: 'shared.${row.id}',
        layers: true,
        data: ContextChartData(
          dates: row.points.map((p) => p.date).toList(),
          unit: row.points.firstOrNull?.unit ?? '',
          points: [
            for (final p in row.points)
              if (RegExp(r'^[+-]?\d+(?:[.,]\d+)?$').hasMatch(p.value.trim()))
                TrendPoint(
                  p.date,
                  double.parse(p.value.replaceAll(',', '.')),
                  p.value,
                  detail: [
                    p.source,
                    p.reference,
                    p.details,
                  ].where((s) => s.isNotEmpty).join(' · '),
                ),
          ],
          events: [
            for (final e in events.where(
              (e) =>
                  e.kind == HistoryEventKind.medication ||
                  e.kind == HistoryEventKind.illness,
            ))
              ContextEvent(
                id: e.id,
                name: e.name,
                start: e.start,
                end: e.end,
                kind: e.kind == HistoryEventKind.medication
                    ? ContextKind.medication
                    : ContextKind.illness,
                detail: e.detail,
              ),
          ],
        ),
      ),
      for (final e in events.where(
        (e) =>
            e.kind != HistoryEventKind.medication &&
            e.kind != HistoryEventKind.illness,
      ))
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Text('${e.start} · ${e.name}\n${e.detail}'),
        ),
      for (final p in row.points.reversed)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(
            '${p.date} · ${p.value} ${p.unit} · ${p.source}\n${p.reference}\n${p.details}',
          ),
        ),
    ],
  ),
);
