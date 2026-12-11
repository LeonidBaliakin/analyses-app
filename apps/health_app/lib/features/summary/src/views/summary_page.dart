import 'package:design_system/design_system.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../presentation/demo_catalog.dart';
import '../../../../presentation/reference_labels.dart';
import '../../../../presentation/reference_widgets.dart';
import '../../../results/results.dart';
import '../../../profile/profile.dart';
import '../view_models/summary_view_model.dart';
import '../view_models/summary_search.dart';
import '../view_models/home_dashboard_data.dart';
import 'home_previews.dart';

class SummaryPage extends StatefulWidget {
  const SummaryPage({
    required this.catalog,
    required this.onOpenHistory,
    this.onStartIntroduction,
    this.onPrintSystems,
    this.onAddEvent,
    this.initialVisibleSystems,
    this.saveVisibleSystems,
    this.onOpenSearchResult,
    this.compactHome = false,
    this.previewFormat,
    this.onPreviewFormat,
    super.key,
  });
  final DemoCatalog catalog;
  final bool compactHome;
  final HomePreview? previewFormat;
  final ValueChanged<HomePreview>? onPreviewFormat;
  final Iterable<int>? initialVisibleSystems;
  final Future<bool> Function(Set<int>)? saveVisibleSystems;
  final ValueChanged<String>? onOpenSearchResult;
  final VoidCallback onOpenHistory;
  final ValueChanged<Set<int>>? onPrintSystems;
  final VoidCallback? onStartIntroduction, onAddEvent;
  @override
  State<SummaryPage> createState() => _SummaryPageState();
}

