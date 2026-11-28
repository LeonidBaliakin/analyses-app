import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../presentation/demo_catalog.dart';
import '../../../../presentation/reference_widgets.dart';
import '../../../../presentation/result_actions.dart';
import '../view_models/result_explanation.dart';
import '../view_models/result_presentation.dart';
import '../view_models/system_guidance.dart';
import '../view_models/system_results_view_model.dart';
import '../widgets/result_reference_scale.dart';
import 'result_detail_view.dart';

class SystemResultsView extends StatefulWidget {
  const SystemResultsView({
    required this.catalog,
    required this.system,
    this.readOnly = false,
    super.key,
  });
  final DemoCatalog catalog;
  final DemoSystem system;
  final bool readOnly;
  @override
  State<SystemResultsView> createState() => _SystemResultsViewState();
}

class _SystemResultsViewState extends State<SystemResultsView> {
  late final model = SystemResultsViewModel(widget.system);
  @override
  void dispose() {
    model.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: model,
    builder: (context, _) {
      final l = AppLocalizations.of(context),
          p = OrangePalette.of(context),
          actions = ResultActionsScope.maybeOf(context),
          specialties = demoSystemSpecialties(widget.system.id),
          guidance = demoSystemGuidance(l, widget.system),
          also = demoAlsoSpecialties(l, widget.system.id);
      return LayoutBuilder(
        builder: (context, c) {
          final columns =
              c.maxWidth > 760 &&
              MediaQuery.textScalerOf(context).scale(12) < 18;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (guidance != null)
                Container(
                  key: ValueKey('system-guidance-${widget.system.id}'),
                  margin: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: p.orangeSoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.schedule_outlined,
                        size: 16,
                        color: p.secondary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l.resultUIValidityDemo,
                              style: TextStyle(fontSize: 10, color: p.muted),
                            ),
                            Text(
                              l.resultUIValidityDescription(
                                guidance.duration,
                                guidance.details,
                              ),
                              style: TextStyle(
                                fontSize: 13,
                                color: p.secondary,
                              ),
                            ),
                            if (guidance.lastSample != null)
                              Text(
                                l.resultUILastSample(guidance.lastSample!),
                                style: TextStyle(
                                  fontSize: 13,
                                  color: p.secondary,
                                ),
                              ),
                            if (!widget.readOnly)
                              TextButton(
                                key: ValueKey(
                                  'system-renew-${widget.system.id}',
                                ),
                                onPressed: actions == null || model.renewing
                                    ? null
                                    : () => model.renew(() async {
                                        final ids = widget.system.results
                                            .map((r) => r.id)
                                            .toList();
                                        if (ids.isNotEmpty &&
                                            actions.takeAgain != null) {
                                          await actions.takeAgain!(ids);
                                        } else {
                                          actions.findLabs();
                                        }
                                      }),
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  minimumSize: const Size(0, 28),
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: Text(
                                  widget.system.results.isEmpty
                                      ? l.resultUIFindLabs
                                      : l.resultUIRenewSystem,
                                ),
                              ),
                            if (model.renewing) const LinearProgressIndicator(),
                            if (model.renewFailed)
                              Semantics(
                                liveRegion: true,
                                child: Text(
                                  l.summarySelectionSaveError,
                                  style: TextStyle(fontSize: 12, color: p.red),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              if (widget.system.results.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Text(l.noSystemData),
                ),
              if (widget.system.results.isNotEmpty)
                Container(
                  key: ValueKey('system-result-header-${widget.system.id}'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  color: p.paper,
                  child: columns
                      ? _wideHeader(context)
                      : c.maxWidth < 280 ||
                            MediaQuery.textScalerOf(context).scale(12) > 18
                      ? Wrap(
                          spacing: 12,
                          runSpacing: 4,
                          children: [
                            _header(context, l.resultUIChooseResult),
                            _header(context, l.resultUILatest),
                          ],
                        )
                      : Row(
                          children: [
                            Expanded(
                              child: _header(context, l.resultUIChooseResult),
                            ),
                            const SizedBox(width: 12),
                            SizedBox(
                              width: 112,
                              child: _header(
                                context,
                                l.resultUILatest,
                                align: TextAlign.right,
                              ),
                            ),
                            const SizedBox(width: 28),
                          ],
                        ),
                ),
              for (final r in widget.system.results)
                Container(
                  key: ValueKey('system-result-${r.id}'),
                  decoration: BoxDecoration(
                    border: Border(bottom: BorderSide(color: p.line)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Semantics(
                        expanded: model.expanded(r.id),
                        button: true,
                        child: InkWell(
                          key: ValueKey('system-result-toggle-${r.id}'),
                          onTap: () => model.toggle(r.id),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: 10,
                              horizontal: 14,
                            ),
                            child: columns
                                ? _wideRow(context, r)
                                : _compactRow(context, r),
                          ),
                        ),
                      ),
                      Offstage(
                        offstage: !model.expanded(r.id),
                        child: Material(
                          color: p.paper,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(14, 4, 14, 16),
                            child: ResultDetailView(
                              key: ValueKey('system-result-detail-${r.id}'),
                              catalog: widget.catalog,
                              result: r,
                              readOnly: widget.readOnly,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              Container(
                key: ValueKey('system-specialists-${widget.system.id}'),
                margin: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: p.accentSoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${l.resultUISpecialists}: ${specialties.map((s) => resultSpecialtyLabel(l, s)).join(', ')}.${also == null ? '' : ' ${l.resultUIAlsoSpecialists(also)}'} ${l.resultUIPrimaryCareHelp}',
                      style: TextStyle(fontSize: 13, color: p.secondary),
                    ),
                    if (!widget.readOnly)
                      TextButton(
                        onPressed: actions == null
                            ? null
                            : () => actions.findDoctors(specialties),
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(0, 28),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(l.resultUIFindNearby),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      );
    },
  );
  Widget _header(
    BuildContext context,
    String text, {
    TextAlign align = TextAlign.left,
  }) => Text(
    text,
    textAlign: align,
    style: TextStyle(
      fontSize: 11,
      color: OrangePalette.of(context).muted,
      fontWeight: FontWeight.w700,
    ),
  );
  Widget _wideHeader(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Row(
      children: [
        Expanded(flex: 3, child: _header(context, l.resultUIChooseResult)),
        const SizedBox(width: 12),
        Expanded(flex: 2, child: _header(context, l.resultUILatest)),
        const SizedBox(width: 12),
        Expanded(
          flex: 3,
          child: Row(
            children: [
              Expanded(child: _header(context, l.resultUIShowReference)),
              IconButton(
                tooltip: l.resultUIReferenceHelp,
                onPressed: () => showReferenceSheet(
                  context,
                  l.resultUIReferenceHelp,
                  Text(l.resultUIReferenceBody),
                ),
                style: IconButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(24, 24),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                icon: const Icon(Icons.help_outline, size: 16),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(flex: 2, child: _header(context, l.resultUIPrevious)),
        const SizedBox(width: 28),
      ],
    );
  }

  Widget _name(BuildContext context, DemoResult r) => Text.rich(
    TextSpan(
      children: [
        TextSpan(
          text: r.name,
          style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
        ),
        if (r.unit.isNotEmpty && r.unit != '—')
          TextSpan(
            text: ' ${r.unit}',
            style: TextStyle(
              fontSize: 12,
              color: OrangePalette.of(context).muted,
            ),
          ),
      ],
    ),
  );
  Widget _current(BuildContext context, DemoResult r, {bool compact = false}) {
    final p = OrangePalette.of(context),
        l = AppLocalizations.of(context),
        color = r.status == 'high'
            ? p.red
            : r.status == 'low'
            ? p.blue
            : p.green;
    return Column(
      crossAxisAlignment: compact
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Wrap(
          alignment: compact ? WrapAlignment.end : WrapAlignment.start,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 4,
          runSpacing: 2,
          children: [
            Text(
              r.current?.raw ?? '—',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
            if (r.current != null)
              StatusPill(
                label: r.status == 'high'
                    ? l.resultUIHighShort
                    : r.status == 'low'
                    ? l.resultUILowShort
                    : l.inRange,
                color: color,
                background: r.status == 'high'
                    ? p.redSoft
                    : r.status == 'low'
                    ? p.blueSoft
                    : p.greenSoft,
              ),
          ],
        ),
        Text(
          r.current?.date ?? '—',
          textAlign: compact ? TextAlign.right : TextAlign.left,
          style: TextStyle(fontSize: 11.5, color: p.muted),
        ),
      ],
    );
  }

  Widget _previous(BuildContext context, DemoResult r) {
    final p = OrangePalette.of(context),
        delta = demoResultDelta(r.current, r.previous);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${r.previous?.raw ?? '—'}${delta == null ? '' : ' · $delta'}',
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: p.secondary,
          ),
        ),
        if (r.previous != null)
          Text(
            '${r.previous!.date} · ${widget.catalog.labs[r.previous!.visit]}',
            style: TextStyle(fontSize: 11, color: p.muted),
          ),
      ],
    );
  }

  Widget _chevron(BuildContext context, DemoResult r) => Icon(
    model.expanded(r.id) ? Icons.expand_more : Icons.chevron_right,
    size: 16,
    color: OrangePalette.of(context).muted,
  );
  Widget _wideRow(BuildContext context, DemoResult r) => Row(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      Expanded(flex: 3, child: _name(context, r)),
      const SizedBox(width: 12),
      Expanded(flex: 2, child: _current(context, r)),
      const SizedBox(width: 12),
      Expanded(flex: 3, child: ResultReferenceScale(result: r)),
      const SizedBox(width: 12),
      Expanded(flex: 2, child: _previous(context, r)),
      const SizedBox(width: 12),
      _chevron(context, r),
    ],
  );
  Widget _compactRow(BuildContext context, DemoResult r) => LayoutBuilder(
    builder: (context, c) {
      final large = MediaQuery.textScalerOf(context).scale(12) > 18;
      if (c.maxWidth < 200 || (large && c.maxWidth < 360)) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _name(context, r),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(child: _current(context, r)),
                const SizedBox(width: 12),
                _chevron(context, r),
              ],
            ),
          ],
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(child: _name(context, r)),
          const SizedBox(width: 12),
          SizedBox(width: 112, child: _current(context, r, compact: true)),
          const SizedBox(width: 12),
          _chevron(context, r),
        ],
      );
    },
  );
}
