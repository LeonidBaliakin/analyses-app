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
import 'src/upload_context_view_model.dart';
export 'src/diary_view.dart' show showMeasurementDiary, DiaryTrendsBuilder;
export 'src/diary_entries.dart';
export 'src/event_capture_view.dart' show showEventCapture;

import 'package:design_system/design_system.dart';
import 'package:document_domain/document_domain.dart' show OriginalFailure;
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
  final _attachmentFailures = <SelectedAttachment, String>{};

  Future<void> _context(
    BuildContext context,
    List<SelectedAttachment> attachments,
  ) async {
    final scope = UploadContextScope.maybeOf(context);
    if (scope == null || _opening || attachments.isEmpty) return;
    final prepare = scope.beginSelection();
    final sources = attachments.map(model.attachmentSource).toList();
    setState(() => _opening = true);
    UploadContextViewModel? firstDraft;
    for (final (index, attachment) in attachments.indexed) {
      try {
        final draft = await prepare(attachment, sources[index]);
        if (draft == null || draft.saveFailed) {
          _attachmentFailures[attachment] = 'failed';
        } else {
          _attachmentFailures.remove(attachment);
        }
        if (firstDraft == null) {
          firstDraft = draft;
        } else {
          draft?.dispose();
        }
      } on OriginalFailure catch (failure) {
        _attachmentFailures[attachment] = failure.code;
      } catch (_) {
        _attachmentFailures[attachment] = 'failed';
      }
    }
    if (!context.mounted) {
      firstDraft?.dispose();
      return;
    }
    setState(() => _opening = false);
    if (firstDraft case final draft?) {
      await showUploadContext(context, model: draft);
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: model,
    builder: (context, _) => _buildOptions(context),
  );

  Widget _buildOptions(BuildContext context) {
    final l = AppLocalizations.of(context), p = OrangePalette.of(context);
    final hasUploadContext = UploadContextScope.maybeOf(context) != null;
    final iconColor = Theme.of(context).brightness == Brightness.dark
        ? Colors.white
        : const Color(0xFFA9400B);
    Widget option(
      IconData icon,
      String title,
      String description,
      VoidCallback? action,
    ) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 61),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          alignment: Alignment.centerLeft,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(11),
          ),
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
              child: Icon(icon, color: iconColor, size: 22),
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
            Icon(Icons.chevron_right, color: iconColor, size: 17),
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
            Icons.folder_outlined,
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
                    final selected = await model.pick(attachment.$4);
                    if (context.mounted) await _context(context, selected);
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
        if (model.isBusy || _opening)
          LinearProgressIndicator(semanticsLabel: l.deviceAccessBusy),
        AttachmentSelectionStatus(
          model: model,
          showSessionNotice: !hasUploadContext,
        ),
        if (hasUploadContext)
          for (final attachment in model.attachments)
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.edit_note),
              title: Text(l.uploadContextResume),
              subtitle: Text(switch (_attachmentFailures[attachment]) {
                null => attachment.name,
                'unsupported' =>
                  '${attachment.name}\n${l.originalsUnsupported}',
                'too_large' => '${attachment.name}\n${l.originalsTooLarge}',
                'integrity' =>
                  '${attachment.name}\n${l.originalsIntegrityError}',
                _ => '${attachment.name}\n${l.uploadContextOpenFailed}',
              }),
              enabled:
                  !model.isBusy &&
                  !_opening &&
                  _attachmentFailures[attachment] != 'unsupported',
              onTap: () => _context(context, [attachment]),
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
