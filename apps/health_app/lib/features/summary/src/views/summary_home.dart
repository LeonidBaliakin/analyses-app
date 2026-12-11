import 'package:design_system/design_system.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../presentation/reference_widgets.dart';
import '../../../settings/settings.dart';
import '../view_models/home_dashboard_data.dart';
import 'home_previews.dart';
import 'home_grid.dart';
import 'home_guide.dart';
import 'home_widget_config.dart';

class SummaryHome extends StatefulWidget {
  const SummaryHome({
    required this.settings,
    required this.classic,
    required this.example,
    required this.hasData,
    required this.widgets,
    required this.onAddAnalysis,
    required this.onProfile,
    required this.onDiary,
    required this.onEvent,
    required this.onOpenHistory,
    required this.onOpenWidget,
    this.specialCards = const {},
    this.diarySeries = const [],
    this.onToggleExample,
    this.onManualEntry,
    this.previewPersonal,
    this.loading = false,
    this.loadError,
    this.onReload,
    super.key,
  });

  final SettingsViewModel settings;
  final Widget classic;
  final bool example, hasData, loading;
  final bool? previewPersonal;
  final String? loadError;
  final VoidCallback? onReload;
  final List<HomeWidgetData> widgets;
  final List<HomeDiarySeries> diarySeries;
  final Map<String, Widget> specialCards;
  final VoidCallback onAddAnalysis, onProfile, onDiary, onEvent, onOpenHistory;
  final VoidCallback? onToggleExample, onManualEntry;
  final ValueChanged<HomeWidgetData> onOpenWidget;

  @override
  State<SummaryHome> createState() => SummaryHomeState();
}

class SummaryHomeState extends State<SummaryHome> {
  String get _modeKey =>
      widget.example ? 'home.example.mode' : 'home.local.mode';
  String get _guideKey =>
      widget.example ? 'home.example.guide' : 'home.local.guide';
  static const _exampleOrder = [
    'metric:0-1',
    'metric:0-0',
    'system:1',
    'system:0',
  ];
  String get _orderKey =>
      widget.example ? 'home.example.order' : 'home.local.order';
  String get _formatsKey =>
      widget.example ? 'home.example.formats' : 'home.local.formats';
  Map<String, List<String>> get _prefs =>
      widget.settings.preferences.uiSelections;
  bool get _personal =>
      widget.previewPersonal ??
      (_prefs[_modeKey]?.contains('personal') ?? false);
  List<String> get _order =>
      _prefs[_orderKey] ?? (widget.example ? _exampleOrder : const []);
  List<String> get _comparisons => _prefs[_formatsKey] ?? const [];
  bool _editing = false, _working = false;
  HomeGuideStep? _guide;
  final _guideTarget = GlobalKey();
  String? _expanded;

  List<HomeWidgetData> get _items {
    final catalog = {
      for (final entry in widget.widgets) entry.id: entry,
      for (final metric in widget.widgets.expand((entry) => entry.metrics)) ...{
        metric.id: metric,
        for (final alias in metric.aliases) alias: metric,
      },
    };
    return _order
        .map((id) => catalog[id])
        .whereType<HomeWidgetData>()
        .toSet()
        .toList();
  }

