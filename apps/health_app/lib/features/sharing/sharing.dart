import 'package:design_system/design_system.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../presentation/demo_catalog.dart';
import '../../presentation/reference_labels.dart';
import '../../presentation/reference_widgets.dart';
import 'src/sharing_view_model.dart';
import 'src/qr_view.dart';
import 'src/shared_preview.dart';
import '../history/history.dart';
import '../../presentation/calendar_input.dart';
export 'src/sharing_view_model.dart';
export 'src/access_models.dart';
export 'src/access_list.dart';
export 'src/shared_preview.dart';

class SharingPage extends StatefulWidget {
  const SharingPage({
    required this.catalog,
    this.onOpenSettings,
    this.model,
    this.history,
    this.snapshot,
    this.exportPdf,
    super.key,
  });
  final DemoCatalog catalog;
  final SharingViewModel? model;
  final HistoryData Function(BuildContext)? history;
  final HistoryPrintSnapshot? snapshot;
  final HistoryPdfExporter? exportPdf;
  final VoidCallback? onOpenSettings;
  @override
  State<SharingPage> createState() => _SharingPageState();
}

class _SharingPageState extends State<SharingPage> {
  late final model = widget.model ?? SharingViewModel();
  late final start = TextEditingController(text: model.from),
      end = TextEditingController(text: model.to);
  @override
  void dispose() {
    if (widget.model == null) model.dispose();
    start.dispose();
    end.dispose();
    super.dispose();
  }

