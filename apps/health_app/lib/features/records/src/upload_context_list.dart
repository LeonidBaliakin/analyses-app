import 'package:material_ui/material_ui.dart';
import 'package:design_system/design_system.dart';
import 'package:medical_domain/medical_domain.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../capture/capture.dart';
import 'records_view_model.dart';
import 'lab_visit_reasons.dart';

class LocalUploadContexts extends StatefulWidget {
  const LocalUploadContexts({required this.model, super.key});
  final RecordsViewModel model;
  @override
  State<LocalUploadContexts> createState() => _LocalUploadContextsState();
}

class _LocalUploadContextsState extends State<LocalUploadContexts> {
  late Future<List<UploadContextDraft>> _load;
  late int _revision;

  @override
  void initState() {
    super.initState();
    _listen();
  }

  void _listen() {
    _revision = widget.model.uploadContextsRevision;
    _load = read();
    widget.model.addListener(_refresh);
  }

  void _refresh() {
    if (!mounted || _revision == widget.model.uploadContextsRevision) return;
    setState(() {
      _revision = widget.model.uploadContextsRevision;
      _load = read();
    });
  }

  @override
  void didUpdateWidget(LocalUploadContexts oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.model != widget.model) {
      oldWidget.model.removeListener(_refresh);
      _listen();
    }
  }

  @override
  void dispose() {
    widget.model.removeListener(_refresh);
    super.dispose();
  }

  Future<List<UploadContextDraft>> read() =>
      widget.model.uploadContexts?.uploadContexts(RecordsViewModel.profileId) ??
      Future.value([]);
  Future<void> open(UploadContextDraft draft) async {
    await showUploadContext(
      context,
      model: UploadContextViewModel(
        draft: draft,
        newId: widget.model.newId,
        repository: widget.model.uploadContexts,
        confirm: widget.model.confirmUploadContext,
        courses: widget.model
            .ofKind(RecordKind.medication)
            .map((e) => e.record as MedicationCourse)
            .where((c) => draft.originalMedicationIds.contains(c.id))
            .toList(),
      ),
    );
    if (mounted) widget.model.notifyUploadContextsChanged();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _load,
    builder: (context, snapshot) {
      final l = AppLocalizations.of(context);
      if (snapshot.hasError) {
        return TextButton(
          onPressed: () => setState(() => _load = read()),
          child: Text(l.retry),
        );
      }
      final drafts = (snapshot.data ?? [])
          .where((draft) => !draft.id.startsWith(LabVisitReasons.prefix))
          .toList();
      if (drafts.isEmpty) return const SizedBox.shrink();
      return PaperCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l.uploadContextTitle,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
            for (final d in drafts) ...[
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  d[UploadContextField.reason].isEmpty
                      ? l.visitReason
                      : visitReasonLabel(l, d[UploadContextField.reason]),
                ),
                subtitle: Text(
                  [
                    d[UploadContextField.sampleDate],
                    if (d.confirmed) l.uploadContextConfirmed,
                  ].where((s) => s.isNotEmpty).join(' · '),
                ),
                trailing: d.confirmed
                    ? const Icon(Icons.check_circle_outline)
                    : null,
                onTap: d.confirmed ? () => open(d) : null,
              ),
              if (!d.confirmed)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: FilledButton(
                    onPressed: () => open(d),
                    child: Text(l.uploadNeedsReview),
                  ),
                ),
            ],
          ],
        ),
      );
    },
  );
}
