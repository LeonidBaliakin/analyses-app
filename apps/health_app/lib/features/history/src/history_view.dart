import 'dart:math' as math;

import 'package:design_system/design_system.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medical_domain/medical_domain.dart';

import '../../../l10n/generated/app_localizations.dart';
import 'history_models.dart';
import 'history_view_model.dart';

class AnalysisHistoryView extends StatefulWidget {
  const AnalysisHistoryView({
    required this.model,
    this.onClose,
    this.onOpenRow,
    this.onExport,
    this.onCopy,
    this.onShare,
    this.onShareReport,
    this.onAddAnalysis,
    this.exporting = false,
    this.received = false,
    super.key,
  });
  final HistoryViewModel model;
  final VoidCallback? onClose, onExport, onCopy, onShare;
  final ValueChanged<HistoryRow>? onOpenRow;
  final VoidCallback? onAddAnalysis;
  final ValueChanged<HistoryPrintSnapshot>? onShareReport;
  final bool exporting, received;
  @override
  State<AnalysisHistoryView> createState() => _AnalysisHistoryViewState();
}

class _AnalysisHistoryViewState extends State<AnalysisHistoryView> {
  final _horizontal = ScrollController(),
      _values = ScrollController(),
      _names = ScrollController();
  final _query = TextEditingController(),
      _start = TextEditingController(),
      _end = TextEditingController();
  bool _positioned = false;
  Orientation? _physicalOrientation;
  bool _searchOpen = false,
      _filtersOpen = false,
      _legendOpen = false,
      _rotated = false,
      _syncing = false,
      _datesOpen = false;
  final _filterRegion = Object();
  @override
  void initState() {
    super.initState();
    _query.text = widget.model.query;
    _syncDates();
    _values.addListener(() => _syncScroll(_values, _names));
    _names.addListener(() => _syncScroll(_names, _values));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final orientation = MediaQuery.orientationOf(context);
    if (_physicalOrientation == null) {
      _rotated = widget.model.manualRotation == orientation.name;
    } else if (_physicalOrientation != orientation) {
      _rotated = false;
      widget.model.setManualRotation('auto');
    }
    _physicalOrientation = orientation;
  }

