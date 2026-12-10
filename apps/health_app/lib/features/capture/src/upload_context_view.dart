import 'package:design_system/design_system.dart';
import 'package:document_processing/document_processing.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../../presentation/calendar_input.dart';
import '../../../presentation/reference_widgets.dart';
import '../../../platform/device_access.dart';
import 'upload_context_view_model.dart';
import 'visit_reason_picker.dart';

typedef PrepareUploadContext = Future<UploadContextViewModel?> Function(
  SelectedAttachment,
  AttachmentSource,
);

/// The composition root supplies persistence and medical confirmation commands.
class UploadContextScope extends InheritedWidget {
  const UploadContextScope({
    required this.beginSelection,
    this.openOriginal,
    this.reviewOriginal,
    required super.child,
    super.key,
  });
  final PrepareUploadContext Function() beginSelection;
  final Future<void> Function(BuildContext, String)? openOriginal;
  final Future<void> Function(BuildContext, String)? reviewOriginal;
  static UploadContextScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<UploadContextScope>();
  @override
  bool updateShouldNotify(UploadContextScope old) =>
      beginSelection != old.beginSelection ||
      openOriginal != old.openOriginal ||
      reviewOriginal != old.reviewOriginal;
}

Future<void> showUploadContext(
  BuildContext context, {
  required UploadContextViewModel model,
  bool disposeOnClose = true,
}) async {
  await model.load();
  if (!context.mounted) {
    if (disposeOnClose) model.dispose();
    return;
  }
  final scope = model.isDemo ? null : UploadContextScope.maybeOf(context);
  try {
    await showReferenceSheet(
      context,
      AppLocalizations.of(context).uploadContextTitle,
      UploadContextForm(
        model: model,
        openOriginal: scope?.openOriginal,
        reviewOriginal: scope?.reviewOriginal,
      ),
      beforeClose: () async {
        if (model.confirming || model.loading) return false;
        return model.draft.confirmed || await model.saveDraft();
      },
    );
  } finally {
    if (disposeOnClose) model.dispose();
  }
}

class UploadContextForm extends StatefulWidget {
  const UploadContextForm({
    required this.model,
    this.openOriginal,
    this.reviewOriginal,
    super.key,
  });
  final UploadContextViewModel model;
  final Future<void> Function(BuildContext, String)? openOriginal;
  final Future<void> Function(BuildContext, String)? reviewOriginal;
  @override
  State<UploadContextForm> createState() => _UploadContextFormState();
}

class _UploadContextFormState extends State<UploadContextForm> {
  final _fields = <UploadContextField, TextEditingController>{};
  bool _newMedication = false;
  @override
  void dispose() {
    for (final c in _fields.values) {
      c.dispose();
    }
    super.dispose();
  }

