import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../presentation/reference_widgets.dart';
import '../view_models/home_dashboard_data.dart';
import 'home_guide.dart';

Future<HomeGuideStep?> showHomeWidgetConfig(
  BuildContext context, {
  required List<HomeWidgetData> widgets,
  required Iterable<String> selected,
  required Iterable<String> comparisons,
  required Future<bool> Function(List<String>, List<String>) onSave,
  HomeGuideStep? guideStep,
}) async {
  final l = AppLocalizations.of(context);
  final key = GlobalKey<_HomeWidgetConfigState>();
  final guide = ValueNotifier(guideStep);
  HomeGuideStep? destination;
  await showReferenceSheet(
    context,
    l.homeConfigureTitle,
    _HomeWidgetConfig(
      key: key,
      widgets: widgets,
      selected: selected,
      comparisons: comparisons,
      onSave: onSave,
      guide: guide,
      onLeaveGuide: (step) => destination = step,
    ),
    footer: ValueListenableBuilder(
      valueListenable: guide,
      builder: (context, step, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (step != null)
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * .33,
              ),
              child: SingleChildScrollView(
                child: HomeGuideCard(
                  step: step,
                  onStep: (step) => key.currentState?._changeStep(step),
                  onClose: () => key.currentState?._leave(),
                ),
              ),
            ),
          const SizedBox(height: 4),
          HomeGuideTarget(
            highlight: step == HomeGuideStep.save,
            child: FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size(120, 44)),
              onPressed: () => key.currentState?._save(),
              child: Text(l.homeDone),
            ),
          ),
        ],
      ),
    ),
  );
  return destination;
}

class _HomeWidgetConfig extends StatefulWidget {
  const _HomeWidgetConfig({
    super.key,
    required this.widgets,
    required this.selected,
    required this.comparisons,
    required this.onSave,
    required this.guide,
    required this.onLeaveGuide,
  });
  final List<HomeWidgetData> widgets;
  final ValueNotifier<HomeGuideStep?> guide;
  final ValueChanged<HomeGuideStep?> onLeaveGuide;
  final Iterable<String> selected, comparisons;
  final Future<bool> Function(List<String>, List<String>) onSave;

  @override
  State<_HomeWidgetConfig> createState() => _HomeWidgetConfigState();
}

class _HomeWidgetConfigState extends State<_HomeWidgetConfig> {
  late final _selected = widget.selected.toSet();
  late final _comparisons = widget.comparisons.toSet();
  late bool _metrics = _step == HomeGuideStep.pickMetric;
  bool _saving = false, _failed = false;
  String _query = '';
  HomeGuideStep? get _step => widget.guide.value;
  final _target = GlobalKey();
  late final _guideSystem =
      widget.widgets
          .where(
            (w) => w.kind == HomeWidgetKind.system && _selected.contains(w.id),
          )
          .firstOrNull ??
      widget.widgets.where((w) => w.kind == HomeWidgetKind.system).firstOrNull;

  @override
  void initState() {
    super.initState();
    if (_step != null) _reveal();
  }

