import 'lab_visit_editor.dart';
import 'lab_visit_reasons.dart';
import 'local_capture.dart';
import 'local_overview.dart';
import 'upload_context_list.dart';
import '../../capture/capture.dart';

import 'package:design_system/design_system.dart';
import 'package:document_domain/document_domain.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medical_domain/medical_domain.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../../presentation/category_presentation.dart';
import '../../../presentation/reference_widgets.dart';
import 'record_editor.dart';
import 'record_history.dart';
import 'records_view_model.dart';
import '../../reports/reports.dart';
import '../../sync/sync.dart';

enum RecordsSection { summary, results, profile }

class RecordsPage extends StatefulWidget {
  const RecordsPage({
    required this.model,
    required this.section,
    this.onOpenOriginals,
    this.reports,
    this.sync,
    this.onOpenReport,
    this.onOpenSync,
    this.onDiary,
    this.onAddAnalysis,
    this.onAddEvent,
    this.originals = const [],
    this.onOpenOriginal,
    this.onReviewOriginal,
    this.originalsLoading = false,
    this.originalsLoadFailed = false,
    this.onReloadOriginals,
    super.key,
  });
  final RecordsViewModel model;
  final RecordsSection section;
  final VoidCallback? onOpenOriginals;
  final ReportsViewModel? reports;
  final SyncViewModel? sync;
  final VoidCallback? onOpenReport, onOpenSync, onDiary;
  final VoidCallback? onAddAnalysis, onAddEvent, onReloadOriginals;
  final List<OriginalDocument> originals;
  final ValueChanged<String>? onOpenOriginal;
  final ValueChanged<OriginalDocument>? onReviewOriginal;
  final bool originalsLoading, originalsLoadFailed;
  @override
  State<RecordsPage> createState() => _RecordsPageState();
}

