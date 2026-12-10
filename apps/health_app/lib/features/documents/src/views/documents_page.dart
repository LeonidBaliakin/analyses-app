import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../presentation/demo_catalog.dart';
import '../../../../presentation/reference_widgets.dart';
import '../../../results/results.dart';
import '../../../capture/capture.dart'
    show VisitReasonPicker, visitReasonLabel, UploadContextRepository;
import '../view_models/visit_list_view_model.dart';

class DocumentsPage extends StatefulWidget {
  const DocumentsPage({
    required this.catalog,
    required this.onAdd,
    this.onAddEvent,
    this.onDiary,
    this.contextRepository,
    this.contextProfileId = 'synthetic-preview',
    this.showDemoNotice = true,
    super.key,
  });
  final DemoCatalog catalog;
  final VoidCallback onAdd;
  final VoidCallback? onAddEvent, onDiary;
  final UploadContextRepository? contextRepository;
  final String contextProfileId;
  final bool showDemoNotice;
  @override
  State<DocumentsPage> createState() => _DocumentsPageState();
}

class _DocumentsPageState extends State<DocumentsPage> {
  late final model = VisitListViewModel(
    widget.catalog.uploads,
    repository: widget.contextRepository,
    profileId: widget.contextProfileId,
  );
  @override
  void initState() {
    super.initState();
    model.load();
  }