  Widget _input(
    BuildContext context,
    UploadContextField f,
    String label, {
    bool date = false,
    bool multiline = false,
  }) {
    final m = widget.model,
        c = _fields.putIfAbsent(
          f,
          () => TextEditingController(text: m.draft[f]),
        );
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        key: ValueKey('upload-context-${f.name}'),
        controller: c,
        enabled: !m.confirming && !m.draft.confirmed,
        maxLines: multiline ? 3 : 1,
        onChanged: (v) => m.set(f, v),
        decoration: InputDecoration(
          labelText: label,
          hintText: date ? 'YYYY-MM-DD' : null,
          suffixIcon: date
              ? IconButton(
                  tooltip: AppLocalizations.of(context).chooseDate,
                  onPressed: m.confirming || m.draft.confirmed
                      ? null
                      : () async {
                          final v = await pickCalendarDate(context, c.text);
                          if (v != null) {
                            c.text = v;
                            m.set(f, v);
                          }
                        },
                  icon: const Icon(Icons.calendar_today_outlined, size: 18),
                )
              : null,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.model,
    builder: (context, _) {
      final m = widget.model,
          d = m.draft,
          l = AppLocalizations.of(context),
          p = OrangePalette.of(context),
          enabled = !m.confirming && !d.confirmed;
      Widget heading(String text) => Padding(
        padding: const EdgeInsets.only(top: 12, bottom: 8),
        child: Text(
          text,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
        ),
      );
      Widget choice(UploadContextField field, List<(String, String)> options) =>
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final o in options)
                OptionChip(
                  label: Text(o.$2),
                  selected: d[field] == o.$1,
                  onSelected: (_) {
                    if (enabled) m.set(field, o.$1);
                  },
                ),
            ],
          );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            m.isDemo ? l.uploadContextDemo : l.uploadContextIntro,
            style: TextStyle(fontSize: 12, color: p.muted),
          ),
          if (m.loading) const LinearProgressIndicator(),
          if (widget.openOriginal != null || widget.reviewOriginal != null)
            Wrap(
              spacing: 8,
              children: [
                if (widget.openOriginal case final open?)
                  OutlinedButton(
                    onPressed: m.loading || m.confirming
                        ? null
                        : () => open(context, d.selectionId),
                    child: Text(l.originalsPreview),
                  ),
                if (widget.reviewOriginal case final review?)
                  OutlinedButton(
                    onPressed: m.loading || m.confirming
                        ? null
                        : () => review(context, d.selectionId),
                    child: Text(l.uploadNeedsReview),
                  ),
              ],
            ),
          _input(
            context,
            UploadContextField.sampleDate,
            l.uploadContextSampleDate,
            date: true,
          ),
          heading(l.visitReason),
          VisitReasonPicker(
            value: d[UploadContextField.reason],
            customReasons: m.customReasons,
            onSelected: (v) => m.set(UploadContextField.reason, v),
            onAdd: m.addReason,
            enabled: enabled,
          ),
          heading(l.uploadContextRecentIllness),
          choice(UploadContextField.hadIllness, [
            ('no', l.profileNo),
            ('yes', l.uploadContextYes),
          ]),
          if (d[UploadContextField.hadIllness] == 'yes') ...[
            _input(
              context,
              UploadContextField.illnessName,
              l.uploadContextIllnessName,
            ),
            _input(
              context,
              UploadContextField.illnessStart,
              l.profileFrom,
              date: true,
            ),
            _input(
              context,
              UploadContextField.illnessEnd,
              l.profileTo,
              date: true,
            ),
            _input(
              context,
              UploadContextField.illnessTemperature,
              l.profileTemperature,
            ),
            _input(
              context,
              UploadContextField.illnessAntibiotics,
              l.uploadContextAntibiotics,
            ),
          ],
          heading(l.uploadContextCurrentMedicines),
          if (m.courses.isEmpty)
            Text(
              l.chartNoMedicines,
              style: TextStyle(fontSize: 12, color: p.muted),
            ),
          for (final c in m.courses)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(c.name),
              subtitle: Text('${c.start} · ${c.end ?? l.profileNotStated}'),
              value: d.selectedMedicationIds.contains(c.id),
              onChanged: enabled ? (v) => m.selectMedication(c.id, v!) : null,
            ),
          Text(
            l.uploadContextMedicineHint,
            style: TextStyle(fontSize: 12, color: p.muted),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: enabled
                  ? () => setState(() => _newMedication = !_newMedication)
                  : null,
              child: Text(l.uploadContextNewMedicine),
            ),
          ),
          if (_newMedication ||
              d[UploadContextField.newMedicationName].isNotEmpty) ...[
            _input(
              context,
              UploadContextField.newMedicationName,
              l.profileMedicines,
            ),
            _input(
              context,
              UploadContextField.newMedicationDosage,
              l.localDosage,
            ),
            _input(
              context,
              UploadContextField.newMedicationStart,
              l.profileFrom,
              date: true,
            ),
            choice(UploadContextField.newMedicationMode, [
              ('course', l.medicationCourse),
              ('ongoing', l.medicationConstant),
            ]),
            if (d[UploadContextField.newMedicationMode] != 'ongoing')
              _input(
                context,
                UploadContextField.newMedicationEnd,
                l.profileTo,
                date: true,
              ),
            heading(l.medicationExperience),
            choice(UploadContextField.newMedicationExperience, [
              ('firstCourse', l.medicationFirstCourse),
              ('repeatCourse', l.medicationRepeatCourse),
              ('unknown', l.medicationUnknownCourse),
            ]),
            _input(
              context,
              UploadContextField.newMedicationPrescriber,
              l.localPrescribedBy,
            ),
            _input(
              context,
              UploadContextField.newMedicationReason,
              l.medicationReason,
            ),
          ],
          heading(l.uploadContextWeight),
          _input(
            context,
            UploadContextField.weight,
            l.uploadContextWeightValue,
          ),
          heading(l.uploadContextFasting),
          choice(UploadContextField.fasting, [
            ('yes', l.uploadContextYes),
            ('no', l.profileNo),
            ('unknown', l.profileNotStated),
          ]),
          heading(l.uploadContextUnusual),
          _input(
            context,
            UploadContextField.note,
            l.uploadContextNote,
            multiline: true,
          ),
          if (m.saving) const LinearProgressIndicator(),
          if (m.saveFailed)
            Text(
              l.uploadContextSaveFailed,
              style: TextStyle(color: p.red, fontSize: 12),
            ),
          if (m.invalid)
            Text(
              l.localValueInvalid,
              style: TextStyle(color: p.red, fontSize: 12),
            ),
          if (m.confirmFailed)
            Text(
              l.uploadContextConfirmFailed,
              style: TextStyle(color: p.red, fontSize: 12),
            ),
          if (d.confirmed)
            Text(
              l.uploadContextConfirmed,
              style: TextStyle(color: p.green, fontWeight: FontWeight.w700),
            )
          else ...[
            const SizedBox(height: 12),
            Text(
              l.uploadContextDraftNotice,
              style: TextStyle(color: p.muted, fontSize: 12),
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton(
                  onPressed: m.confirming
                      ? null
                      : () async {
                          if (await m.saveDraft() && context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(l.uploadContextDraftSaved),
                              ),
                            );
                          }
                        },
                  child: Text(l.uploadContextSaveDraft),
                ),
                FilledButton(
                  key: const Key('upload-context-confirm'),
                  onPressed: m.confirming || m.confirm == null
                      ? null
                      : m.confirmContext,
                  child: Text(l.uploadContextConfirm),
                ),
              ],
            ),
          ],
        ],
      );
    },
  );
}
