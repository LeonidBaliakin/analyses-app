import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/generated/app_localizations.dart';

const visitReasonCodes = [
  'routine',
  'sanatorium',
  'checkup',
  'doctor',
  'preHospital',
  'hospital',
  'occupational',
  'self',
];
String visitReasonLabel(AppLocalizations l, String value) => switch (value) {
  'routine' => l.reasonRoutine,
  'sanatorium' => l.reasonSanatorium,
  'checkup' => l.reasonCheckup,
  'doctor' => l.reasonDoctor,
  'preHospital' => l.visitReasonPreHospital,
  'hospital' => l.reasonHospital,
  'occupational' => l.visitReasonOccupational,
  'self' => l.visitReasonSelf,
  _ => value,
};

class VisitReasonPicker extends StatefulWidget {
  const VisitReasonPicker({
    required this.value,
    required this.customReasons,
    required this.onSelected,
    required this.onAdd,
    this.enabled = true,
    super.key,
  });
  final String value;
  final List<String> customReasons;
  final ValueChanged<String> onSelected;
  final Future<bool> Function(String) onAdd;
  final bool enabled;
  @override
  State<VisitReasonPicker> createState() => _VisitReasonPickerState();
}

class _VisitReasonPickerState extends State<VisitReasonPicker> {
  final _custom = TextEditingController();
  bool _adding = false;
  @override
  void dispose() {
    _custom.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    if (!widget.enabled || _adding) return;
    final value = _custom.text;
    setState(() => _adding = true);
    var saved = false;
    try {
      saved = await widget.onAdd(value);
    } finally {
      if (mounted) {
        setState(() => _adding = false);
        if (saved) _custom.clear();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context), p = OrangePalette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final reason in {...widget.customReasons, ...visitReasonCodes})
              OptionChip(
                label: Text(visitReasonLabel(l, reason)),
                selected: widget.value == reason,
                onSelected: (_) {
                  if (widget.enabled) widget.onSelected(reason);
                },
              ),
          ],
        ),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, c) {
            final field = TextField(
              key: const Key('visit-reason-custom'),
              controller: _custom,
              enabled: widget.enabled && !_adding,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _add(),
              decoration: InputDecoration(
                labelText: l.visitReasonCustom,
                hintText: l.visitReasonCustomHint,
              ),
            );
            final button = OutlinedButton(
              key: const Key('visit-reason-add'),
              onPressed: !widget.enabled || _adding ? null : _add,
              child: Text(l.profileAdd),
            );
            return c.maxWidth < 440 ||
                    MediaQuery.textScalerOf(context).scale(14) > 21
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      field,
                      const SizedBox(height: 8),
                      Align(alignment: Alignment.centerLeft, child: button),
                    ],
                  )
                : Row(
                    children: [
                      Expanded(child: field),
                      const SizedBox(width: 8),
                      button,
                    ],
                  );
          },
        ),
        const SizedBox(height: 6),
        Text(
          l.visitReasonRememberHint,
          style: TextStyle(fontSize: 12, color: p.muted),
        ),
      ],
    );
  }
}