class _RecordsPageState extends State<RecordsPage> with WidgetsBindingObserver {
  String _query = '';
  String? _reasonFilter;
  late final LabVisitReasons _reasons;
  AnalysisCategory? _category;
  late CalendarDate _onDate = widget.model.today;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _reasons = LabVisitReasons(
      widget.model.uploadContexts,
      RecordsViewModel.profileId,
    );
    if (widget.section == RecordsSection.results) _reasons.load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _reasons.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      widget.model.load();
      widget.onReloadOriginals?.call();
    }
  }

  void _add(RecordKind kind) => showRecordEditor(context, widget.model, kind);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context), p = OrangePalette.of(context);
    return ListenableBuilder(
      listenable: widget.model,
      builder: (context, _) {
        final model = widget.model;
        final profile = model.profile;
        if (widget.section == RecordsSection.results) {
          return _visitHistory(context);
        }
        return SingleChildScrollView(
          key: PageStorageKey(widget.section),
          padding: const EdgeInsets.fromLTRB(12, 14, 12, 120),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1180),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (profile != null &&
                      widget.section == RecordsSection.summary)
                    LocalOverview(
                      model: model,
                      onAddEvent: () => showLocalEventCapture(context, model),
                      onHistory: widget.onOpenReport,
                    ),
                  if (profile == null)
                    PaperCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  switch (widget.section) {
                                    RecordsSection.summary => l.summary,
                                    RecordsSection.results => l.results,
                                    RecordsSection.profile => l.profile,
                                  },
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall,
                                ),
                              ),
                              IconButton(
                                tooltip: l.localRefresh,
                                onPressed: model.loading || model.saving
                                    ? null
                                    : model.load,
                                icon: const Icon(Icons.refresh),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          if (widget.sync == null)
                            Text(l.localOnly)
                          else
                            ListenableBuilder(
                              listenable: widget.sync!,
                              builder: (context, _) =>
                                  Text(l.syncPending(widget.sync!.pending)),
                            ),
                          if (widget.onOpenSync != null)
                            TextButton.icon(
                              onPressed: widget.onOpenSync,
                              icon: const Icon(Icons.sync),
                              label: Text(l.syncTitle),
                            ),
                          if (widget.onOpenOriginals != null)
                            TextButton.icon(
                              onPressed: widget.onOpenOriginals,
                              icon: const Icon(Icons.folder_open_outlined),
                              label: Text(l.originalsTitle),
                            ),
                          if (profile != null) ...[
                            const SizedBox(height: 12),
                            Text(
                              recordName(profile.record),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  if (model.loading) const LinearProgressIndicator(),
                  if (model.error != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Semantics(
                        liveRegion: true,
                        child: Text(
                          recordsErrorText(l, model.error!),
                          style: TextStyle(color: p.red),
                        ),
                      ),
                    ),
                  const SizedBox(height: 20),
                  if (model.loaded && profile == null)
                    PaperCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l.localEmpty,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 8),
                          Text(l.localStart),
                          const SizedBox(height: 16),
                          FilledButton(
                            key: const Key('create-profile'),
                            onPressed: () => _add(RecordKind.profile),
                            child: Text(l.localCreateProfile),
                          ),
                        ],
                      ),
                    ),
                  if (profile != null) ...[
                    if (widget.section != RecordsSection.summary)
                      RecordActions(
                        onAddEvent: () => showLocalEventCapture(context, model),
                        onDiary:
                            widget.onDiary ??
                            () => showLocalEventCapture(
                              context,
                              model,
                              diary: true,
                            ),
                      ),
                    if (widget.section == RecordsSection.profile) ...[
                      PaperCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (final (label, value) in recordFields(
                              l,
                              profile.record,
                              terminology: model.terminology,
                            ))
                              if (value.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: Text('$label: $value'),
                                ),
                            Wrap(
                              spacing: 8,
                              children: [
                                OutlinedButton(
                                  onPressed: () => showRecordEditor(
                                    context,
                                    model,
                                    RecordKind.profile,
                                    entry: profile,
                                  ),
                                  child: Text(l.localEditProfile),
                                ),
                                TextButton(
                                  onPressed: () => showRecordHistory(
                                    context,
                                    model,
                                    profile.record.id,
                                  ),
                                  child: Text(l.localHistory),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                    if (widget.section != RecordsSection.profile) ...[
                      _heading(
                        l.localResults,
                        l.localAddResult,
                        () => _add(RecordKind.result),
                      ),
                      const SizedBox(height: 12),
                      if (widget.section == RecordsSection.summary) ...[
                        AdaptiveTiles(
                          children: [
                            for (final category in AnalysisCategory.values)
                              _categoryTile(category),
                          ],
                        ),
                        const SizedBox(height: 20),
                      ],
                      if (_category != null) ...[
                        TextField(
                          key: const Key('local-result-search'),
                          onChanged: (q) => setState(() => _query = q),
                          decoration: InputDecoration(
                            labelText: l.localSearch,
                            prefixIcon: const Icon(Icons.search),
                          ),
                        ),
                        if (_category != null)
                          Align(
                            alignment: Alignment.centerLeft,
                            child: InputChip(
                              label: Text(
                                categoryPresentation(context, _category!).title,
                              ),
                              onDeleted: () => setState(() => _category = null),
                            ),
                          ),
                        const SizedBox(height: 12),
                        ..._results().values.expand(
                          (entries) => entries.map(_entry),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ],
                    if (widget.section == RecordsSection.profile) ...[
                      _heading(
                        l.localMedications,
                        l.localAddMedication,
                        () => _add(RecordKind.medication),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        key: const Key('medication-date'),
                        initialValue: _onDate.toString(),
                        decoration: InputDecoration(
                          labelText: '${l.localOnDate} (${l.localDateHint})',
                          errorMaxLines: 3,
                        ),
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        validator: (value) {
                          try {
                            CalendarDate.parse(value ?? '');
                            return null;
                          } catch (_) {
                            return l.localDateInvalid;
                          }
                        },
                        onChanged: (value) {
                          try {
                            final date = CalendarDate.parse(value);
                            setState(() => _onDate = date);
                          } catch (_) {
                            /* Keep the last valid selected date. */
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      ..._entries(RecordKind.medication),
                      const SizedBox(height: 24),
                      _heading(
                        l.localMeasurements,
                        l.localAddMeasurement,
                        () => _add(RecordKind.measurement),
                      ),
                      const SizedBox(height: 12),
                      ..._entries(RecordKind.measurement),
                    ],
                    QuietFold(
                      title: Text(l.localOnly),
                      children: [
                        if (widget.sync != null)
                          ListenableBuilder(
                            listenable: widget.sync!,
                            builder: (context, _) =>
                                Text(l.syncPending(widget.sync!.pending)),
                          ),
                        Wrap(
                          spacing: 8,
                          children: [
                            TextButton.icon(
                              onPressed: model.load,
                              icon: const Icon(Icons.refresh),
                              label: Text(l.localRefresh),
                            ),
                            if (widget.onOpenSync != null)
                              TextButton.icon(
                                onPressed: widget.onOpenSync,
                                icon: const Icon(Icons.sync),
                                label: Text(l.syncTitle),
                              ),
                            if (widget.onOpenOriginals != null)
                              TextButton.icon(
                                onPressed: widget.onOpenOriginals,
                                icon: const Icon(Icons.folder_open_outlined),
                                label: Text(l.originalsTitle),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _heading(String title, String action, VoidCallback onTap) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: 12,
    runSpacing: 8,
    children: [
      Text(title, style: Theme.of(context).textTheme.titleLarge),
      FilledButton.tonal(onPressed: onTap, child: Text(action)),
    ],
  );

  Widget _categoryTile(AnalysisCategory category) {
    final style = categoryPresentation(context, category);
    final count = widget.model
        .ofKind(RecordKind.result)
        .where((e) => (e.record as LabResult).category == category)
        .length;
    final l = AppLocalizations.of(context);
    return ColorTile(
      title: style.title,
      subtitle: l.resultCount(count),
      icon: Icon(style.icon, color: OrangePalette.onBrand),
      color: style.color,
      empty: count == 0,
      footer: Text(l.localManual),
      onTap: () => setState(() => _category = category),
    );
  }

  Widget _visitHistory(BuildContext context) {
    final l = AppLocalizations.of(context), p = OrangePalette.of(context);
    final model = widget.model;
    final results = model.ofKind(RecordKind.result);
    final confirmedOriginalIds = results
        .map((entry) => (entry.record as LabResult).documentSource?.originalId)
        .whereType<String>()
        .toSet();
    final pending = widget.originals.where(
      (original) => !confirmedOriginalIds.contains(original.originalId),
    );
    final busy = model.loading || widget.originalsLoading;

    void addAnalysis() => showAddAnalysis(
      context,
      onManualEntry: () => showLabVisitEditor(context, model),
      showOtherRecords: false,
    );

    return ReferencePage(
      children: [
        VisitHistoryActions(
          onAdd: widget.onAddAnalysis ?? addAnalysis,
          onAddEvent:
              widget.onAddEvent ?? () => showLocalEventCapture(context, model),
          onDiary:
              widget.onDiary ??
              () => showLocalEventCapture(context, model, diary: true),
        ),
        PaperCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionHeading(l.visitHistory),
              const SizedBox(height: 4),
              if (busy) const LinearProgressIndicator(),
              if (model.error != null || widget.originalsLoadFailed)
                Row(
                  children: [
                    Expanded(
                      child: Semantics(
                        liveRegion: true,
                        child: Text(
                          model.error == null
                              ? l.originalsFailed
                              : recordsErrorText(l, model.error!),
                          style: TextStyle(color: p.red),
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: busy
                          ? null
                          : () {
                              model.load();
                              widget.onReloadOriginals?.call();
                            },
                      child: Text(l.retry),
                    ),
                  ],
                ),
              if (!busy &&
                  model.error == null &&
                  !widget.originalsLoadFailed &&
                  results.isEmpty &&
                  pending.isEmpty)
                Text(
                  l.labVisitEmpty,
                  style: TextStyle(color: p.secondary, fontSize: 13),
                ),
              if (results.isNotEmpty) ...[
                const SizedBox(height: 8),
                TextField(
                  key: const Key('local-result-search'),
                  onChanged: (value) => setState(() => _query = value),
                  decoration: InputDecoration(
                    labelText: l.localSearch,
                    prefixIcon: const Icon(Icons.search, size: 18),
                    isDense: true,
                  ),
                ),
              ],
              if (results.isNotEmpty || pending.isNotEmpty)
                ListenableBuilder(
                  listenable: _reasons,
                  builder: (context, _) => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _reasonFilters(context),
                      _visitTable(context, pending),
                    ],
                  ),
                ),
            ],
          ),
        ),
        if (model.uploadContexts != null && model.profile != null)
          LocalUploadContexts(model: model),
        if (model.loaded) ...[
          const SizedBox(height: 8),
          QuietFold(
            title: Text(l.labVisitManage),
            children: [
              if (widget.sync != null)
                ListenableBuilder(
                  listenable: widget.sync!,
                  builder: (context, _) =>
                      Text(l.syncPending(widget.sync!.pending)),
                ),
              Wrap(
                spacing: 8,
                children: [
                  if (model.profile == null)
                    TextButton(
                      key: const Key('create-profile'),
                      onPressed: () => _add(RecordKind.profile),
                      child: Text(l.localCreateProfile),
                    )
                  else
                    TextButton(
                      onPressed: () => _add(RecordKind.result),
                      child: Text(l.localAddResult),
                    ),
                  if (widget.onOpenOriginals != null)
                    TextButton(
                      onPressed: widget.onOpenOriginals,
                      child: Text(l.originalsTitle),
                    ),
                  if (widget.onOpenSync != null)
                    TextButton(
                      onPressed: widget.onOpenSync,
                      child: Text(l.syncTitle),
                    ),
                ],
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _visitTable(BuildContext context, Iterable<OriginalDocument> pending) {
    final l = AppLocalizations.of(context), p = OrangePalette.of(context);
    final visits = _results();
    if (visits.isEmpty && pending.isEmpty) return Text(l.localEmpty);

    Widget cell(Widget child) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 4),
      child: child,
    );
    Widget openLabel(String title, VoidCallback? open, {Key? key}) =>
        TextButton(
          key: key,
          onPressed: open,
          style: TextButton.styleFrom(
            minimumSize: const Size(0, 44),
            padding: const EdgeInsets.symmetric(horizontal: 5),
          ),
          child: Text(title),
        );
    TableRow row({
      required String date,
      required Widget source,
      String? provenance,
      Widget? reason,
      required Widget status,
      VoidCallback? remove,
    }) => TableRow(
      children: [
        cell(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [Text(date), ?reason],
          ),
        ),
        cell(source),
        if (provenance != null) cell(Text(provenance)),
        cell(status),
        if (remove == null)
          const SizedBox.shrink()
        else
          IconButton(
            onPressed: remove,
            tooltip: l.localDelete,
            icon: const Icon(Icons.delete_outline, size: 19),
          ),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = MediaQuery.textScalerOf(context).scale(12) / 12;
        final width = constraints.maxWidth;
        final minWidth = 290 * scale;
        final showProvenance = width >= 670 * scale;
        final table = SizedBox(
          width: width < minWidth ? minWidth : width,
          child: DefaultTextStyle.merge(
            style: const TextStyle(fontSize: 12),
            child: Table(
              columnWidths: {
                0: const FlexColumnWidth(1),
                1: const FlexColumnWidth(1.45),
                if (showProvenance) 2: const FlexColumnWidth(1),
                showProvenance ? 3 : 2: const FlexColumnWidth(1.05),
                showProvenance ? 4 : 3: const FixedColumnWidth(44),
              },
              defaultVerticalAlignment: TableCellVerticalAlignment.middle,
              border: TableBorder(horizontalInside: BorderSide(color: p.line)),
              children: [
                TableRow(
                  children: [
                    for (final label in [
                      l.dateLabel,
                      l.labShort,
                      if (showProvenance) l.labVisitInputMethod,
                      l.statusLabel,
                      '',
                    ])
                      cell(Text(label, style: TextStyle(color: p.secondary))),
                  ],
                ),
                for (final original in pending)
                  row(
                    date: '—',
                    source: openLabel(
                      original.fileName,
                      widget.onOpenOriginal == null
                          ? null
                          : () => widget.onOpenOriginal!(original.originalId),
                    ),
                    provenance: showProvenance ? l.labVisitFromFile : null,
                    status: widget.onReviewOriginal == null
                        ? Text(l.uploadNeedsReview)
                        : openLabel(
                            l.uploadNeedsReview,
                            () => widget.onReviewOriginal!(original),
                          ),
                  ),
                for (final visit in visits.entries)
                  row(
                    date: _visitDate(visit.key.$1, visit.key.$4),
                    source: openLabel(
                      visit.key.$2.isEmpty
                          ? l.labVisitSourceLabel
                          : visit.key.$2,
                      () => _openVisit(visit.key, visit.value),
                      key: const ValueKey('open-lab-visit'),
                    ),
                    provenance: showProvenance
                        ? _visitProvenance(l, visit.value)
                        : null,
                    reason: widget.model.uploadContexts != null
                        ? _reasonButton(
                            (visit.value.first.record as LabResult).visitId,
                          )
                        : null,
                    status: StatusPill(
                      label: l.verified,
                      color: p.green,
                      background: p.greenSoft,
                    ),
                    remove:
                        (visit.value.first.record as LabResult).visitId ==
                                null ||
                            widget.model.saving
                        ? null
                        : () => _deleteVisit(visit.key.$3!),
                  ),
              ],
            ),
          ),
        );
        return width < minWidth
            ? SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: table,
              )
            : table;
      },
    );
  }

  String _visitDate(CalendarDate date, int? minute, {bool full = false}) {
    final local = MaterialLocalizations.of(context);
    final value = DateTime(date.year, date.month, date.day);
    final day = Localizations.localeOf(context).languageCode == 'ru'
        ? DateFormat(full ? 'dd.MM.yyyy' : 'dd.MM.yy', 'ru').format(value)
        : local.formatCompactDate(value);
    if (minute == null) return day;
    return '$day\n${local.formatTimeOfDay(TimeOfDay(hour: minute ~/ 60, minute: minute % 60))}';
  }

  String _visitProvenance(AppLocalizations l, Iterable<RecordEntry> entries) =>
      entries.any((entry) => (entry.record as LabResult).documentSource != null)
      ? l.labVisitFromFile
      : l.labVisitFromManual;

  Widget? _reasonButton(String? visitId) {
    if (visitId == null) return null;
    final l = AppLocalizations.of(context), reason = _reasons.reasons[visitId];
    return TextButton(
      onPressed: () => _chooseReason(visitId),
      style: TextButton.styleFrom(
        minimumSize: const Size(0, 44),
        padding: EdgeInsets.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Text(
        reason == null ? l.reasonAdd : visitReasonLabel(l, reason),
        style: const TextStyle(fontSize: 11),
      ),
    );
  }

  Future<void> _openVisit(
    (CalendarDate, String, String?, int?) visit,
    List<RecordEntry> entries,
  ) => showReferenceSheet(
    context,
    [
      visit.$2,
      _visitDate(visit.$1, visit.$4, full: true),
    ].where((v) => v.isNotEmpty).join(' · '),
    ListenableBuilder(
      listenable: widget.model,
      builder: (context, _) {
        final l = AppLocalizations.of(context);
        final entryIds = entries.map((entry) => entry.record.id).toSet();
        final current = widget.model
            .ofKind(RecordKind.result)
            .where((entry) => entryIds.contains(entry.record.id));
        final originals = entries
            .map(
              (entry) => (entry.record as LabResult).documentSource?.originalId,
            )
            .whereType<String>()
            .toSet();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(_visitProvenance(l, entries)),
            const SizedBox(height: 8),
            for (final entry in current) _entry(entry, showReference: true),
            if (widget.onOpenOriginal != null)
              for (final id in originals)
                TextButton(
                  onPressed: () => widget.onOpenOriginal!(id),
                  child: Text(l.originalsPreview),
                ),
          ],
        );
      },
    ),
  );

  Widget _reasonFilters(BuildContext context) {
    final l = AppLocalizations.of(context);
    final visits = widget.model
        .ofKind(RecordKind.result)
        .map((entry) => (entry.record as LabResult).visitId)
        .whereType<String>()
        .toSet();
    final counts = <String, int>{};
    for (final visit in visits) {
      if (_reasons.reasons[visit] case final reason?) {
        counts.update(reason, (count) => count + 1, ifAbsent: () => 1);
      }
    }
    if (counts.isEmpty && !_reasons.failed) return const SizedBox.shrink();
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(l.visitReason),
        for (final reason in [null, ...counts.keys])
          OptionChip(
            label: Text(
              reason == null
                  ? l.allOption
                  : '${visitReasonLabel(l, reason)} ${counts[reason]}',
            ),
            selected:
                reason ==
                (_reasonFilter != null && counts.containsKey(_reasonFilter)
                    ? _reasonFilter
                    : null),
            onSelected: (_) => setState(() => _reasonFilter = reason),
          ),
        if (_reasons.failed)
          TextButton(onPressed: _reasons.load, child: Text(l.retry)),
      ],
    );
  }

  Future<void> _chooseReason(String visit) async {
    final l = AppLocalizations.of(context);
    var saving = false;
    await showReferenceSheet(
      context,
      l.visitReason,
      StatefulBuilder(
        builder: (context, update) => ListenableBuilder(
          listenable: _reasons,
          builder: (context, _) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              VisitReasonPicker(
                value: _reasons.reasons[visit] ?? '',
                customReasons: _reasons.custom,
                enabled: !saving,
                onAdd: _reasons.remember,
                onSelected: (value) async {
                  if (saving) return;
                  update(() => saving = true);
                  final saved = await _reasons.choose(visit, value);
                  if (!context.mounted) return;
                  if (saved) {
                    Navigator.pop(context);
                  } else {
                    update(() => saving = false);
                  }
                },
              ),
              if (_reasons.failed) Text(l.uploadContextSaveFailed),
            ],
          ),
        ),
      ),
    );
    if (mounted &&
        !widget.model
            .ofKind(RecordKind.result)
            .map((e) => _reasons.reasons[(e.record as LabResult).visitId])
            .contains(_reasonFilter)) {
      setState(() => _reasonFilter = null);
    }
  }

  Map<(CalendarDate, String, String?, int?), List<RecordEntry>> _results() {
    final all = widget.model.ofKind(RecordKind.result);
    final activeReason =
        all.any(
          (entry) =>
              _reasons.reasons[(entry.record as LabResult).visitId] ==
              _reasonFilter,
        )
        ? _reasonFilter
        : null;
    final entries =
        all.where((e) {
          final r = e.record as LabResult;
          return (activeReason == null ||
                  _reasons.reasons[r.visitId] == activeReason) &&
              (_category == null || r.category == _category) &&
              '${r.name} ${r.value.raw} ${r.laboratory}'.toLowerCase().contains(
                _query.toLowerCase(),
              );
        }).toList()..sort((a, b) {
          final first = a.record as LabResult, second = b.record as LabResult;
          final byDate = second.date.compareTo(first.date);
          if (byDate != 0) return byDate;
          return (second.visitMinuteOfDay ?? -1).compareTo(
            first.visitMinuteOfDay ?? -1,
          );
        });
    final visits = <(CalendarDate, String, String?, int?), List<RecordEntry>>{};
    for (final entry in entries) {
      final result = entry.record as LabResult;
      visits
          .putIfAbsent((
            result.date,
            result.laboratory,
            result.visitId ?? result.documentSource?.originalId,
            result.visitMinuteOfDay,
          ), () => [])
          .add(entry);
    }
    return visits;
  }

  Future<void> _deleteVisit(String id) async {
    final model = widget.model, l = AppLocalizations.of(context);
    final entries = model.ofKind(RecordKind.result).where((entry) {
      final result = entry.record as LabResult;
      return result.visitId == id;
    }).toList();
    if (entries.isEmpty) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.labVisitDeleteTitle),
        content: Text(l.labVisitDeleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.localCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.localDelete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await model.saveBatch([
      for (final entry in entries)
        RecordMutation(
          operationId: model.newId(),
          record: entry.record,
          expectedRevision: entry.revision,
          delete: true,
        ),
    ]);
  }

  List<Widget> _entries(RecordKind kind) {
    final entries = widget.model.ofKind(kind);
    entries.sort((a, b) {
      CalendarDate date(HealthRecord r) =>
          r is MedicationCourse ? r.start : (r as HomeMeasurement).date;
      return date(b.record).compareTo(date(a.record));
    });
    return entries.isEmpty
        ? [Text(AppLocalizations.of(context).localEmpty)]
        : [for (final e in entries) _entry(e)];
  }

  Widget _entry(RecordEntry entry, {bool showReference = false}) {
    final r = entry.record, l = AppLocalizations.of(context);
    final subtitle = switch (r) {
      MedicalProfile() => '',
      LabResult() => [
        '${r.date} · ${r.value.raw} ${r.unit}'.trim(),
        r.laboratory,
        if (showReference && r.reference.isNotEmpty)
          '${l.localReference}: ${r.reference}',
      ].where((line) => line.isNotEmpty).join('\n'),
      MedicationCourse() =>
        '${r.start} — ${r.end ?? '…'} · ${r.dosage}\n${r.schedule}'
            '${r.activeOn(_onDate) ? '\n${l.localActive} · $_onDate' : ''}',
      HomeMeasurement() => '${r.date} · ${r.value.raw} ${r.unit}\n${r.source}',
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: PaperCard(
        padding: EdgeInsets.zero,
        stripe: r is LabResult
            ? categoryPresentation(context, r.category).color
            : null,
        child: ListTile(
          key: Key('local-record-${r.id}'),
          contentPadding: const EdgeInsets.all(16),
          isThreeLine: false,
          leading: r is LabResult
              ? Icon(
                  categoryPresentation(context, r.category).icon,
                  color: categoryPresentation(context, r.category).color,
                )
              : null,
          title: Text(recordName(r)),
          subtitle: Text(subtitle.trim()),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _details(entry),
        ),
      ),
    );
  }

  Future<void> _details(RecordEntry entry) async {
    final l = AppLocalizations.of(context), record = entry.record;
    final edit = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(recordName(record)),
        content: SizedBox(
          width: 600,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (record is LabResult)
                  Text(categoryPresentation(context, record.category).title),
                for (final (label, value) in recordFields(
                  l,
                  record,
                  terminology: widget.model.terminology,
                ))
                  if (value.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text('$label: $value'),
                    ),
                Text(
                  record is LabResult && record.documentSource != null
                      ? l.processingImported
                      : l.localManual,
                ),
                if (record is LabResult) ...[
                  const SizedBox(height: 12),
                  Text(l.localNoInterpretation),
                ],
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () =>
                showRecordHistory(context, widget.model, record.id),
            child: Text(l.localHistory),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.localClose),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.localEdit),
          ),
        ],
      ),
    );
    if (edit == true && mounted) {
      await showRecordEditor(context, widget.model, record.kind, entry: entry);
    }
  }
}