  @override
  void dispose() {
    model.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context), p = OrangePalette.of(context);
    return ListenableBuilder(
      listenable: model,
      builder: (context, _) => ReferencePage(
        showDemoNotice: widget.showDemoNotice,
        topPadding: 4,
        children: [
          VisitHistoryActions(
            onAdd: widget.onAdd,
            onAddEvent: widget.onAddEvent,
            onDiary: widget.onDiary,
          ),
          PaperCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 1),
                SectionHeading(l.visitHistory),
                const SizedBox(height: 9),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      l.visitReason,
                      style: TextStyle(fontSize: 12, color: p.secondary),
                    ),
                    for (final reason in <String?>[null, ...model.usedReasons])
                      OptionChip(
                        label: Text(
                          reason == null
                              ? l.allOption
                              : '${visitReasonLabel(l, reason)} ${model.reasons.where((r) => r == reason).length}',
                          style: const TextStyle(fontSize: 12.5),
                        ),
                        selected: model.filter == reason,
                        onSelected: (_) => model.selectFilter(reason),
                      ),
                  ],
                ),
                if (model.loading) const LinearProgressIndicator(),
                if (model.saveFailed)
                  Text(
                    l.uploadContextSaveFailed,
                    style: TextStyle(color: p.red, fontSize: 12),
                  ),
                if (model.repository == null)
                  Text(
                    l.visitReasonPreviewOnly,
                    style: TextStyle(color: p.muted, fontSize: 11),
                  ),
                const SizedBox(height: 7),
                LayoutBuilder(
                  builder: (context, constraints) =>
                      _visits(context, constraints.maxWidth),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _visits(BuildContext context, double width) {
    final l = AppLocalizations.of(context), p = OrangePalette.of(context);
    final wide = MediaQuery.sizeOf(context).width > 760;
    final scale = MediaQuery.textScalerOf(context).scale(12) / 12;
    final stacked = width < 300 * scale;
    final narrowTable = !wide && scale <= 14 / 12;

    Widget text(String value, {Color? color}) => Text(
      value,
      style: TextStyle(
        fontSize: 11.5,
        color: color ?? p.ink,
        fontWeight: FontWeight.w500,
      ),
    );

    Widget date(int i) => text(widget.catalog.uploads[i][0].substring(0, 8));

    Widget reason(int i) {
      final value = model.reasons[i];
      return InkWell(
        key: Key('visit-reason-$i'),
        onTap: () => _reason(context, i),
        borderRadius: BorderRadius.circular(7),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: value.isEmpty
              ? Text(
                  l.reasonAdd,
                  style: TextStyle(
                    color: p.secondary,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                )
              : StatusPill(
                  label: value == 'doctor'
                      ? l.reasonDoctorShort
                      : visitReasonLabel(l, value),
                  color: Color.lerp(OrangePalette.orange, p.ink, .4)!,
                  background: p.orangeSoft,
                ),
        ),
      );
    }

    Widget laboratory(int i) => TextButton(
      key: ValueKey('example-lab-visit-$i'),
      onPressed: () => showVisitReport(
        context,
        widget.catalog,
        widget.catalog.dates.length - 1 - i,
      ),
      style: TextButton.styleFrom(
        alignment: AlignmentDirectional.centerStart,
        padding: EdgeInsets.zero,
        minimumSize: const Size(0, 40),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Ink(
        decoration: BoxDecoration(
          color: p.accentSoft,
          borderRadius: BorderRadius.circular(6),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
        child: Text(
          widget.catalog.uploads[i][1],
          style: TextStyle(
            color: Color.lerp(p.accent, p.ink, .30),
            fontSize: 11,
            fontWeight: FontWeight.w700,
            decoration: TextDecoration.underline,
          ),
        ),
      ),
    );

    Widget verified() =>
        StatusPill(label: l.verified, color: p.green, background: p.greenSoft);

    if (stacked) {
      // Keep the lab, reason and status legible when a table column would
      // split individual words at large text sizes.
      return Column(
        key: const Key('demo-visits-stacked'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final i in model.visible) ...[
            Divider(height: 14, color: p.line),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 4,
              children: [date(i), verified()],
            ),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              children: [laboratory(i), reason(i)],
            ),
          ],
        ],
      );
    }

    Widget cell(Widget child) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 5),
      child: Align(alignment: AlignmentDirectional.centerStart, child: child),
    );

    return Table(
      columnWidths: {
        0: FlexColumnWidth(narrowTable ? 2.05 : 1.2),
        1: FlexColumnWidth(narrowTable ? 1.2 : 1.5),
        if (wide) 2: const FlexColumnWidth(1.1),
        wide ? 3 : 2: FlexColumnWidth(narrowTable ? .85 : 1.2),
      },
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      border: TableBorder(horizontalInside: BorderSide(color: p.line)),
      children: [
        TableRow(
          children: [
            for (final title in [
              l.dateLabel,
              l.labShort,
              if (wide) l.fileLabel,
              l.statusLabel,
            ])
              cell(text(title, color: p.muted)),
          ],
        ),
        for (final i in model.visible)
          TableRow(
            children: [
              cell(
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [date(i), reason(i)],
                ),
              ),
              cell(laboratory(i)),
              if (wide) cell(text(widget.catalog.uploads[i][2])),
              cell(verified()),
            ],
          ),
      ],
    );
  }

  void _reason(BuildContext context, int index) {
    final l = AppLocalizations.of(context);
    showReferenceSheet(
      context,
      l.visitReason,
      ListenableBuilder(
        listenable: model,
        builder: (context, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.visitReasonExplanation),
            const SizedBox(height: 12),
            VisitReasonPicker(
              value: model.reasons[index],
              customReasons: model.customReasons,
              onSelected: (value) => model.setReason(index, value),
              onAdd: (value) async {
                final ok = await model.addReason(value);
                if (ok) await model.setReason(index, value.trim());
                return ok;
              },
            ),
            if (model.saveFailed)
              Text(
                l.uploadContextSaveFailed,
                style: TextStyle(color: OrangePalette.of(context).red),
              ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                TextButton(
                  onPressed: () => model.setReason(index, ''),
                  child: Text(l.visitReasonClear),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l.localSave),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

void showVisitReport(BuildContext context, DemoCatalog catalog, int visit) {
  final l = AppLocalizations.of(context);
  showReferenceSheet(
    context,
    '${catalog.dates[visit]} · ${catalog.labs[visit]}',
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.demoTitle, style: const TextStyle(fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        for (final result in catalog.results.where(
          (r) => r.points.any((p) => p.visit == visit),
        ))
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(result.name, style: const TextStyle(fontSize: 12)),
            trailing: Text(
              '${result.points.firstWhere((p) => p.visit == visit).raw} ${result.unit}',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
            ),
            onTap: () => showResultDetails(context, catalog, result),
          ),
      ],
    ),
  );
}
