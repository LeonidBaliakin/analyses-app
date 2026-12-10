import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../presentation/reference_widgets.dart';

enum SupportRequest { general, measurement, deleteData }

typedef SupportDraft = ({String topic, String message, String contact});

abstract interface class SupportDraftStore {
  Future<SupportDraft?> read(String key);
  Future<void> save(String key, SupportDraft draft);
}

final class SessionSupportDraftStore implements SupportDraftStore {
  final _drafts = <String, SupportDraft>{};

  @override
  Future<SupportDraft?> read(String key) async => _drafts[key];

  @override
  Future<void> save(String key, SupportDraft draft) async {
    _drafts[key] = draft;
  }
}

Future<void> showSupportDraft(
  BuildContext context, {
  required bool example,
  required SupportDraftStore storage,
  SupportRequest request = SupportRequest.general,
  String replyEmail = '',
}) => showReferenceSheet(
  context,
  request == SupportRequest.deleteData
      ? AppLocalizations.of(context).supportDeleteData
      : AppLocalizations.of(context).support,
  _SupportDraftForm(
    storage: storage,
    keyName:
        'analyses.support.v1.${example ? 'example' : 'local'}.${request.name}',
    request: request,
    replyEmail: replyEmail,
  ),
  maxWidth: 540,
);

enum _SupportTopic { recognition, bug, access, idea, measurement, other }

class _SupportDraftForm extends StatefulWidget {
  const _SupportDraftForm({
    required this.storage,
    required this.keyName,
    required this.request,
    required this.replyEmail,
  });

  final SupportDraftStore storage;
  final String keyName, replyEmail;
  final SupportRequest request;

  @override
  State<_SupportDraftForm> createState() => _SupportDraftFormState();
}

class _SupportDraftFormState extends State<_SupportDraftForm> {
  final _form = GlobalKey<FormState>();
  final _message = TextEditingController();
  late final _contact = TextEditingController(text: widget.replyEmail);
  late _SupportTopic _topic = widget.request == SupportRequest.measurement
      ? _SupportTopic.measurement
      : _SupportTopic.recognition;
  bool _loading = true, _saving = false;
  String? _status;

  bool get _deleting => widget.request == SupportRequest.deleteData;
  bool get _busy => _loading || _saving;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final draft = await widget.storage.read(widget.keyName);
      if (!mounted) return;
      final l = AppLocalizations.of(context);
      _message.text =
          draft?.message ?? (_deleting ? l.supportDeleteTemplate : '');
      if (draft != null) _contact.text = draft.contact;
      _topic =
          _SupportTopic.values
              .where((value) => value.name == draft?.topic)
              .firstOrNull ??
          _topic;
    } catch (_) {
      if (mounted) _status = AppLocalizations.of(context).supportDraftLoadError;
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _save() async {
    if (_busy || !_form.currentState!.validate()) return;
    final l = AppLocalizations.of(context);
    setState(() => _saving = true);
    try {
      await widget.storage.save(widget.keyName, (
        topic: _topic.name,
        message: _message.text.trim(),
        contact: _deleting ? _contact.text.trim() : '',
      ));
      if (mounted) _status = l.supportDraftSaved;
    } catch (_) {
      if (mounted) _status = l.supportDraftError;
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _edited() {
    if (_status != null) setState(() => _status = null);
  }

  @override
  void dispose() {
    _message.dispose();
    _contact.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final labels = [
      l.supportRecognition,
      l.supportBug,
      l.supportAccess,
      l.supportIdea,
      l.supportMeasurement,
      l.supportOther,
    ];
    if (_loading) return const LinearProgressIndicator();
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_deleting) ...[
            Text(l.supportDeleteBody),
            const SizedBox(height: 12),
            TextFormField(
              controller: _contact,
              enabled: !_busy,
              onChanged: (_) => _edited(),
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(labelText: l.supportReplyEmail),
              validator: (value) =>
                  RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value!.trim())
                  ? null
                  : l.supportCheckEmail,
            ),
          ] else
            AppSelect<_SupportTopic>(
              label: l.supportSubject,
              value: _topic,
              options: [
                for (final topic in _SupportTopic.values)
                  AppSelectOption(value: topic, label: labels[topic.index]),
              ],
              onChanged: _busy
                  ? null
                  : (value) => setState(() {
                      _topic = value;
                      _status = null;
                    }),
            ),
          const SizedBox(height: 12),
          ExcludeSemantics(
            child: Text(
              l.supportMessage,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: OrangePalette.of(context).secondary,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Semantics(
            label: l.supportMessage,
            child: TextFormField(
              key: const Key('support-message'),
              controller: _message,
              enabled: !_busy,
              onChanged: (_) => _edited(),
              minLines: 3,
              maxLines: 6,
              decoration: const InputDecoration(),
              validator: (value) =>
                  value!.trim().isEmpty ? l.localRequired : null,
            ),
          ),
          const SizedBox(height: 12),
          Text(l.supportLocalDraft),
          const SizedBox(height: 12),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: FilledButton(
              onPressed: _busy ? null : _save,
              child: Text(l.supportSaveDraft),
            ),
          ),
          if (_status case final status?) ...[
            const SizedBox(height: 8),
            Semantics(liveRegion: true, child: Text(status)),
          ],
        ],
      ),
    );
  }
}