class _SummaryPageState extends State<SummaryPage> {
  late final model = SummaryViewModel(
    systemIds: widget.catalog.systems.map((s) => s.id),
    initialVisible: widget.initialVisibleSystems,
    saveSelection: widget.saveVisibleSystems,
  );
  @override
  void dispose() {
    model.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context),
        p = OrangePalette.of(context),
        d = widget.catalog;
    return ListenableBuilder(
      listenable: model,
      builder: (context, _) => ReferencePage(
        showDemoNotice: !widget.compactHome,
        children: [
          if (!widget.compactHome)
            LayoutBuilder(
              builder: (context, c) {
                final singleColumn =
                    c.maxWidth < 300 ||
                    MediaQuery.textScalerOf(context).scale(14) > 19;
                final cards = [
                  _LatestVisit(
                    catalog: d,
                    width: singleColumn
                        ? c.maxWidth - 22
                        : (c.maxWidth - 10) / 2 - 22,
                  ),
                  _VisitEvents(catalog: d, onAddEvent: widget.onAddEvent),
                ];
                if (singleColumn) {
                  return Column(
                    children: [cards[0], const SizedBox(height: 10), cards[1]],
                  );
                }
                return IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: cards[0]),
                      const SizedBox(width: 10),
                      Expanded(child: cards[1]),
                    ],
                  ),
                );
              },
            ),
          if (!widget.compactHome) const SizedBox(height: 16),
          SpotlightAnchor(
            id: 'analysis-history',
            child: widget.compactHome
                ? _HomeHistoryCard(catalog: d, onOpen: widget.onOpenHistory)
                : Align(
                    alignment: Alignment.centerLeft,
                    child: OutlinedButton.icon(
                      key: const Key('open-analysis-history'),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: p.accentSoft,
                        foregroundColor: p.accent,
                        minimumSize: const Size(0, 44),
                      ),
                      onPressed: widget.onOpenHistory,
                      icon: const Icon(Icons.table_chart_outlined, size: 17),
                      label: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(child: Text(l.analysisHistory)),
                          const SizedBox(width: 8),
                          const Icon(Icons.chevron_right, size: 14),
                        ],
                      ),
                    ),
                  ),
          ),
          const SizedBox(height: 24),
          LayoutBuilder(
            builder: (context, constraints) {
              final heading = SectionHeading(l.systemsHeading);
              if (widget.previewFormat case final format?) {
                final inline =
                    constraints.maxWidth >= 400 &&
                    MediaQuery.textScalerOf(context).scale(17) <= 22;
                final picker = SizedBox(
                  width: inline ? 160 : null,
                  child: DropdownButton<HomePreview>(
                    key: const Key('home-system-format-picker'),
                    isExpanded: true,
                    value: format,
                    onChanged: (selected) {
                      if (selected != null) {
                        widget.onPreviewFormat?.call(selected);
                      }
                    },
                    items: [
                      for (final (value, label) in [
                        (HomePreview.chart, l.homeChart),
                        (HomePreview.comparison, l.homeTwoVisits),
                      ])
                        DropdownMenuItem(
                          value: value,
                          child: Text(label, overflow: TextOverflow.ellipsis),
                        ),
                    ],
                  ),
                );
                if (inline) {
                  return Row(
                    children: [
                      Expanded(child: heading),
                      const SizedBox(width: 10),
                      picker,
                    ],
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [heading, const SizedBox(height: 4), picker],
                );
              }
              return heading;
            },
          ),
          const SizedBox(height: 8),
          TextField(
            key: const Key('system-search'),
            onChanged: model.search,
            decoration: InputDecoration(
              hintText: l.systemSearch,
              prefixIcon: const Icon(Icons.search, size: 19),
            ),
          ),
          const SizedBox(height: 12),
          PaperCard(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            child: Column(
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 10,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      l.shownSystems(model.visible.length, d.systems.length),
                      style: TextStyle(fontSize: 12.5, color: p.secondary),
                    ),
                    FilledButton.icon(
                      key: const Key('choose-systems'),
                      onPressed: () => _choose(context),
                      icon: const Icon(Icons.filter_list, size: 15),
                      label: Text(l.chooseSystems),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (var i = 0; i < d.sections.length; i++)
                        _SectionChip(
                          label: sectionTitle(context, i),
                          count: d.sections[i]
                              .where(model.visible.contains)
                              .length,
                          total: d.sections[i].length,
                          color: OrangePalette.systemColors[i],
                          onTap: () => model.toggleSection(d.sections[i]),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (model.selectionSaveFailed) _selectionFailure(context),
          const SizedBox(height: 14),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: widget.onStartIntroduction,
              child: Text(l.showHints),
            ),
          ),
          for (var section = 0; section < d.sections.length; section++)
            if (_systems(context, section).isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.only(top: 10, bottom: 9),
                child: Wrap(
                  spacing: 7,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      width: 9,
                      height: 9,
                      decoration: BoxDecoration(
                        color: OrangePalette.systemColors[section],
                        shape: BoxShape.circle,
                      ),
                    ),
                    Text(
                      sectionTitle(context, section),
                      style: TextStyle(
                        color: p.ink,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      l.withData(
                        d.sections[section]
                            .where((id) => d.systems[id].results.isNotEmpty)
                            .length,
                        d.sections[section].length,
                      ),
                      style: TextStyle(fontSize: 11, color: p.muted),
                    ),
                  ],
                ),
              ),
              AdaptiveTiles(
                children: [
                  for (final system in _systems(context, section))
                    Stack(
                      children: [
                        _SystemTile(
                          system: system,
                          section: section,
                          catalog: d,
                          query: model.query,
                          matches: _matches(system),
                          onOpenResult: widget.onOpenSearchResult,
                          previewFormat: widget.previewFormat,
                          onTap: model.selecting
                              ? () => model.togglePrintSystem(system.id)
                              : null,
                        ),
                        if (model.selecting)
                          Positioned(
                            right: 4,
                            top: 4,
                            child: Checkbox(
                              value: model.printSystems.contains(system.id),
                              onChanged: (_) =>
                                  model.togglePrintSystem(system.id),
                            ),
                          ),
                      ],
                    ),
                ],
              ),
            ],
          if (List.generate(
            d.sections.length,
            (i) => _systems(context, i),
          ).every((a) => a.isEmpty))
            Padding(
              padding: const EdgeInsets.all(24),
              child: Text(l.noMatches),
            ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton(
                onPressed: model.togglePrinting,
                child: Text(model.selecting ? l.localCancel : l.selectPrint),
              ),
              if (model.selecting)
                FilledButton(
                  onPressed:
                      model.printSystems.isEmpty ||
                          widget.onPrintSystems == null
                      ? null
                      : () =>
                            widget.onPrintSystems!(model.printSystems.toSet()),
                  child: Text(
                    '${l.printSelected} (${model.printSystems.length})',
                  ),
                ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            l.sourceDisclaimer,
            style: TextStyle(color: p.muted, fontSize: 11.5),
          ),
        ],
      ),
    );
  }

  Widget _selectionFailure(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          l.summarySelectionSaveError,
          style: TextStyle(fontSize: 12, color: OrangePalette.of(context).red),
        ),
        TextButton(onPressed: model.retrySelectionSave, child: Text(l.retry)),
      ],
    );
  }

  void _choose(BuildContext context) {
    final l = AppLocalizations.of(context), catalog = widget.catalog;
    final withData = {
      for (final s in catalog.systems)
        if (s.results.isNotEmpty) s.id,
    };
    final outside = {
      for (final s in catalog.systems)
        if (s.results.any((r) => r.status == 'high' || r.status == 'low')) s.id,
    };
    showReferenceSheet(
      context,
      l.summaryPickerTitle,
      ListenableBuilder(
        listenable: model,
        builder: (context, _) {
          final p = OrangePalette.of(context);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final pair in [
                    (SummaryPreset.all, l.summaryPresetAll),
                    (SummaryPreset.withData, l.summaryPresetWithData),
                    (SummaryPreset.outsideRange, l.summaryPresetOutside),
                    (SummaryPreset.none, l.summaryPresetNone),
                  ])
                    OutlinedButton(
                      key: ValueKey('summary-preset-${pair.$1.name}'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: p.secondary,
                        backgroundColor: p.card,
                        side: BorderSide(color: p.line),
                        shape: const StadiumBorder(),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        minimumSize: const Size(0, 32),
                        tapTargetSize: MaterialTapTargetSize.padded,
                        textStyle: Theme.of(context).textTheme.labelLarge!
                            .copyWith(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      onPressed: () => model.selectPreset(
                        pair.$1,
                        withData: withData,
                        outsideRange: outside,
                      ),
                      child: Text(pair.$2),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              for (
                var section = 0;
                section < catalog.sections.length;
                section++
              )
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: _SystemPickerSection(
                    section: section,
                    systems: [
                      for (final id in catalog.sections[section])
                        catalog.systems[id],
                    ],
                    selected: model.visible,
                    onToggleGroup: () =>
                        model.toggleWholeSection(catalog.sections[section]),
                    onToggle: (id) {
                      final ids = model.visible.toSet();
                      if (!ids.remove(id)) ids.add(id);
                      model.selectSystems(ids);
                    },
                  ),
                ),
              if (model.selectionSaveFailed) _selectionFailure(context),
            ],
          );
        },
      ),
      maxWidth: 1040,
      titleWidget: Text(
        l.summaryPickerTitle,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w800,
          color: OrangePalette.onBrand,
        ),
      ),
      footer: ListenableBuilder(
        listenable: model,
        builder: (context, _) => LayoutBuilder(
          builder: (context, c) {
            final textScale =
                MediaQuery.textScalerOf(context).scale(12.5) / 12.5;
            final compactCount = c.maxWidth < 240 * textScale;
            final countLabel = l.summaryPickerCount(
              model.visible.length,
              catalog.systems.length,
            );
            final count = Text(
              compactCount
                  ? l.summaryPickerCountCompact(
                      model.visible.length,
                      catalog.systems.length,
                    )
                  : countLabel,
              key: const Key('summary-picker-count'),
              semanticsLabel: countLabel,
              style: TextStyle(
                fontSize: 12.5,
                color: OrangePalette.of(context).secondary,
              ),
            );
            final done = FilledButton(
              key: const Key('summary-picker-done'),
              style: FilledButton.styleFrom(
                padding: EdgeInsets.symmetric(
                  horizontal: c.maxWidth < 160 ? 8 : 18,
                  vertical: 9,
                ),
              ),
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                l.summaryPickerDone,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            );
            if (c.maxWidth < 320 ||
                MediaQuery.textScalerOf(context).scale(12.5) > 18) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  count,
                  const SizedBox(height: 8),
                  if (compactCount)
                    done
                  else
                    Align(alignment: Alignment.centerRight, child: done),
                ],
              );
            }
            return Row(
              children: [
                Expanded(child: count),
                const SizedBox(width: 10),
                done,
              ],
            );
          },
        ),
      ),
    );
  }

  List<DemoResult> _matches(DemoSystem system) => model.query.isEmpty
      ? const []
      : system.results
            .where((r) => SummarySearch.matches(r.name, model.query))
            .toList(growable: false);

  List<DemoSystem> _systems(BuildContext context, int section) => widget
      .catalog
      .sections[section]
      .where(model.visible.contains)
      .map((id) => widget.catalog.systems[id])
      .where(
        (s) =>
            model.query.isEmpty ||
            _matches(s).isNotEmpty ||
            SummarySearch.matches(
              '${systemTitle(context, s.id)} ${systemSubtitle(context, s.id)}',
              model.query,
            ),
      )
      .toList(growable: false);
}