  Future<bool> _save(Map<String, Iterable<String>> changes) async {
    if (_working) return false;
    setState(() => _working = true);
    final ok = await widget.settings.setOrderedUiSelections(changes);
    if (mounted) {
      setState(() => _working = false);
      if (!ok) {
        final l = AppLocalizations.of(context);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l.homeSettingsError)));
      }
    }
    return ok;
  }

  Future<void> _switch(bool personal) async {
    if (personal == _personal) return;
    final first = personal && !(_prefs[_guideKey]?.contains('seen') ?? false);
    final ok = await _save({
      _modeKey: [if (personal) 'personal'],
      if (first) _guideKey: ['seen'],
    });
    if (!mounted || !ok) return;
    setState(() {
      _guide = first ? _firstGuideStep : null;
      _editing = false;
    });
  }

  @override
  void didUpdateWidget(SummaryHome oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.example != widget.example) {
      _guide = null;
      _expanded = null;
      _editing = false;
    }
  }

  Future<void> openConfiguration({bool switchToPersonal = false}) async {
    if (!widget.hasData) return;
    if (switchToPersonal &&
        !_personal &&
        !await _save({
          _modeKey: ['personal'],
        })) {
      return;
    }
    if (mounted) await _configure();
  }

  HomeGuideStep get _firstGuideStep =>
      widget.hasData ? HomeGuideStep.configure : HomeGuideStep.firstAnalysis;

  Future<void> _configure() async {
    if (_guide == HomeGuideStep.configure) {
      await _goGuide(HomeGuideStep.addWidget);
    } else {
      await _showConfiguration();
    }
  }

  Future<HomeGuideStep?> _showConfiguration({HomeGuideStep? guideStep}) =>
      showHomeWidgetConfig(
        context,
        widgets: widget.widgets,
        selected: _items.map((item) => item.id),
        comparisons: _comparisons,
        onSave: (order, formats) =>
            _save({_orderKey: order, _formatsKey: formats}),
        guideStep: guideStep,
      );

  Future<void> _goGuide(HomeGuideStep? step) async {
    if (step == _guide) return;
    setState(() {
      _guide = step;
      _editing = step == HomeGuideStep.move && _items.isNotEmpty;
    });
    if (step?.inConfiguration == true) {
      final destination = await _showConfiguration(guideStep: step);
      if (mounted && _guide == step) await _goGuide(destination);
      return;
    }
    if (step != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final target = _guideTarget.currentContext;
        if (mounted && _guide == step && target != null) {
          Scrollable.ensureVisible(
            target,
            alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
          );
        }
      });
    }
  }

  Widget _spot(HomeGuideStep step, Widget child, {bool enabled = true}) {
    final highlighted = enabled && _guide == step;
    return HomeGuideTarget(
      key: highlighted ? _guideTarget : null,
      highlight: highlighted,
      child: child,
    );
  }

  void _move(String id, String before) {
    if (id == before || _working) return;
    final ids = _items.map((item) => item.id).toList();
    final target = ids.indexOf(before);
    if (target < 0 || !ids.remove(id)) return;
    ids.insert(target, id);
    _save({_orderKey: ids});
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.settings,
    builder: (context, _) {
      final l = AppLocalizations.of(context);
      final personalHasData = _personal && widget.hasData;
      final showClassic = widget.hasData && !_personal;
      return Column(
        children: [
          if (widget.example && widget.onToggleExample != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 10,
                crossAxisAlignment: WrapCrossAlignment.center,
                alignment: WrapAlignment.spaceBetween,
                children: [
                  Text(l.demoTitle),
                  TextButton(
                    onPressed: widget.onToggleExample,
                    child: Text(l.homeOwnData),
                  ),
                ],
              ),
            ),
          _modes(context),
          Expanded(
            child: IndexedStack(
              index: showClassic
                  ? 0
                  : personalHasData
                  ? 2
                  : 1,
              sizing: StackFit.expand,
              children: [
                widget.hasData ? widget.classic : const SizedBox.shrink(),
                KeyedSubtree(
                  key: const PageStorageKey('first-home-scroll'),
                  child: ReferencePage(
                    children: [
                      if (widget.loading)
                        const LinearProgressIndicator()
                      else if (widget.loadError case final error?)
                        Column(
                          children: [
                            Text(error),
                            TextButton(
                              onPressed: widget.onReload,
                              child: Text(l.retry),
                            ),
                          ],
                        )
                      else
                        _first(context),
                    ],
                  ),
                ),
                KeyedSubtree(
                  key: const PageStorageKey('dashboard-scroll'),
                  child: ReferencePage(children: [_dashboard(context)]),
                ),
              ],
            ),
          ),
        ],
      );
    },
  );

  Widget _modes(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = OrangePalette.of(context);
    Widget option(bool personal, String label) {
      final selected = _personal == personal;
      final action = _working ? null : () => _switch(personal);
      return Semantics(
        key: Key(personal ? 'home-personal' : 'home-classic'),
        button: true,
        selected: selected,
        label: label,
        onTap: action,
        excludeSemantics: true,
        child: TextButton(
          onPressed: action,
          style: TextButton.styleFrom(
            foregroundColor: selected ? p.ink : p.secondary,
            backgroundColor: selected ? p.card : OrangePalette.transparent,
            minimumSize: const Size(0, 42),
            padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
      );
    }

    return Container(
      constraints: const BoxConstraints(maxWidth: 1180),
      margin: const EdgeInsets.fromLTRB(12, 5, 12, 0),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: p.accentSoft,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(child: option(false, l.homeClassic)),
          const SizedBox(width: 4),
          Expanded(
            child: SpotlightAnchor(
              id: 'home-personal-mode',
              child: option(true, l.homePersonal),
            ),
          ),
        ],
      ),
    );
  }

  Widget _first(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = OrangePalette.of(context);
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (widget.onToggleExample != null)
                    SpotlightAnchor(
                      id: 'home-example',
                      child: TextButton(
                        onPressed: widget.onToggleExample,
                        child: Text(l.localExample),
                      ),
                    ),
                  if (_personal)
                    IconButton(
                      tooltip: l.homeHelp,
                      onPressed: () => _goGuide(_firstGuideStep),
                      icon: const Icon(Icons.help_outline),
                    ),
                ],
              ),
            ),
            if (_personal && _guide != null) _guideCard(context),
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(width: 3, color: p.accent)),
                ),
                child: Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: PaperCard(
                    translucent: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _HomeIcon(Icons.show_chart),
                        const SizedBox(height: 8),
                        Text(
                          l.homeFirstAnalysis,
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          l.homeFirstAnalysisHint,
                          style: TextStyle(color: p.secondary),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          children: [
                            _spot(
                              HomeGuideStep.firstAnalysis,
                              FilledButton(
                                onPressed: () {
                                  if (_guide == HomeGuideStep.firstAnalysis) {
                                    _goGuide(null);
                                  }
                                  widget.onAddAnalysis();
                                },
                                style: FilledButton.styleFrom(
                                  minimumSize: const Size(0, 44),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 8,
                                  ),
                                ),
                                child: Text(l.addAnalysis),
                              ),
                            ),
                            if (widget.onManualEntry != null)
                              TextButton(
                                onPressed: widget.onManualEntry,
                                child: Text(l.addManually),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            for (final (key, icon, label, hint, action) in [
              (
                'create-profile',
                Icons.person_outline,
                l.homeFillProfile,
                l.homeProfileHint,
                widget.onProfile,
              ),
              (
                'home-diary',
                Icons.calendar_month_outlined,
                l.measurementDiary,
                l.diaryTileSubtitle,
                widget.onDiary,
              ),
              (
                'home-event',
                Icons.event_note_outlined,
                l.addEvent,
                l.homeEventHint,
                widget.onEvent,
              ),
            ])
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: PaperCard(
                  padding: EdgeInsets.zero,
                  child: ListTile(
                    key: Key(key),
                    onTap: action,
                    leading: _HomeIcon(
                      icon,
                      color: key == 'home-diary'
                          ? p.diaryShortcutInk
                          : key == 'home-event'
                          ? p.launchInk
                          : p.homeIconInk,
                      surface: key == 'home-diary'
                          ? p.diaryShortcutSurface
                          : key == 'home-event'
                          ? p.eventShortcutSurface
                          : p.homeIconSurface,
                    ),
                    minTileHeight: 62,
                    minVerticalPadding: 6,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                    title: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        Text(
                          hint,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                    trailing: const Icon(Icons.chevron_right),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _guideCard(BuildContext context) {
    final l = AppLocalizations.of(context);
    final step = _guide!;
    final items = _items;
    final system = items
        .where(
          (item) =>
              item.kind == HomeWidgetKind.system && item.highlight != null,
        )
        .firstOrNull;
    final (String label, VoidCallback? action) = switch (step) {
      HomeGuideStep.configure => (l.homeConfigureTitle, _configure),
      HomeGuideStep.expand when system != null => (
        l.homeExpand,
        () => _toggleExpanded(system.id),
      ),
      HomeGuideStep.order when items.isNotEmpty => (
        l.homeOrder,
        () => _goGuide(HomeGuideStep.move),
      ),
      HomeGuideStep.move when items.length > 1 => (
        l.homeMoveDown,
        () => _move(items[0].id, items[1].id),
      ),
      HomeGuideStep.firstAnalysis => (
        l.addAnalysis,
        () {
          _goGuide(null);
          widget.onAddAnalysis();
        },
      ),
      _ => ('', null),
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: HomeGuideCard(
        step: step,
        onStep: _goGuide,
        onClose: () => _goGuide(null),
        action: action == null
            ? null
            : TextButton(onPressed: action, child: Text(label)),
      ),
    );
  }

  void _toggleExpanded(String id) =>
      setState(() => _expanded = _expanded == id ? null : id);

  Widget _dashboard(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = OrangePalette.of(context);
    final items = _items;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [
            SectionHeading(l.homeWidgets),
            Wrap(
              spacing: 5,
              children: [
                SpotlightAnchor(
                  id: 'home-configure',
                  child: _spot(
                    HomeGuideStep.configure,
                    OutlinedButton.icon(
                      onPressed: _working ? null : _configure,
                      icon: const Icon(Icons.tune, size: 18),
                      label: Text(l.homeConfigure),
                    ),
                  ),
                ),
                if (items.isNotEmpty)
                  _spot(
                    HomeGuideStep.order,
                    OutlinedButton.icon(
                      onPressed: () {
                        if (_guide == HomeGuideStep.order) {
                          _goGuide(HomeGuideStep.move);
                        } else {
                          setState(() => _editing = !_editing);
                        }
                      },
                      icon: Icon(
                        _editing ? Icons.check : Icons.swap_vert,
                        size: 18,
                      ),
                      label: Text(_editing ? l.homeDone : l.homeOrder),
                    ),
                  ),
                IconButton(
                  tooltip: l.homeHelp,
                  onPressed: () =>
                      _goGuide(_guide == null ? _firstGuideStep : null),
                  icon: const Icon(Icons.help_outline),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (_guide case final step?
            when !step.inConfiguration && step != HomeGuideStep.firstAnalysis)
          _guideCard(context),
        if (_editing)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(l.homeOrderHint, style: TextStyle(color: p.secondary)),
          ),
        if (items.isEmpty)
          PaperCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.homeAddWidgetsHint),
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: _configure,
                  child: Text(l.homeConfigureTitle),
                ),
              ],
            ),
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              const gap = 10.0;
              final scale = MediaQuery.textScalerOf(context).scale(1);
              final columns = constraints.maxWidth >= 740 && scale <= 1.35
                  ? 4
                  : constraints.maxWidth >= 300 && scale <= 1.5
                  ? 2
                  : 1;
              return HomeGrid(
                columns: columns,
                spacing: gap,
                children: [
                  for (final (index, item) in items.indexed)
                    HomeGridTile(
                      key: ValueKey('home-widget-${item.id}'),
                      columns: switch (item.kind) {
                        HomeWidgetKind.metric => 1,
                        HomeWidgetKind.system when _expanded != item.id => 1,
                        HomeWidgetKind.latest ||
                        HomeWidgetKind.events when columns == 2 => 1,
                        _ => 2,
                      },
                      child: DragTarget<String>(
                        onWillAcceptWithDetails: (details) =>
                            _editing && !_working && details.data != item.id,
                        onAcceptWithDetails: (details) =>
                            _move(details.data, item.id),
                        builder: (context, candidates, _) => DecoratedBox(
                          decoration: BoxDecoration(
                            color: candidates.isEmpty ? null : p.accentSoft,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (_editing)
                                Wrap(
                                  children: [
                                    LongPressDraggable<String>(
                                      data: item.id,
                                      feedback: Material(
                                        elevation: 3,
                                        borderRadius: BorderRadius.circular(10),
                                        child: Padding(
                                          padding: const EdgeInsets.all(8),
                                          child: Text(item.title),
                                        ),
                                      ),
                                      child: const Padding(
                                        padding: EdgeInsets.all(10),
                                        child: Icon(
                                          Icons.drag_indicator,
                                          size: 18,
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: l.homeMoveUp,
                                      onPressed: index == 0 || _working
                                          ? null
                                          : () => _move(
                                              item.id,
                                              items[index - 1].id,
                                            ),
                                      icon: const Icon(
                                        Icons.arrow_upward,
                                        size: 17,
                                      ),
                                    ),
                                    _spot(
                                      HomeGuideStep.move,
                                      IconButton(
                                        tooltip: l.homeMoveDown,
                                        onPressed:
                                            index == items.length - 1 ||
                                                _working
                                            ? null
                                            : () => _move(
                                                item.id,
                                                items[index + 1].id,
                                              ),
                                        icon: const Icon(
                                          Icons.arrow_downward,
                                          size: 17,
                                        ),
                                      ),
                                      enabled: index == 0 && items.length > 1,
                                    ),
                                  ],
                                ),
                              LongPressDraggable<String>(
                                data: item.id,
                                maxSimultaneousDrags: _editing || _working
                                    ? 0
                                    : 1,
                                onDragStarted: () =>
                                    setState(() => _editing = true),
                                feedback: Material(
                                  elevation: 3,
                                  borderRadius: BorderRadius.circular(10),
                                  child: Padding(
                                    padding: const EdgeInsets.all(8),
                                    child: Text(item.title),
                                  ),
                                ),
                                child: IgnorePointer(
                                  ignoring: _editing,
                                  child: _face(context, item),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
      ],
    );
  }

  Widget _systemSummary(BuildContext context, HomeWidgetData item) {
    final l = AppLocalizations.of(context);
    final p = OrangePalette.of(context);
    final statuses = item.metrics
        .map((metric) => metric.points.lastOrNull?.status)
        .where(
          (status) => status == 'ok' || status == 'high' || status == 'low',
        )
        .toList();
    final abnormal = statuses.where((status) => status != 'ok').length;
    final status = item.fromExample
        ? abnormal > 0
              ? l.homeOutsideReference(abnormal)
              : statuses.length == item.metrics.length
              ? l.homeAllWithinReference
              : l.homeHasResults
        : abnormal == 0
        ? l.allNormal
        : l.abnormalCount(abnormal);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          [l.resultCount(item.metrics.length), ?item.updatedDate].join(' · '),
          style: TextStyle(color: p.secondary, fontSize: 11),
        ),
        if (item.fromExample || statuses.isNotEmpty)
          Text(
            status,
            style: TextStyle(
              color: abnormal == 0 ? p.green : p.red,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
      ],
    );
  }

  Widget _face(BuildContext context, HomeWidgetData item) {
    final l = AppLocalizations.of(context);
    final p = OrangePalette.of(context);
    final supplied = widget.specialCards[item.id];
    if (supplied != null) return supplied;
    final expanded = _expanded == item.id;
    final highlight = item.highlight;
    final headerColor = item.headerColor;
    final headerInk = headerColor == null
        ? null
        : headerColor == OrangePalette.metabolismGroup
        ? OrangePalette.warmGroupInk
        : OrangePalette.onBrand;
    final format = _comparisons.contains(item.id)
        ? HomePreview.comparison
        : HomePreview.chart;
    final onTap = switch (item.kind) {
      HomeWidgetKind.history || HomeWidgetKind.latest => widget.onOpenHistory,
      HomeWidgetKind.events => widget.onEvent,
      HomeWidgetKind.diary => widget.onDiary,
      _ => () => widget.onOpenWidget(item),
    };
    final pinnedExample =
        item.fromExample && item.kind == HomeWidgetKind.metric;
    final flushHeading = item.fromExample && headerColor != null;
    final header = Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: flushHeading ? null : BorderRadius.circular(8),
        child: Ink(
          key: headerColor == null ? null : ValueKey('home-heading-${item.id}'),
          decoration: headerColor == null
              ? null
              : BoxDecoration(
                  color: headerColor,
                  borderRadius: flushHeading ? null : BorderRadius.circular(8),
                ),
          padding: EdgeInsets.symmetric(
            vertical: pinnedExample ? 2 : (headerColor == null ? 5 : 8),
            horizontal: flushHeading ? 12 : (headerColor == null ? 0 : 8),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: flushHeading ? 42 : 0),
            child: Row(
              children: [
                if (item.iconAsset case final asset?)
                  SvgPicture.asset(
                    asset,
                    width: 30,
                    height: 30,
                    colorFilter: ColorFilter.mode(
                      headerInk ?? p.accent,
                      BlendMode.srcIn,
                    ),
                  )
                else if (!pinnedExample)
                  Icon(item.icon, color: headerInk ?? p.accent, size: 19),
                if (!pinnedExample) const SizedBox(width: 7),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: headerInk,
                        ),
                      ),
                      if (item.kind == HomeWidgetKind.system &&
                          (!item.fromExample || expanded) &&
                          item.description.isNotEmpty)
                        Text(
                          item.description,
                          style: TextStyle(
                            fontSize: 10,
                            color: headerInk ?? p.secondary,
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
    );
    return PaperCard(
      header: flushHeading ? header : null,
      padding: flushHeading
          ? const EdgeInsets.fromLTRB(10, 6, 10, 8)
          : const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!flushHeading) header,
          if (item.kind == HomeWidgetKind.system && highlight != null) ...[
            if (headerColor != null && !flushHeading) const SizedBox(height: 6),
            HomePreviewView(metric: highlight, format: format),
            if (!expanded)
              Padding(
                padding: const EdgeInsets.only(top: 5),
                child: _systemSummary(context, item),
              ),
            if (expanded) ...[
              if (highlight.points.length > 1) ...[
                const Divider(),
                HomePreviewView(
                  key: ValueKey('home-expanded-trend-${item.id}'),
                  metric: highlight,
                  fullTrend: true,
                ),
              ],
              for (final metric in item.metrics.take(3)) ...[
                const Divider(),
                InkWell(
                  key: ValueKey('home-system-indicator-${metric.id}'),
                  onTap: () => widget.onOpenWidget(metric),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          metric.title,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        HomeReferenceComparison(metric: metric),
                      ],
                    ),
                  ),
                ),
              ],
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton.icon(
                  onPressed: onTap,
                  label: Text(l.homeAllSystemIndicators),
                  icon: const Icon(Icons.chevron_right, size: 17),
                  iconAlignment: IconAlignment.end,
                ),
              ),
            ],
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: _spot(
                HomeGuideStep.expand,
                IconButton(
                  tooltip: expanded ? l.homeCollapse : l.homeExpand,
                  onPressed: () => _toggleExpanded(item.id),
                  style: flushHeading
                      ? IconButton.styleFrom(
                          minimumSize: const Size.square(38),
                          side: BorderSide(color: p.line),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(9),
                          ),
                        )
                      : null,
                  icon: Icon(
                    expanded ? Icons.close_fullscreen : Icons.open_in_full,
                    size: 17,
                  ),
                ),
                enabled:
                    _items
                        .where(
                          (item) =>
                              item.kind == HomeWidgetKind.system &&
                              item.highlight != null,
                        )
                        .firstOrNull
                        ?.id ==
                    item.id,
              ),
            ),
          ] else if (item.kind == HomeWidgetKind.system)
            Text(l.noData)
          else if (item.kind == HomeWidgetKind.metric) ...[
            if (item.points.lastOrNull case final latest?) ...[
              if (item.fromExample)
                Text(
                  switch (latest.status) {
                    'ok' => l.homeWithinReference,
                    'high' => l.homeAboveRange,
                    'low' => l.homeBelowRange,
                    _ => l.homeReferenceMissing,
                  },
                  style: TextStyle(
                    color: item.pointColor(p, latest.status),
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              Padding(
                padding: EdgeInsets.only(top: item.fromExample ? 1 : 4),
                child: Text.rich(
                  TextSpan(
                    text: item.displayValue(latest, l.localeName),
                    children: [
                      if (item.unit.isNotEmpty)
                        TextSpan(
                          text: ' ${item.unit}',
                          style: item.fromExample
                              ? TextStyle(fontSize: 10, color: p.secondary)
                              : null,
                        ),
                    ],
                  ),
                  style: TextStyle(
                    fontSize: item.fromExample ? 24 : 20,
                    fontWeight: FontWeight.w800,
                    color: item.pointColor(p, latest.status),
                  ),
                ),
              ),
              if (!item.fromExample)
                Text(switch (latest.status) {
                  'ok' => l.inRange,
                  'high' => l.homeAboveRange,
                  'low' => l.homeBelowRange,
                  _ => item.points.length <= 1 ? latest.date : '',
                }, style: TextStyle(color: p.secondary, fontSize: 11)),
            ],
            HomeReferenceComparison(metric: item),
          ] else if (item.kind == HomeWidgetKind.diary) ...[
            if (widget.diarySeries.isEmpty) Text(l.diaryEmpty),
            for (final series in widget.diarySeries) ...[
              const Divider(),
              HomeDiaryPreview(series: series),
            ],
          ] else if (item.description.isNotEmpty)
            Text(item.description, style: TextStyle(color: p.secondary)),
        ],
      ),
    );
  }
}

class _HomeIcon extends StatelessWidget {
  const _HomeIcon(this.icon, {this.color, this.surface});
  final IconData icon;
  final Color? color, surface;
  @override
  Widget build(BuildContext context) {
    final p = OrangePalette.of(context);
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: surface ?? p.homeIconSurface,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Icon(icon, size: 22, color: color ?? p.homeIconInk),
    );
  }
}