  void _reveal() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _target.currentContext;
      if (mounted && target != null) {
        Scrollable.ensureVisible(target, alignment: .35);
      }
    });
  }

  Widget _spot(bool highlight, Widget child) => HomeGuideTarget(
    key: highlight ? _target : null,
    highlight: highlight,
    child: child,
  );

  void _leave([HomeGuideStep? step]) {
    if (_saving) return;
    widget.onLeaveGuide(step);
    Navigator.of(context).pop();
  }

  void _select(String id, bool selected) => setState(() {
    if (selected) {
      _selected.add(id);
    } else {
      _selected.remove(id);
    }
  });

  Future<void> _save() async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _failed = false;
    });
    final saved = await widget.onSave(
      _selected.toList(),
      _comparisons.toList(),
    );
    if (!mounted) return;
    if (saved && ModalRoute.of(context)?.isCurrent == true) {
      if (_step != null) widget.onLeaveGuide(HomeGuideStep.expand);
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _saving = false;
      _failed = !saved;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = OrangePalette.of(context);
    final systems = widget.widgets.where(
      (w) => w.kind == HomeWidgetKind.system,
    );
    final metrics = systems.expand((w) => w.metrics).toList();
    final pinned = metrics.where((w) => _selected.contains(w.id));
    final matches = metrics.where(
      (w) => _searchable('${w.title} ${w.description}').contains(_query),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          children: [
            for (final (metricTab, label) in [
              (false, l.homeWidgetsTab),
              (true, l.homeMetricsTab),
            ])
              _spot(
                metricTab && _step == HomeGuideStep.openMetrics,
                ChoiceChip(
                  label: Text(label),
                  selected: _metrics == metricTab,
                  onSelected: _saving
                      ? null
                      : (_) {
                          if (metricTab && _step == HomeGuideStep.openMetrics) {
                            _changeStep(HomeGuideStep.pickMetric);
                          } else {
                            setState(() => _metrics = metricTab);
                          }
                        },
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        if (_metrics) ...[
          TextField(
            key: const Key('home-metric-search'),
            enabled: !_saving,
            onChanged: (query) =>
                setState(() => _query = _searchable(query.trim())),
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              labelText: l.historySearch,
            ),
          ),
          if (pinned.isNotEmpty)
            Wrap(
              spacing: 6,
              children: [
                for (final metric in pinned)
                  InputChip(
                    label: Text(metric.title),
                    onDeleted: _saving ? null : () => _select(metric.id, false),
                  ),
              ],
            ),
          if (matches.isEmpty)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(l.noMatches),
            ),
          for (final metric in matches)
            _choice(
              metric,
              highlight:
                  _step == HomeGuideStep.pickMetric &&
                  metric == matches.firstOrNull,
            ),
        ] else ...[
          SectionHeading(l.homeOtherWidgets),
          for (final item in widget.widgets.where(
            (w) => w.kind != HomeWidgetKind.system,
          ))
            _choice(
              item,
              highlight: item.id == 'diary' && _step == HomeGuideStep.addWidget,
            ),
          const SizedBox(height: 8),
          SectionHeading(l.systemsHeading),
          LayoutBuilder(
            builder: (context, constraints) {
              final compact =
                  constraints.maxWidth >= 315 &&
                  MediaQuery.textScalerOf(context).scale(1) <= 1.25;
              const column = 57.0;
              return Column(
                children: [
                  if (compact)
                    Row(
                      children: [
                        const Spacer(),
                        for (final label in [
                          l.homeChart,
                          l.homeTwoVisitsShort,
                          l.homeOnScreen,
                        ])
                          SizedBox(
                            width: column,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 3,
                                vertical: 6,
                              ),
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: p.accentSoft,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  label,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  for (final item in systems) ...[
                    if (compact)
                      Row(
                        children: [
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsetsDirectional.only(end: 6),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.title,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  if (item.description.isNotEmpty)
                                    Text(
                                      item.description,
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: p.secondary,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                          for (final comparison in [false, true])
                            SizedBox(
                              width: column,
                              child: _format(item, comparison, iconOnly: true),
                            ),
                          SizedBox(
                            width: column,
                            child: _spot(
                              _step == HomeGuideStep.visibility &&
                                  item == _guideSystem,
                              Semantics(
                                label: '${l.homeOnScreen} · ${item.title}',
                                child: Checkbox(
                                  value: _selected.contains(item.id),
                                  onChanged: _saving
                                      ? null
                                      : (value) => _select(item.id, value!),
                                ),
                              ),
                            ),
                          ),
                        ],
                      )
                    else
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _choice(
                            item,
                            highlight:
                                _step == HomeGuideStep.visibility &&
                                item == _guideSystem,
                          ),
                          Wrap(
                            spacing: 6,
                            children: [
                              for (final comparison in [false, true])
                                _format(item, comparison),
                            ],
                          ),
                        ],
                      ),
                    Divider(height: 1, color: p.line),
                  ],
                ],
              );
            },
          ),
        ],
        if (_failed)
          Semantics(
            liveRegion: true,
            child: Text(l.homeSettingsError, style: TextStyle(color: p.red)),
          ),
      ],
    );
  }

  void _changeStep(HomeGuideStep next) {
    if (_saving) return;
    if (!next.inConfiguration) {
      _leave(next);
      return;
    }
    setState(() {
      widget.guide.value = next;
      _metrics = next == HomeGuideStep.pickMetric;
    });
    _reveal();
  }

  Widget _format(
    HomeWidgetData item,
    bool comparison, {
    bool iconOnly = false,
  }) {
    final l = AppLocalizations.of(context);
    final label = comparison ? l.homeTwoVisits : l.homeChart;
    final selected = _comparisons.contains(item.id) == comparison;
    final key = ValueKey(
      'home-format-${item.id}-${comparison ? 'comparison' : 'chart'}',
    );
    void choose() => setState(() {
      if (comparison) {
        _comparisons.add(item.id);
      } else {
        _comparisons.remove(item.id);
      }
    });
    return _spot(
      _step == HomeGuideStep.format && item == _guideSystem && !selected,
      iconOnly
          ? Semantics(
              selected: selected,
              child: IconButton(
                key: key,
                tooltip: '${item.title} · $label',
                isSelected: selected,
                onPressed: _saving ? null : choose,
                icon: const Icon(Icons.check_box_outline_blank, size: 19),
                selectedIcon: const Icon(Icons.check_box, size: 19),
              ),
            )
          : ChoiceChip(
              key: key,
              label: Text(label),
              selected: selected,
              onSelected: _saving ? null : (_) => choose(),
            ),
    );
  }

  Widget _choice(HomeWidgetData widget, {bool highlight = false}) => _spot(
    highlight,
    CheckboxListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      secondary: Icon(widget.icon, size: 20),
      title: Text(widget.title),
      subtitle: widget.description.isEmpty ? null : Text(widget.description),
      value: _selected.contains(widget.id),
      onChanged: _saving ? null : (value) => _select(widget.id, value!),
    ),
  );

  String _searchable(String value) => value.toLowerCase().replaceAll('ё', 'е');
}