class _SystemPickerSection extends StatelessWidget {
  const _SystemPickerSection({
    required this.section,
    required this.systems,
    required this.selected,
    required this.onToggleGroup,
    required this.onToggle,
  });
  final int section;
  final List<DemoSystem> systems;
  final Set<int> selected;
  final VoidCallback onToggleGroup;
  final ValueChanged<int> onToggle;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context),
        p = OrangePalette.of(context),
        color = OrangePalette.systemColors[section];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, c) {
            final title = Row(
              children: [
                Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    sectionTitle(context, section),
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            );
            final action = TextButton(
              key: ValueKey('summary-group-$section'),
              style: TextButton.styleFrom(
                foregroundColor: p.accent,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                minimumSize: const Size(0, 32),
                textStyle: Theme.of(context).textTheme.labelLarge!
                    .copyWith(fontSize: 12.5),
              ),
              onPressed: onToggleGroup,
              child: Text(
                systems.every((s) => selected.contains(s.id))
                    ? l.summaryClearGroup
                    : l.summarySelectGroup,
              ),
            );
            if (c.maxWidth < 280 ||
                MediaQuery.textScalerOf(context).scale(13.5) > 20) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [title, action],
              );
            }
            return Row(
              children: [
                Expanded(child: title),
                const SizedBox(width: 8),
                action,
              ],
            );
          },
        ),
        const SizedBox(height: 8),
        LayoutBuilder(
          builder: (context, c) {
            final compact = c.maxWidth <= 620;
            final largeText = MediaQuery.textScalerOf(context).scale(13) > 18.2;
            final columns = c.maxWidth < 280 || largeText
                ? 1
                : compact
                ? 2
                : ((c.maxWidth + 8) / 218).floor().clamp(1, 4);
            return Column(
              children: [
                for (var row = 0; row < systems.length; row += columns) ...[
                  if (row > 0) const SizedBox(height: 8),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var column = 0; column < columns; column++) ...[
                          if (column > 0) const SizedBox(width: 8),
                          Expanded(
                            child: row + column >= systems.length
                                ? const SizedBox.shrink()
                                : _SystemPickerCard(
                                    system: systems[row + column],
                                    selected: selected.contains(
                                      systems[row + column].id,
                                    ),
                                    color: color,
                                    compact: compact,
                                    onTap: () =>
                                        onToggle(systems[row + column].id),
                                  ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}

class _SystemPickerCard extends StatelessWidget {
  const _SystemPickerCard({
    required this.system,
    required this.selected,
    required this.color,
    required this.compact,
    required this.onTap,
  });
  final DemoSystem system;
  final bool selected, compact;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = OrangePalette.of(context),
        l = AppLocalizations.of(context),
        empty = system.results.isEmpty,
        outside = system.results.any(
          (r) => r.status == 'high' || r.status == 'low',
        );
    return Semantics(
      key: ValueKey('summary-choice-${system.id}'),
      button: true,
      selected: selected,
      child: Material(
        color: selected
            ? Color.alphaBlend(color.withValues(alpha: .07), p.card)
            : p.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            width: 1.5,
            color: selected
                ? Color.alphaBlend(color.withValues(alpha: .55), p.card)
                : p.line,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 8 : 10,
              vertical: 8,
            ),
            child: Row(
              children: [
                Container(
                  width: compact ? 28 : 34,
                  height: compact ? 28 : 34,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: selected
                        ? empty
                              ? Color.alphaBlend(
                                  color.withValues(alpha: .45),
                                  p.card,
                                )
                              : color
                        : Color.lerp(p.line, p.muted, .32),
                  ),
                  child: Center(
                    child: ExcludeSemantics(
                      child: SvgPicture.asset(
                        'assets/icons/${system.icon}.svg',
                        width: compact ? 22 : 26,
                        height: compact ? 22 : 26,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: compact ? 8 : 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        systemTitle(context, system.id),
                        style: TextStyle(
                          fontSize: compact ? 12 : 13,
                          fontWeight: FontWeight.w700,
                          height: 1.25,
                          color: selected ? p.ink : p.muted,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        empty
                            ? l.summaryPickerNoData
                            : outside
                            ? l.summaryPickerOutside
                            : l.summaryPickerIndicators(system.results.length),
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: outside ? p.red : p.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                if (!compact) ...[
                  const SizedBox(width: 10),
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(6),
                      color: selected ? color : null,
                      border: Border.all(
                        color: selected ? color : p.line,
                        width: 1.5,
                      ),
                    ),
                    child: selected
                        ? const Icon(
                            Icons.check,
                            size: 13,
                            color: OrangePalette.onBrand,
                          )
                        : null,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Map<String, Widget> demoHomeCards(
  DemoCatalog catalog,
  VoidCallback openHistory,
  VoidCallback addEvent,
) => {
  'latest': LayoutBuilder(
    builder: (context, constraints) =>
        _LatestVisit(catalog: catalog, width: constraints.maxWidth - 20),
  ),
  'events': _VisitEvents(catalog: catalog, onAddEvent: addEvent),
  'history': _HomeHistoryCard(catalog: catalog, onOpen: openHistory),
};

class _HomeHistoryCard extends StatelessWidget {
  const _HomeHistoryCard({required this.catalog, required this.onOpen});
  final DemoCatalog catalog;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = OrangePalette.of(context);
    final metrics = [
      for (final id in ['0-1', '1-0'])
        for (final result in catalog.results.where((r) => r.id == id))
          if (result.points.length > 1) demoHomeMetric(result),
    ];
    return PaperCard(
      padding: const EdgeInsets.all(11),
      child: InkWell(
        key: const Key('open-analysis-history'),
        onTap: onOpen,
        borderRadius: BorderRadius.circular(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.table_chart_outlined, color: p.accent),
              title: Text(
                l.historyDynamics,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              subtitle: catalog.dates.isEmpty
                  ? null
                  : Text(
                      '${l.homeVisitCount(catalog.dates.length)} · ${catalog.dates.first} – ${catalog.dates.last}',
                    ),
            ),
            if (metrics.isNotEmpty)
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns =
                      constraints.maxWidth >= 260 &&
                          MediaQuery.textScalerOf(context).scale(1) < 1.5
                      ? 2
                      : 1;
                  final width =
                      (constraints.maxWidth - (columns - 1) * 10) / columns;
                  return Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      for (final metric in metrics)
                        SizedBox(
                          width: width,
                          child: HomePreviewView(metric: metric),
                        ),
                    ],
                  );
                },
              ),
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      l.openTable,
                      style: TextStyle(
                        color: p.accent,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 2),
                  Icon(Icons.chevron_right, size: 14, color: p.accent),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LatestVisit extends StatelessWidget {
  const _LatestVisit({required this.catalog, required this.width});
  final double width;
  final DemoCatalog catalog;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context), p = OrangePalette.of(context);
    final labels = [l.inRange, l.outOfRange, l.notRecently, l.allResults];
    return PaperCard(
      padding: const EdgeInsets.all(10),
      translucent: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _VisitHeader(
            title: l.latestVisit,
            subtitle: '${catalog.dates.last} · ${catalog.labs.last}',
            icon: Icons.schedule,
            color: p.visitAccent,
            tint: p.visitTint,
          ),
          const SizedBox(height: 10),
          const Divider(),
          InkWell(
            onTap: () => showComparison(context, catalog),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l.visitCompare(catalog.dates[catalog.dates.length - 2]),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        height: 1.5,
                      ),
                    ),
                  ),
                  Icon(Icons.expand_more, size: 15, color: p.accent),
                ],
              ),
            ),
          ),
          Wrap(
            spacing: 5,
            runSpacing: 0,
            children: [
              for (var i = 0; i < labels.length; i++)
                SizedBox(
                  width: MediaQuery.sizeOf(context).width > 540
                      ? (width - 5) / 2
                      : width,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 5),
                    child: Material(
                      color: p.paper,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                        side: BorderSide(color: p.line),
                      ),
                      child: InkWell(
                        onTap: () => showResultFilter(context, catalog, i),
                        borderRadius: BorderRadius.circular(8),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 7,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  labels[i],
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    height: 1.3,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${catalog.counts[i]}',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12,
                                  color: i == 0
                                      ? p.green
                                      : i == 1
                                      ? p.red
                                      : p.ink,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _VisitHeader extends StatelessWidget {
  const _VisitHeader({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.tint,
  });
  final String title, subtitle;
  final IconData icon;
  final Color color, tint;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: MediaQuery.sizeOf(context).width <= 480 ? 25 : 38,
        height: MediaQuery.sizeOf(context).width <= 480 ? 25 : 38,
        decoration: BoxDecoration(
          color: tint,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: color, size: 15),
      ),
      const SizedBox(width: 5),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: (MediaQuery.sizeOf(context).width * .026).clamp(
                  13,
                  19,
                ),
                fontWeight: FontWeight.w800,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: OrangePalette.of(context).secondary,
                height: 1.25,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

class _VisitEvents extends StatelessWidget {
  const _VisitEvents({required this.catalog, this.onAddEvent});
  final DemoCatalog catalog;
  final VoidCallback? onAddEvent;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context), p = OrangePalette.of(context);
    return PaperCard(
      padding: const EdgeInsets.all(10),
      translucent: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _VisitHeader(
            title: l.visitEvents,
            subtitle: l.eventCount(catalog.eventLabels.length),
            icon: Icons.calendar_month_outlined,
            color: p.visitEventAccent,
            tint: p.visitEventTint,
          ),
          const SizedBox(height: 10),
          for (
            var i = 0;
            i <
                (MediaQuery.sizeOf(context).width <= 540 ? 5 : 3).clamp(
                  0,
                  catalog.eventLabels.length,
                );
            i++
          )
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Tooltip(
                message: catalog.eventLabels[i],
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: i == 0 ? p.visitCompareTint : p.paper,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        i == 0
                            ? Icons.warning_amber_rounded
                            : i == 1
                            ? Icons.device_thermostat_outlined
                            : i < 4
                            ? Icons.chat_bubble_outline
                            : Icons.medication_outlined,
                        size: 12,
                        color: i == 0 ? p.accent : p.medication,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          catalog.eventLabels[i],
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 11.5,
                            height: 1.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: 10),
          const Divider(),
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 8,
              runSpacing: 4,
              children: [
                TextButton(
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 36),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: () => showDemoActivity(context, catalog),
                  child: Text(
                    '${l.moreEvents} ${catalog.eventLabels.length - (MediaQuery.sizeOf(context).width <= 540 ? 5 : 3)}',
                    style: const TextStyle(
                      fontSize: 11,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
                TextButton(
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    foregroundColor: p.visitEventAction,
                    minimumSize: const Size(0, 36),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed:
                      onAddEvent ??
                      () => showDemoEventCapture(context, catalog),
                  child: Text(l.addShort, style: const TextStyle(fontSize: 11)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SystemTile extends StatelessWidget {
  const _SystemTile({
    required this.system,
    required this.section,
    required this.catalog,
    this.onTap,
    this.query = '',
    this.matches = const [],
    this.onOpenResult,
    this.previewFormat,
  });
  final VoidCallback? onTap;
  final String query;
  final List<DemoResult> matches;
  final ValueChanged<String>? onOpenResult;
  final HomePreview? previewFormat;
  final DemoSystem system;
  final int section;
  final DemoCatalog catalog;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context), p = OrangePalette.of(context);
    final abnormal = system.results
        .where((r) => r.status == 'high' || r.status == 'low')
        .length;
    final empty = system.results.isEmpty;
    final withReadings = system.results.where(
      (result) => result.current != null,
    );
    final highlight =
        withReadings.where((result) => result.points.length > 1).firstOrNull ??
        withReadings.firstOrNull;
    return ColorTile(
      title: systemTitle(context, system.id),
      subtitle: systemSubtitle(context, system.id),
      icon: SvgPicture.asset('assets/icons/${system.icon}.svg'),
      color: OrangePalette.systemColors[section],
      empty: empty,
      badge: [1, 8, 9, 12, 14, 15].contains(system.id)
          ? StatusPill(
              label: empty
                  ? (system.id == 14 ? l.validityMonth : l.validityFortnight)
                  : l.verifyHospitalValidity,
              color: empty ? p.secondary : p.warningInk,
              background: empty ? p.paper : p.orangeSoft,
            )
          : null,
      onTap:
          onTap ??
          () {
            if (matches.isEmpty) {
              showSystemResults(context, catalog, system);
            } else if (onOpenResult != null) {
              onOpenResult!(matches.first.id);
            } else {
              showResultDetails(context, catalog, matches.first);
            }
          },
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            empty
                ? l.notUploaded
                : '${l.resultCount(system.results.length)} · ${system.results.first.current?.date ?? '—'}',
            style: TextStyle(fontSize: 10.5, color: p.muted),
          ),
          const SizedBox(height: 6),
          StatusPill(
            label: empty
                ? l.noData
                : abnormal > 0
                ? l.homeOutsideReference(abnormal)
                : system.results.any(
                    (r) => r.current != null && r.low == null && r.high == null,
                  )
                ? l.homeHasResults
                : l.homeAllWithinReference,
            color: empty
                ? p.muted
                : abnormal > 0
                ? p.red
                : p.green,
            background: empty
                ? p.paper
                : abnormal > 0
                ? p.redSoft
                : p.greenSoft,
          ),
          if (previewFormat case final format?)
            if (highlight != null && matches.isEmpty) ...[
              const SizedBox(height: 4),
              HomePreviewView(
                metric: demoHomeMetric(highlight),
                format: format,
                comparisonAt: 3,
              ),
            ],
          if (matches.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              l.summarySearchFound,
              style: TextStyle(fontSize: 11, color: p.muted),
            ),
            for (final match in matches.take(3))
              _MatchedResultName(text: match.name, query: query),
            if (matches.length > 3)
              Text(
                l.summarySearchMore(matches.length - 3),
                style: TextStyle(fontSize: 11, color: p.muted),
              ),
          ],
        ],
      ),
    );
  }
}

class _MatchedResultName extends StatelessWidget {
  const _MatchedResultName({required this.text, required this.query});
  final String text, query;
  @override
  Widget build(BuildContext context) {
    final p = OrangePalette.of(context),
        hits = SummarySearch.highlights(text, query),
        spans = <TextSpan>[];
    var cursor = 0;
    for (final hit in hits) {
      if (hit.$1 > cursor) {
        spans.add(TextSpan(text: text.substring(cursor, hit.$1)));
      }
      spans.add(
        TextSpan(
          text: text.substring(hit.$1, hit.$2),
          style: TextStyle(
            backgroundColor: p.accentSoft,
            color: p.accent,
            fontWeight: FontWeight.w800,
          ),
        ),
      );
      cursor = hit.$2;
    }
    if (cursor < text.length) spans.add(TextSpan(text: text.substring(cursor)));
    return Text.rich(
      TextSpan(children: spans),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(fontSize: 11.5, color: p.secondary),
    );
  }
}

class _SectionChip extends StatelessWidget {
  const _SectionChip({
    required this.label,
    required this.count,
    required this.total,
    required this.color,
    required this.onTap,
  });
  final String label;
  final int count, total;
  final Color color;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final p = OrangePalette.of(context);
    return Semantics(
      checked: count > 0,
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          decoration: BoxDecoration(
            color: count > 0 ? Color.lerp(p.card, color, .1) : p.card,
            border: Border.all(
              color: count > 0 ? Color.lerp(p.card, color, .45)! : p.line,
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  color: count > 0 ? color : p.muted,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 5),
              Text(
                '$count/$total',
                style: TextStyle(fontSize: 10, color: p.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
