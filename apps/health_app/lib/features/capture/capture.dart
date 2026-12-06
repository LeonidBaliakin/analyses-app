export 'src/event_record_form.dart';
export 'src/upload_context_view.dart';
export 'src/upload_context_view_model.dart';
export 'src/visit_reason_picker.dart';

export 'package:document_processing/document_processing.dart'
    show
        UploadContextDraft,
        UploadContextField,
        UploadContextRepository,
        confirmedUploadContextRecords;

import 'src/upload_context_view.dart';
export 'src/diary_view.dart' show showMeasurementDiary, DiaryTrendsBuilder;
export 'src/diary_entries.dart';
export 'src/event_capture_view.dart' show showEventCapture;

import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../presentation/reference_widgets.dart';
import '../device_access/device_access.dart';

Future<void> showAddAnalysis(
  BuildContext context, {
  VoidCallback? onManualEntry,
  bool showOtherRecords = true,
  VoidCallback? onAddEvent,
  VoidCallback? onDiary,
}) {
  final model = DeviceAccessScope.of(context);
  return showReferenceSheet(
    context,
    AppLocalizations.of(context).addAnalysis,
    _CaptureOptions(
      model: model,
      onManualEntry: onManualEntry,
      showOtherRecords: showOtherRecords,
      onAddEvent: onAddEvent,
      onDiary: onDiary,
    ),
    maxWidth: 480,
  );
}

class _CaptureOptions extends StatefulWidget {
  const _CaptureOptions({
    required this.model,
    this.onManualEntry,
    required this.showOtherRecords,
    this.onAddEvent,
    this.onDiary,
  });
  final DeviceAccessViewModel model;
  final VoidCallback? onManualEntry;
  final bool showOtherRecords;
  final VoidCallback? onAddEvent, onDiary;

  @override
  State<_CaptureOptions> createState() => _CaptureOptionsState();
}

class _CaptureOptionsState extends State<_CaptureOptions> {
  DeviceAccessViewModel get model => widget.model;
  VoidCallback? get onManualEntry => widget.onManualEntry;
  bool get showOtherRecords => widget.showOtherRecords;
  VoidCallback? get onAddEvent => widget.onAddEvent;
  VoidCallback? get onDiary => widget.onDiary;
  bool _opening = false;
  Future<void> _context(
    BuildContext context,
    SelectedAttachment attachment,
  ) async {
    final scope = UploadContextScope.maybeOf(context);
    if (scope == null || _opening) return;
    setState(() => _opening = true);
    try {
      final draft = await scope.create(
        attachment,
        model.attachmentSource(attachment),
      );
      if (draft != null) {
        if (context.mounted) {
          await showUploadContext(context, model: draft);
        } else {
          draft.dispose();
        }
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).uploadContextOpenFailed),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: model,
    builder: (context, _) => _buildOptions(context),
  );

  Widget _buildOptions(BuildContext context) {
    final l = AppLocalizations.of(context), p = OrangePalette.of(context);
    Widget option(
      IconData icon,
      String title,
      String description,
      VoidCallback? action,
    ) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 61),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          alignment: Alignment.centerLeft,
        ),
        onPressed: action,
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: p.orangeSoft,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: p.ink, size: 18),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: p.secondary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, size: 18),
          ],
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final attachment in [
          (
            Icons.photo_camera_outlined,
            l.addPhotoTitle,
            l.photoAdvice,
            AttachmentSource.camera,
          ),
          (
            Icons.photo_library_outlined,
            l.addGalleryTitle,
            l.addGalleryHint,
            AttachmentSource.gallery,
          ),
          (
            Icons.description_outlined,
            l.filePdf,
            l.addFilesHint,
            AttachmentSource.files,
          ),
        ])
          option(
            attachment.$1,
            attachment.$2,
            attachment.$3,
            model.isBusy ||
                    _opening ||
                    (attachment.$4 == AttachmentSource.camera &&
                        !model.supportsCamera)
                ? null
                : () async {
                    final count = model.attachments.length;
                    await model.pick(attachment.$4);
                    if (!context.mounted || model.attachments.length <= count) {
                      return;
                    }
                    await _context(context, model.attachments.last);
                  },
          ),
        if (onManualEntry != null)
          option(
            Icons.edit_outlined,
            l.addManually,
            l.labVisitManualHint,
            model.isBusy || _opening
                ? null
                : () {
                    Navigator.of(context).pop();
                    onManualEntry!();
                  },
          ),
        if (!model.supportsCamera)
          Text(l.cameraUnavailable, style: TextStyle(color: p.secondary)),
        if (model.isBusy)
          LinearProgressIndicator(semanticsLabel: l.deviceAccessBusy),
        AttachmentSelectionStatus(model: model),
        if (UploadContextScope.maybeOf(context) != null)
          for (final attachment in model.attachments)
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.edit_note),
              title: Text(l.uploadContextResume),
              subtitle: Text(
                attachment.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              enabled: !model.isBusy && !_opening,
              onTap: () => _context(context, attachment),
            ),
        option(
          Icons.mail_outline,
          l.homeEmailImport,
          l.homeEmailImportHint,
          _opening || model.isBusy ? null : () => _email(context),
        ),
        Text(
          l.uploadReviewHint,
          style: TextStyle(color: p.secondary, fontSize: 12),
        ),
        if (showOtherRecords) ...[
          const Divider(),
          const SizedBox(height: 9),
          Text(
            l.otherRecords,
            style: TextStyle(fontSize: 12, color: p.secondary),
          ),
          const SizedBox(height: 7),
          RecordActions(onAddEvent: onAddEvent, onDiary: onDiary),
        ],
      ],
    );
  }

  Future<void> _email(BuildContext context) async {
    const address = 'a.ivanov@in.orange-health.ru';
    final l = AppLocalizations.of(context);
    try {
      await Clipboard.setData(const ClipboardData(text: address));
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l.homeEmailCopied)));
      }
      return;
    } catch (_) {
      // The fallback lets users select the demo address.
    }
    if (!context.mounted) return;
    return showReferenceSheet(
      context,
      l.homeEmailImport,
      Builder(
        builder: (context) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.homeEmailImportHint),
            const SizedBox(height: 8),
            Row(
              children: [
                const Expanded(child: SelectableText(address)),
                IconButton(
                  tooltip: l.copyAddress,
                  icon: const Icon(Icons.copy),
                  onPressed: () async {
                    var message = l.addressCopied;
                    try {
                      await Clipboard.setData(
                        const ClipboardData(text: address),
                      );
                    } on Exception {
                      message = l.copyFailed;
                    }
                    if (context.mounted) {
                      ScaffoldMessenger.of(context)
                          .showSnackBar(SnackBar(content: Text(message)));
                    }
                  },
                ),
              ],
            ),
            Text(l.demoEmail),
          ],
        ),
      ),
      plainHeader: true,
    );
  }
}

// Public feature entry; views depend only on domain snapshots and commands.