  Future<void> _copyLink(BuildContext context, String link) async {
    final l = AppLocalizations.of(context);
    var status = l.linkCopied;
    try {
      await Clipboard.setData(ClipboardData(text: link));
    } catch (_) {
      status = l.copyFailed;
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(status)));
    }
  }

  Future<void> _openExample(BuildContext context, String link) async {
    try {
      if (await launchUrl(
        Uri.parse(link),
        mode: LaunchMode.externalApplication,
      )) {
        return;
      }
    } catch (_) {
      // A platform without a browser can still copy the sample address.
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).shareOpenFailed)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context), p = OrangePalette.of(context);
    return ListenableBuilder(
      listenable: model,
      builder: (context, _) => ReferencePage(
        children: [
          PaperCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionHeading(l.sharingTitle),
                const SizedBox(height: 3),
                Text(
                  l.sharingIntro,
                  style: TextStyle(
                    color: p.secondary,
                    fontSize: 13,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 12),
                SpotlightAnchor(
                  id: 'share-access',
                  child: Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: p.paper,
                      border: Border.all(color: p.line),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: LayoutBuilder(
                      builder: (context, c) {
                        const link =
                            'https://leonidbaliakin.github.io/analyses-app/?demo=1&report=1';
                        final qr = DemoShareQr(
                          link: link,
                          label: l.shareExample,
                          size: c.maxWidth < 160
                              ? c.maxWidth
                              : c.maxWidth < 360
                              ? c.maxWidth * .42
                              : 144,
                        );
                        final text = Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            TextButton(
                              key: const Key('sharing-open-example'),
                              onPressed: () => _openExample(context, link),
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: const Size(0, 40),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: Text(
                                l.shareOpenExample,
                                style: const TextStyle(
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                            Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              children: [
                                Builder(
                                  builder: (buttonContext) => FilledButton.icon(
                                    onPressed: () async {
                                      try {
                                        final box =
                                            buttonContext.findRenderObject()
                                                as RenderBox;
                                        final result = await SharePlus.instance
                                            .share(
                                              ShareParams(
                                                uri: Uri.parse(link),
                                                title: l.shareExample,
                                                sharePositionOrigin:
                                                    box.localToGlobal(
                                                      Offset.zero,
                                                    ) &
                                                    box.size,
                                                mailToFallbackEnabled: false,
                                              ),
                                            );
                                        if (result.status !=
                                            ShareResultStatus.unavailable) {
                                          return;
                                        }
                                      } catch (_) {
                                        // Clipboard covers unsupported share surfaces.
                                      }
                                      if (buttonContext.mounted) {
                                        await _copyLink(buttonContext, link);
                                      }
                                    },
                                    icon: const Icon(
                                      Icons.send_outlined,
                                      size: 16,
                                    ),
                                    label: Text(
                                      l.shareSend,
                                      semanticsLabel: l.shareSendLink,
                                    ),
                                  ),
                                ),
                                OutlinedButton(
                                  onPressed: () => _copyLink(context, link),
                                  child: Text(l.copyLink),
                                ),
                              ],
                            ),
                          ],
                        );
                        return c.maxWidth < 270 ||
                                MediaQuery.textScalerOf(context).scale(12) > 18
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  qr,
                                  const SizedBox(height: 12),
                                  text,
                                ],
                              )
                            : Row(
                                children: [
                                  qr,
                                  const SizedBox(width: 12),
                                  Expanded(child: text),
                                ],
                              );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 13),
                Text(
                  l.accessDuration,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (var i = 0; i < 3; i++)
                      OptionChip(
                        softSelection: true,
                        label: Text(
                          [l.durationDay, l.durationWeek, l.durationMonth][i],
                        ),
                        selected: model.duration == i,
                        onSelected: (_) => model.selectDuration(i),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                QuietFold(
                  key: const PageStorageKey('share-options'),

                  title: Text(l.sharingOptions),
                  children: [
                    AppSelect<int>(
                      label: l.analysisPeriod,
                      value: model.period,
                      options: [
                        for (var i = 0; i < 4; i++)
                          AppSelectOption(
                            value: i,
                            label: [
                              l.historyAll,
                              l.history30Days,
                              l.history180Days,
                              l.historyCustom,
                            ][i],
                          ),
                      ],
                      onChanged: model.selectPeriod,
                    ),
                    if (model.period == 3)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: LayoutBuilder(
                          builder: (context, c) {
                            final width =
                                c.maxWidth < 440 ||
                                    MediaQuery.textScalerOf(context).scale(12) >
                                        18
                                ? c.maxWidth
                                : (c.maxWidth - 12) / 2;
                            Widget field(
                              TextEditingController controller,
                              String label,
                              ValueChanged<String> change,
                            ) => SizedBox(
                              width: width,
                              child: TextField(
                                controller: controller,
                                onChanged: change,
                                decoration: InputDecoration(
                                  labelText: label,
                                  hintText: 'YYYY-MM-DD',
                                  suffixIcon: IconButton(
                                    tooltip: l.chooseDate,
                                    icon: const Icon(
                                      Icons.calendar_today_outlined,
                                      size: 16,
                                    ),
                                    onPressed: () async {
                                      final value = await pickCalendarDate(
                                        context,
                                        controller.text,
                                      );
                                      if (value != null) {
                                        controller.text = value;
                                        change(value);
                                      }
                                    },
                                  ),
                                ),
                              ),
                            );
                            return Wrap(
                              spacing: 12,
                              runSpacing: 12,
                              children: [
                                field(start, l.reportFrom, model.setFrom),
                                field(end, l.reportTo, model.setTo),
                              ],
                            );
                          },
                        ),
                      ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Wrap(
                        spacing: 8,
                        children: [
                          for (var i = 0; i < 3; i++)
                            OptionChip(
                              softSelection: true,
                              label: Text(
                                [
                                  l.allResults,
                                  l.onlyOutsideRange,
                                  l.selectedBlocks,
                                ][i],
                              ),
                              selected: model.scope == i,
                              onSelected: (_) => model.selectScope(i),
                            ),
                        ],
                      ),
                    ),
                    if (model.scope == 2)
                      for (var i = 0; i < widget.catalog.systems.length; i++)
                        CheckboxListTile(
                          title: Text(systemTitle(context, i)),
                          value: model.groups.contains(i),
                          onChanged: (_) => model.selectGroup(i),
                        ),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l.includeEvents),
                      value: model.events,
                      onChanged: (value) => model.includeEvents(value ?? false),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (!model.validPeriod)
                  Text(l.localDateInvalid, style: TextStyle(color: p.red)),
                if (widget.snapshot != null || widget.history != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: OutlinedButton.icon(
                      key: const Key('sharing-preview'),
                      onPressed: !model.validPeriod
                          ? null
                          : () {
                              final snapshot = widget.snapshot;
                              final source = snapshot == null
                                  ? widget.history!(context)
                                  : HistoryData(
                                      rows: snapshot.rows,
                                      events: snapshot.events,
                                      isDemo: snapshot.isDemo,
                                    );
                              final data = model.preview(source);
                              final period =
                                  snapshot != null && model.period == 0
                                  ? snapshot.period
                                  : model.previewPeriod(source);
                              Navigator.of(context, rootNavigator: true).push(
                                MaterialPageRoute<void>(
                                  builder: (context) => ReadOnlySharedPage(
                                    data: data,
                                    period: period,
                                    today: model.today,
                                    subject: l.accessPreviewTitle,
                                    exportPdf: widget.exportPdf,
                                  ),
                                ),
                              );
                            },
                      icon: const Icon(Icons.visibility_outlined, size: 18),
                      label: Text(l.accessPreviewTitle),
                    ),
                  ),
                Text(
                  l.sharePublicSampleNote,
                  style: TextStyle(fontSize: 12, color: p.secondary),
                ),
              ],
            ),
          ),
          if (widget.onOpenSettings != null)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: widget.onOpenSettings,
                child: Text(
                  l.manageSharing,
                  style: const TextStyle(decoration: TextDecoration.underline),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