  void _positionWhenReady(_HistoryColumnsClipper columns) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_horizontal.hasClients) return;
      if (_positioned) {
        columns.keepColumnVisible();
      } else {
        _horizontal.jumpTo(_horizontal.position.maxScrollExtent);
        _positioned = true;
      }
    });
  }

  Widget _scrollableVisitColumns(
    _HistoryColumnsClipper columns,
    Widget child,
  ) => NotificationListener<ScrollEndNotification>(
    onNotification: (notification) {
      if (notification.depth == 0 &&
          notification.metrics.axis == Axis.horizontal) {
        _positionWhenReady(columns);
      }
      return false;
    },
    child: SingleChildScrollView(
      key: const Key('history-horizontal'),
      controller: _horizontal,
      scrollDirection: Axis.horizontal,
      child: ClipRect(
        key: const Key('history-visit-columns'),
        clipper: columns,
        child: child,
      ),
    ),
  );

  void _syncDates() {
    _start.text = widget.model.period.start.toString();
    _end.text = widget.model.period.end.toString();
  }

  void _syncScroll(ScrollController source, ScrollController target) {
    if (_syncing || !target.hasClients) return;
    _syncing = true;
    target.jumpTo(source.offset.clamp(0, target.position.maxScrollExtent));
    _syncing = false;
  }

  @override
  void dispose() {
    for (final controller in [_horizontal, _values, _names]) {
      controller.dispose();
    }
    for (final controller in [_query, _start, _end]) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.model,
    builder: (context, _) => UnobstructedPane(
      child: LayoutBuilder(
        builder: (context, constraints) => RotatedBox(
          quarterTurns: _rotated
              ? (_physicalOrientation == Orientation.landscape ? -1 : 1)
              : 0,
          child: _content(context),
        ),
      ),
    ),
  );

  void _closeFilters() {
    if (!_filtersOpen) return;
    setState(() {
      _filtersOpen = false;
      _datesOpen = false;
    });
    final model = widget.model;
    if (model.invalidPeriod) model.dismissPeriodError();
  }

  void _revealLatestVisits() {
    _positioned = false;
    if (_names.hasClients) _names.jumpTo(0);
  }

  List<String> _periodLabels(AppLocalizations l) => [
    l.latestVisit,
    l.historyRecent,
    l.historyAll,
    l.historyCustom,
  ];

  String _activePeriodLabel(AppLocalizations l, List<String> labels) {
    final m = widget.model;
    if (m.periodKind != HistoryPeriod.custom) return labels[m.periodKind.index];
    final format = DateFormat.yMd(l.localeName);
    return '${format.format(historyDate(m.period.start))} – '
        '${format.format(historyDate(m.period.end))}';
  }

  Widget _filterPanel(BuildContext context) {
    final m = widget.model,
        l = AppLocalizations.of(context),
        p = OrangePalette.of(context);
    final labels = _periodLabels(l);
    final label = _activePeriodLabel(l, labels);
    Widget option(HistoryPeriod period) {
      final selected = m.periodKind == period;
      return Semantics(
        selected: selected,
        child: TextButton(
          style: TextButton.styleFrom(
            minimumSize: const Size(0, 38),
            alignment: AlignmentDirectional.centerStart,
            backgroundColor: selected ? p.accentSoft : null,
            foregroundColor: p.accentInk,
          ),
          onPressed: () {
            if (period == HistoryPeriod.custom) {
              if (!_datesOpen) _syncDates();
              if (m.invalidPeriod) m.dismissPeriodError();
              setState(() => _datesOpen = !_datesOpen);
            } else {
              _revealLatestVisits();
              m.selectPeriod(period);
              _closeFilters();
            }
          },
          child: Text(labels[period.index]),
        ),
      );
    }

    return TapRegion(
      groupId: _filterRegion,
      onTapOutside: (_) => _closeFilters(),
      child: Material(
        key: const Key('history-filter-panel'),
        color: p.card,
        elevation: 5,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: p.line),
          borderRadius: BorderRadius.circular(12),
        ),
        clipBehavior: Clip.antiAlias,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l.historyFilterTitle,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                  IconButton(
                    tooltip: l.historyFilterClose,
                    onPressed: _closeFilters,
                    icon: const Icon(Icons.close, size: 18),
                  ),
                ],
              ),
              Text('${l.historyPeriod}: $label'),
              const SizedBox(height: 6),
              for (final period in HistoryPeriod.values) option(period),
              if (_datesOpen) ...[
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: _filterDate(_start, l.reportFrom, 'report-from'),
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: _filterDate(_end, l.reportTo, 'report-to')),
                  ],
                ),
                if (m.invalidPeriod)
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      l.reportInvalid,
                      style: TextStyle(color: p.red),
                    ),
                  ),
                const SizedBox(height: 8),
                FilledButton(
                  key: const Key('history-apply-period'),
                  onPressed: () {
                    m.setPeriod(_start.text, _end.text);
                    if (m.invalidPeriod) return;
                    _revealLatestVisits();
                    _closeFilters();
                  },
                  child: Text(l.historyFilterApply),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _filterDate(
    TextEditingController controller,
    String label,
    String key,
  ) => TextField(
    key: Key(key),
    controller: controller,
    onChanged: (_) {
      if (widget.model.invalidPeriod) widget.model.dismissPeriodError();
    },
    decoration: InputDecoration(
      labelText: label,
      hintText: 'YYYY-MM-DD',
      isDense: true,
    ),
  );

  Widget _content(BuildContext context) {
    final m = widget.model,
        l = AppLocalizations.of(context),
        p = OrangePalette.of(context);
    return Material(
      color: p.card,
      child: LayoutBuilder(
        builder: (context, c) {
          final tight =
              c.maxWidth < 390 ||
              MediaQuery.textScalerOf(context).scale(12) > 16;
          final controlSize = tight ? 36.0 : 40.0;
          final periodLabel = _activePeriodLabel(l, _periodLabels(l));
          final filterHint =
              '${l.historyFilters}. ${l.historyPeriod}: $periodLabel';
          void toggleFilters() {
            if (_filtersOpen) {
              _closeFilters();
            } else {
              setState(() {
                _searchOpen = false;
                _filtersOpen = true;
              });
            }
          }

          Widget action(
            IconData icon,
            String tooltip,
            VoidCallback? onTap, {
            Key? key,
            bool active = false,
            bool outlined = true,
          }) => IconButton(
            key: key,
            tooltip: tooltip,
            onPressed: onTap,
            style: IconButton.styleFrom(
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              fixedSize: Size.square(controlSize),
              padding: const EdgeInsets.all(7),
              foregroundColor: active ? p.onAccent : p.accentInk,
              backgroundColor: active ? p.accent : (outlined ? p.card : null),
              side: outlined && !active ? BorderSide(color: p.line) : null,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(9),
              ),
            ),
            icon: Icon(icon, size: 18),
          );

          Widget control(Widget child, {bool outlined = true}) => Container(
            width: controlSize,
            height: controlSize,
            alignment: Alignment.center,
            decoration: outlined
                ? BoxDecoration(
                    border: Border.all(color: p.line),
                    borderRadius: BorderRadius.circular(9),
                  )
                : null,
            child: child,
          );

          final content = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: p.accentSoft,
                  border: Border(bottom: BorderSide(color: p.line)),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
                child: Row(
                  children: [
                    const OrangeLogo(size: 26),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l.historyDynamics,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    action(
                      Icons.close,
                      l.close,
                      widget.onClose,
                      outlined: false,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: LayoutBuilder(
                        builder: (context, body) => Column(
                          children: [
                            Offstage(
                              offstage:
                                  !m.showEvents ||
                                  m.dates.isEmpty ||
                                  body.maxHeight < 180,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 8,
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Text(
                                      m.periodKind == HistoryPeriod.recent &&
                                              m.visits.length > 1
                                          ? l.historyBetweenVisits
                                          : l.historyPeriodEvents,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    SizedBox(
                                      height: math.min(
                                        220,
                                        body.maxHeight * .30,
                                      ),
                                      child: _EventTimeline(model: m),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Expanded(
                              child: m.rows.isEmpty
                                  ? Center(
                                      child: Padding(
                                        padding: const EdgeInsets.all(12),
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              m.allDates.isEmpty
                                                  ? l.historyNoVisits
                                                  : m.dates.isEmpty
                                                  ? l.historyNoVisitsInPeriod
                                                  : l.historyEmpty,
                                              textAlign: TextAlign.center,
                                            ),
                                            if (m.allDates.isEmpty &&
                                                widget.onAddAnalysis != null)
                                              TextButton(
                                                onPressed: widget.onAddAnalysis,
                                                child: Text(l.addAnalysis),
                                              ),
                                          ],
                                        ),
                                      ),
                                    )
                                  : _table(
                                      context,
                                      Size(c.maxWidth, c.maxHeight),
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (!_filtersOpen && !_searchOpen && !_legendOpen)
                      PositionedDirectional(
                        end: 8,
                        bottom: 10,
                        child: action(
                          Icons.screen_rotation_outlined,
                          l.historyRotate,
                          () {
                            setState(() => _rotated = !_rotated);
                            m.setManualRotation(
                              _rotated ? _physicalOrientation!.name : 'auto',
                            );
                          },
                          key: const Key('history-rotate'),
                        ),
                      ),
                    if (_filtersOpen)
                      Positioned.fill(
                        child: Align(
                          alignment: AlignmentDirectional.bottomEnd,
                          child: Padding(
                            padding: const EdgeInsets.all(8),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(
                                maxWidth: 420,
                                maxHeight: 345,
                              ),
                              child: SizedBox(
                                width: double.infinity,
                                child: _filterPanel(context),
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (_searchOpen)
                      Positioned(
                        right: 8,
                        bottom: 4,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: math.min(360, c.maxWidth - 16),
                            maxHeight: math.max(90, c.maxHeight * .55),
                          ),
                          child: _search(context),
                        ),
                      ),
                  ],
                ),
              ),
              Container(
                key: const Key('history-action-bar'),
                decoration: BoxDecoration(
                  color: p.card,
                  border: Border(top: BorderSide(color: p.line)),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                child: Row(
                  spacing: 4,
                  children: [
                    action(
                      Icons.show_chart,
                      l.historyEvents,
                      m.dates.isEmpty
                          ? null
                          : () {
                              setState(() => _searchOpen = false);
                              m.toggleEvents();
                            },
                      key: const Key('history-events-toggle'),
                      active: m.showEvents,
                    ),
                    PopupMenuButton<int>(
                      tooltip: l.historyLegend,
                      position: PopupMenuPosition.over,
                      onOpened: () => setState(() => _legendOpen = true),
                      onCanceled: () => setState(() => _legendOpen = false),
                      itemBuilder: (_) => [
                        PopupMenuItem(
                          enabled: false,
                          child: Text(
                            '↑ ${l.aboveRange}',
                            style: TextStyle(color: p.red),
                          ),
                        ),
                        PopupMenuItem(
                          enabled: false,
                          child: Text(
                            '↓ ${l.belowRange}',
                            style: TextStyle(color: p.blue),
                          ),
                        ),
                        PopupMenuItem(
                          enabled: false,
                          child: Text('— ${l.noData}'),
                        ),
                      ],
                      child: control(
                        Icon(Icons.info_outline, size: 17, color: p.accent),
                      ),
                    ),
                    TapRegion(
                      groupId: _filterRegion,
                      child: tight
                          ? action(
                              Icons.filter_list,
                              filterHint,
                              toggleFilters,
                              key: const Key('history-period'),
                              active: _filtersOpen,
                            )
                          : Tooltip(
                              message: filterHint,
                              child: OutlinedButton.icon(
                                key: const Key('history-period'),
                                onPressed: toggleFilters,
                                style: OutlinedButton.styleFrom(
                                  minimumSize: Size(0, controlSize),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                  ),
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  side: BorderSide(color: p.line),
                                  foregroundColor: p.accent,
                                ),
                                icon: const Icon(Icons.filter_list, size: 17),
                                label: Text(
                                  l.historyFilters,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                    ),
                    if (widget.onShareReport != null)
                      action(
                        Icons.qr_code_2,
                        l.historyShareReport,
                        () =>
                            widget.onShareReport!(widget.model.printSnapshot()),
                      ),
                    const Spacer(),
                    if (widget.onExport != null || widget.onShare != null)
                      PopupMenuButton<int>(
                        key: const Key('history-export'),
                        tooltip: l.historyPdfActions,
                        position: PopupMenuPosition.over,
                        enabled: !m.invalidPeriod && !widget.exporting,
                        onSelected: (value) {
                          if (value == 0) {
                            (widget.onExport ?? widget.onCopy)?.call();
                          } else {
                            (widget.onShare ?? widget.onExport)?.call();
                          }
                        },
                        itemBuilder: (_) => [
                          PopupMenuItem(
                            value: 0,
                            child: Text(l.historySavePdf),
                          ),
                          if (widget.onShare != null)
                            PopupMenuItem(
                              value: 1,
                              child: Text(l.historySharePdf),
                            ),
                        ],
                        child: tight
                            ? control(
                                Icon(
                                  Icons.picture_as_pdf_outlined,
                                  size: 18,
                                  color: p.accent,
                                ),
                                outlined: false,
                              )
                            : Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 10,
                                ),
                                child: Row(
                                  children: [
                                    Text(
                                      'PDF',
                                      style: TextStyle(
                                        fontSize: 12,
                                        height: 1.25,
                                        color: p.accent,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const Icon(Icons.expand_more, size: 12),
                                  ],
                                ),
                              ),
                      ),
                    if (widget.onExport == null &&
                        widget.onShare == null &&
                        widget.onCopy != null)
                      action(
                        Icons.copy,
                        l.reportCopy,
                        widget.onCopy,
                        key: const Key('copy-local-report'),
                      ),
                    if (m.selected.isNotEmpty)
                      action(Icons.restart_alt, l.historyReset, () {
                        m.reset();
                        _query.clear();
                        _syncDates();
                      }),
                    action(
                      Icons.search,
                      _searchOpen ? l.close : l.historySearch,
                      () => setState(() => _searchOpen = !_searchOpen),
                      key: const Key('history-search-toggle'),
                      active: true,
                    ),
                  ],
                ),
              ),
            ],
          );
          return c.maxHeight < 260
              ? SingleChildScrollView(
                  child: SizedBox(height: 460, child: content),
                )
              : content;
        },
      ),
    );
  }

  void _select(String id) {
    widget.model.select(id);
    _query.clear();
    widget.model.setQuery('');
  }

  Widget _search(BuildContext context) {
    final m = widget.model,
        l = AppLocalizations.of(context),
        p = OrangePalette.of(context);
    return Material(
      color: p.card,
      elevation: 5,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('history-search'),
                    controller: _query,
                    autofocus: true,
                    onChanged: m.setQuery,
                    onSubmitted: (_) {
                      if (m.suggestions.isNotEmpty) {
                        _select(m.suggestions.first.id);
                      }
                    },
                    decoration: InputDecoration(
                      hintText: l.historySearch,
                      prefixIcon: const Icon(Icons.search, size: 18),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: l.close,
                  onPressed: () => setState(() => _searchOpen = false),
                  icon: const Icon(Icons.close, size: 18),
                ),
              ],
            ),
          ),
          if (m.query.trim().isNotEmpty)
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final row in m.suggestions.take(50))
                    ListTile(
                      key: ValueKey('history-select-${row.id}'),
                      dense: true,
                      title: Text(
                        row.name,
                        style: const TextStyle(fontSize: 13),
                      ),
                      subtitle: Text(
                        row.group,
                        style: TextStyle(fontSize: 11, color: p.muted),
                      ),
                      trailing: m.selected.contains(row.id)
                          ? const Icon(Icons.check, size: 17)
                          : null,
                      onTap: () => _select(row.id),
                    ),
                  if (m.suggestions.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(l.noMatches),
                    ),
                ],
              ),
            ),
          if (m.selected.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
              child: Wrap(
                spacing: 5,
                runSpacing: 4,
                children: [
                  for (final row in m.data.rows.where(
                    (r) => m.selected.contains(r.id),
                  ))
                    InputChip(
                      label: Text(
                        row.name,
                        style: const TextStyle(fontSize: 12),
                      ),
                      onDeleted: () => m.select(row.id),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _table(BuildContext context, Size viewport) {
    final m = widget.model,
        l = AppLocalizations.of(context),
        p = OrangePalette.of(context);
    final scale = MediaQuery.textScalerOf(context);
    final preferredNameWidth = viewport.width <= 760
        ? (viewport.width < 360 ? 150.0 : 166.0)
        : 230.0;
    final nameWidth = math.min(preferredNameWidth, viewport.width * .5);
    final visits = m.visits, rows = m.rows;
    final lines = <(String, HistoryRow?)>[
      for (final group in m.groups)
        if (rows.any((r) => r.group == group)) ...[
          (group, null),
          for (final row in rows.where((r) => r.group == group)) ('', row),
        ],
    ];
    String sharedUnit(HistoryRow row) {
      final units = row.points.map((p) => p.unit).toSet();
      return units.length == 1 && units.single != '—' ? units.single : '';
    }

    final units = {for (final row in rows) row: sharedUnit(row)};
    TextSpan name(HistoryRow row) {
      final unit = units[row]!;
      final suffix = unit.trim() == '%'
          ? RegExp(r'%\s*\)?\s*$')
          : RegExp(
              '(?:^|[\\s,;:(])${RegExp.escape(unit.trim())}\\s*\\)?\\s*\$',
            );
      return TextSpan(
        children: [
          TextSpan(
            text: row.name,
            style: const TextStyle(
              fontSize: 12.5,
              height: 1.35,
              letterSpacing: -.25,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (unit.trim().isNotEmpty && !suffix.hasMatch(row.name))
            TextSpan(
              text: ', $unit',
              style: TextStyle(fontSize: 11, height: 1.35, color: p.secondary),
            ),
        ],
      );
    }

    final labels = {for (final row in rows) row: name(row)};
    final heights = [
      for (final line in lines)
        line.$2 == null
            ? math.max(25.0, scale.scale(11) * 1.5 + 8)
            : math.max(
                math.max(
                  27.0,
                  scale.scale(12.5) *
                          1.5 *
                          line.$2!.points.fold<int>(
                            1,
                            (count, point) => math.max(
                              count,
                              m.visitPoints(line.$2!, point.visit).length,
                            ),
                          ) +
                      8,
                ),
                (() {
                  final painter = TextPainter(
                    text: TextSpan(
                      style: DefaultTextStyle.of(context).style,
                      children: [labels[line.$2]!],
                    ),
                    textDirection: Directionality.of(context),
                    textScaler: scale,
                  )..layout(maxWidth: nameWidth - 8);
                  final height = painter.height;
                  painter.dispose();
                  return height + 8;
                })(),
              ),
    ];
    final widths = [
      for (final visit in visits)
        math.min(
          viewport.width - nameWidth,
          (rows
                      .expand((r) => m.visitPoints(r, visit))
                      .any((v) => v.source.toLowerCase().contains('см-клиника'))
                  ? 85.0
                  : (viewport.width < 410 ? 66.0 : 68.0)) *
              (scale.scale(12) / 12),
        ),
    ];
    final columns = _HistoryColumnsClipper(_horizontal, widths);
    _positionWhenReady(columns);
    final headerHeight =
        (scale.scale(12) * 1.25).ceilToDouble() +
        (scale.scale(10.5) * 1.25).ceilToDouble() +
        9;
    Widget cell(
      Widget child, {
      required double height,
      double? width,
      Color? color,
      Alignment alignment = Alignment.centerLeft,
      EdgeInsets padding = const EdgeInsets.all(4),
    }) => Container(
      width: width,
      height: height,
      alignment: alignment,
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        border: Border(
          bottom: BorderSide(color: p.line),
          right: BorderSide(color: p.line),
        ),
      ),
      child: child,
    );
    Widget title(int i) {
      final line = lines[i], row = line.$2;
      if (row == null) {
        return cell(
          Text(
            line.$1.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.visible,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: p.accentInk,
            ),
          ),
          height: heights[i],
          color: p.accentSoft,
        );
      }
      return Tooltip(
        message: '${row.name}\n${row.context}',
        child: InkWell(
          key: ValueKey('history-row-${row.id}'),
          onTap: () => widget.onOpenRow?.call(row),
          child: cell(
            Text.rich(labels[row]!),
            height: heights[i],
            color: p.card,
          ),
        ),
      );
    }

    Widget value(int i, int j) {
      final row = lines[i].$2, visit = visits[j];
      if (row == null) {
        return cell(
          const SizedBox.shrink(),
          height: heights[i],
          width: widths[j],
          color: p.accentSoft,
        );
      }
      final points = m.visitPoints(row, visit),
          high = points.any((p) => p.status == 'high'),
          low = points.any((p) => p.status == 'low');
      final content = points
          .map(
            (v) =>
                '${v.value}${v.status == 'high'
                    ? ' ↑'
                    : v.status == 'low'
                    ? ' ↓'
                    : ''}${units[row]!.isEmpty && v.unit.isNotEmpty ? ' ${v.unit}' : ''}',
          )
          .join('\n');
      return cell(
        Semantics(
          label: '${row.name} · ${visit.date}',
          child: Tooltip(
            message: points
                .map((v) => '${v.value} ${v.unit}\n${v.reference}\n${v.source}')
                .join('\n'),
            child: Text(
              content.isEmpty ? '—' : content,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 12.5,
                height: 1.5,
                fontFeatures: const [FontFeature.tabularFigures()],
                color: high
                    ? p.historyHigh
                    : low
                    ? p.historyLow
                    : content.isEmpty
                    ? p.muted
                    : p.ink,
                fontWeight: high || low || j == visits.length - 1
                    ? FontWeight.w700
                    : FontWeight.w500,
              ),
            ),
          ),
        ),
        height: heights[i],
        width: widths[j],
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.fromLTRB(4, 4, 8, 4),
        color: high
            ? p.historyHighSurface
            : low
            ? p.historyLowSurface
            : widget.received && j == visits.length - 1
            ? p.historyLatestSurface
            : p.card,
      );
    }

    final table = Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: nameWidth,
          child: Column(
            children: [
              cell(
                Text(
                  l.indicator,
                  style: TextStyle(
                    color: p.secondary,
                    fontSize: 12,
                    height: 1.25,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                height: headerHeight,
                color: p.historyHeader,
                alignment: Alignment.bottomLeft,
              ),
              Expanded(
                child: ListView.builder(
                  key: const Key('history-names'),
                  controller: _names,
                  padding: EdgeInsets.zero,
                  itemCount: lines.length,
                  itemBuilder: (_, i) => title(i),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: _scrollableVisitColumns(
            columns,
            SizedBox(
              width: columns.width,
              child: Column(
                children: [
                  Row(
                    children: [
                      for (var j = 0; j < visits.length; j++)
                        cell(
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                DateFormat('dd.MM.yy')
                                    .format(historyDate(visits[j].date)),
                                maxLines: 1,
                                softWrap: false,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color:
                                      widget.received && j == visits.length - 1
                                      ? p.receivedHistoryHeaderInk
                                      : p.secondary,
                                  fontSize: 12,
                                  height: 1.25,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                rows
                                    .expand((r) => m.visitPoints(r, visits[j]))
                                    .map((p) => p.source)
                                    .toSet()
                                    .followedBy([historyVisitTime(visits[j])])
                                    .where((v) => v.isNotEmpty)
                                    .join(' · ')
                                    .toUpperCase(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  height: 1.25,
                                  color: p.secondary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          height: headerHeight,
                          width: widths[j],
                          alignment: Alignment.centerRight,
                          color: widget.received && j == visits.length - 1
                              ? p.receivedHistoryHeader
                              : p.historyHeader,
                        ),
                    ],
                  ),
                  Expanded(
                    child: ListView.builder(
                      key: const Key('history-values'),
                      controller: _values,
                      padding: EdgeInsets.zero,
                      itemCount: lines.length,
                      itemBuilder: (_, i) => Row(
                        children: [
                          for (var j = 0; j < visits.length; j++) value(i, j),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
    return Stack(
      children: [
        Positioned.fill(child: table),
        Positioned.fill(
          top: headerHeight,
          child: IgnorePointer(
            child: ClipRect(
              child: AnimatedBuilder(
                animation: _names,
                builder: (context, _) {
                  var position = -(_names.positions.lastOrNull?.pixels ?? 0.0);
                  final headers = <Widget>[];
                  for (var i = 0; i < lines.length; i++) {
                    if (lines[i].$2 == null) {
                      headers.add(
                        Positioned(
                          top: position,
                          left: 0,
                          right: 0,
                          height: heights[i],
                          child: ExcludeSemantics(
                            child: Container(
                              alignment: Alignment.centerLeft,
                              padding: const EdgeInsets.all(4),
                              color: p.accentSoft,
                              child: Text(
                                lines[i].$1.toUpperCase(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: p.accent,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }
                    position += heights[i];
                  }
                  return Stack(children: headers);
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A fragment of a value can read as a different number. Clip between visits
/// so headers and values always enter and leave the viewport together.
class _HistoryColumnsClipper extends CustomClipper<Rect> {
  _HistoryColumnsClipper(this.controller, List<double> widths)
    : super(reclip: controller) {
    for (final width in widths) {
      _edges.add(_edges.last + width);
    }
  }

  final ScrollController controller;
  final _edges = [0.0];
  double get width => _edges.last;

  (double, double) _visible() {
    final position = controller.position;
    final left = position.pixels.clamp(0.0, position.maxScrollExtent);
    final right = left + position.viewportDimension;
    final first = _edges.firstWhere((edge) => edge >= left - 1e-6);
    final last = _edges.lastWhere((edge) => edge <= right + 1e-6);
    return (first, math.max(first, last));
  }

  @override
  Rect getClip(Size size) {
    if (!controller.hasClients) return Offset.zero & size;
    final (left, right) = _visible();
    return Rect.fromLTRB(left, 0, right, size.height);
  }

  void keepColumnVisible() {
    final (left, right) = _visible();
    if (left < right) return;
    final position = controller.position;
    final previous = _edges.lastWhere(
      (edge) => edge <= position.pixels,
      orElse: () => 0,
    );
    final next = math.min(left, position.maxScrollExtent);
    final target = position.pixels - previous <= next - position.pixels
        ? previous
        : next;
    if (target != position.pixels) controller.jumpTo(target);
  }

  @override
  bool shouldReclip(_HistoryColumnsClipper oldClipper) => true;
}

class _EventTimeline extends StatefulWidget {
  const _EventTimeline({required this.model});
  final HistoryViewModel model;
  @override
  State<_EventTimeline> createState() => _EventTimelineState();
}

class _EventTimelineState extends State<_EventTimeline> {
  final _scroll = ScrollController();
  bool _positioned = false;
  @override
  void initState() {
    super.initState();
    _scroll.addListener(_moved);
  }

  void _moved() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final model = widget.model,
        l = AppLocalizations.of(context),
        p = OrangePalette.of(context);
    final start = model.period.start, end = model.period.end;
    final firstMonth = start.year * 12 + start.month - 1;
    final months = math.max(1, end.year * 12 + end.month - firstMonth);
    final width = math.max(280.0, months * 104.0);
    double offset(CalendarDate date) =>
        ((date.year * 12 + date.month - 1 - firstMonth) +
            (date.day - 1) / DateTime.utc(date.year, date.month + 1, 0).day) *
        104;
    final labels = [
      l.localMedications,
      l.historyIllnesses,
      l.historyComplaints,
      l.localMeasurements,
    ];
    final tracks =
        <
          ({
            HistoryEventKind kind,
            List<({HistoryEvent event, double left, double width, int lane})>
            marks,
            double height,
          })
        >[];
    for (final kind in HistoryEventKind.values) {
      final lanes = <double>[];
      final marks =
          <({HistoryEvent event, double left, double width, int lane})>[];
      final events = model.events.where((e) => e.kind == kind).toList()
        ..sort((a, b) => a.start.compareTo(b.start));
      for (final event in events) {
        final left = offset(event.start).clamp(0.0, width - 120).toDouble();
        final span = kind == HistoryEventKind.medication
            ? (offset(event.end ?? end) - left)
                  .clamp(120.0, width - left)
                  .toDouble()
            : 120.0;
        var lane = lanes.indexWhere((last) => last <= left);
        if (lane < 0) {
          lane = lanes.length;
          lanes.add(0);
        }
        lanes[lane] = left + span + 4;
        marks.add((event: event, left: left, width: span, lane: lane));
      }
      tracks.add((
        kind: kind,
        marks: marks,
        height: math.max(36.0, lanes.length * 36.0),
      ));
    }
    if (!_positioned) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _scroll.hasClients) {
          _scroll.jumpTo(_scroll.position.maxScrollExtent);
          _positioned = true;
        }
      });
    }
    final totalHeight =
        24.0 + tracks.fold<double>(0, (height, t) => height + t.height);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.paper,
        border: Border.symmetric(horizontal: BorderSide(color: p.line)),
      ),
      child: model.events.isEmpty
          ? Center(child: Text(l.historyNoEvents))
          : SingleChildScrollView(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 100,
                    child: Column(
                      children: [
                        const SizedBox(height: 24),
                        for (final track in tracks)
                          Container(
                            height: track.height,
                            alignment: Alignment.centerLeft,
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              border: Border(bottom: BorderSide(color: p.line)),
                            ),
                            child: Text(
                              labels[track.kind.index],
                              style: const TextStyle(fontSize: 11),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      key: const Key('history-timeline'),
                      controller: _scroll,
                      scrollDirection: Axis.horizontal,
                      child: SizedBox(
                        width: width,
                        height: totalHeight,
                        child: Column(
                          children: [
                            SizedBox(
                              height: 24,
                              child: Row(
                                children: [
                                  for (var i = 0; i < months; i++)
                                    SizedBox(
                                      width: 104,
                                      child: Text(
                                        DateFormat.yMMM(l.localeName).format(
                                          DateTime.utc(
                                            start.year,
                                            start.month + i,
                                          ),
                                        ),
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: p.secondary,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            for (final track in tracks)
                              Container(
                                height: track.height,
                                decoration: BoxDecoration(
                                  border: Border(
                                    bottom: BorderSide(color: p.line),
                                  ),
                                ),
                                child: Stack(
                                  children: [
                                    for (final mark in track.marks)
                                      Positioned(
                                        left: mark.left,
                                        top: mark.lane * 36,
                                        width: mark.width,
                                        height: 32,
                                        child: Tooltip(
                                          message:
                                              '${mark.event.name}\n${mark.event.start}${mark.event.end == null ? '' : ' — ${mark.event.end}'}\n${mark.event.detail}',
                                          child: OutlinedButton(
                                            style: OutlinedButton.styleFrom(
                                              padding: EdgeInsets.only(
                                                left:
                                                    (_scroll.hasClients
                                                            ? _scroll.offset -
                                                                  mark.left
                                                            : 0)
                                                        .clamp(
                                                          0.0,
                                                          mark.width - 100,
                                                        )
                                                        .toDouble() +
                                                    6,
                                                right: 6,
                                              ),
                                              alignment: Alignment.centerLeft,
                                              foregroundColor: switch (track
                                                  .kind) {
                                                HistoryEventKind.medication =>
                                                  p.eventMedication,
                                                HistoryEventKind.illness =>
                                                  p.eventIllness,
                                                HistoryEventKind.complaint =>
                                                  p.eventComplaint,
                                                HistoryEventKind.measurement =>
                                                  p.eventMeasurement,
                                              },
                                              backgroundColor:
                                                  mark.event.end == null
                                                  ? OrangePalette.transparent
                                                  : p.eventRangeSurface,
                                              side: BorderSide(
                                                color: mark.event.end == null
                                                    ? OrangePalette.transparent
                                                    : p.eventRangeBorder,
                                              ),
                                            ),
                                            onPressed: () => showDialog<void>(
                                              context: context,
                                              builder: (context) => AlertDialog(
                                                title: Text(mark.event.name),
                                                content: Text(
                                                  '${mark.event.start}${mark.event.end == null ? '' : ' — ${mark.event.end}'}\n${mark.event.detail}',
                                                ),
                                                actions: [
                                                  TextButton(
                                                    onPressed: () =>
                                                        Navigator.of(context)
                                                            .pop(),
                                                    child: Text(l.close),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            child: Text(
                                              mark.event.name,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 10,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
