import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../../presentation/reference_widgets.dart';

class DemoDirectoryLocation extends StatelessWidget {
  const DemoDirectoryLocation({
    required this.address,
    required this.onSave,
    super.key,
  });

  final String address;
  final Future<bool> Function(String address) onSave;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context), p = OrangePalette.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Wrap(
        spacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Icon(Icons.location_on_outlined, size: 16, color: p.accent),
          Text(address, style: TextStyle(fontSize: 13, color: p.secondary)),
          TextButton(
            key: const Key('choose-directory-location'),
            onPressed: () => showReferenceSheet(
              context,
              l.demoLabLocationTitle,
              _DemoLabLocationForm(address: address, onSave: onSave),
              plainHeader: true,
              maxWidth: 480,
            ),
            style: TextButton.styleFrom(
              minimumSize: const Size(0, 32),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              padding: const EdgeInsets.symmetric(horizontal: 3),
            ),
            child: Text(
              l.change,
              style: const TextStyle(
                fontSize: 13,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DemoLabLocationForm extends StatefulWidget {
  const _DemoLabLocationForm({required this.address, required this.onSave});

  final String address;
  final Future<bool> Function(String address) onSave;

  @override
  State<_DemoLabLocationForm> createState() => _DemoLabLocationFormState();
}

class _DemoLabLocationFormState extends State<_DemoLabLocationForm> {
  late final _address = TextEditingController(text: widget.address);
  bool _saving = false, _failed = false;

  Future<void> _save() async {
    if (_saving || _address.text.trim().isEmpty) return;
    setState(() => _saving = true);
    final saved = await widget.onSave(_address.text);
    if (!mounted) return;
    if (saved) {
      Navigator.of(context).pop();
    } else {
      setState(() {
        _saving = false;
        _failed = true;
      });
    }
  }

  @override
  void dispose() {
    _address.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.demoLabLocationNote),
        const SizedBox(height: 12),
        TextField(
          key: const Key('demo-lab-address'),
          controller: _address,
          enabled: !_saving,
          maxLength: 300,
          decoration: InputDecoration(
            labelText: l.demoLabAddressField,
            counterText: '',
            errorText: _failed ? l.demoLabAddressSaveFailed : null,
          ),
          onChanged: (_) => setState(() => _failed = false),
          onSubmitted: (_) => _save(),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: OutlinedButton.icon(
            onPressed: _saving
                ? null
                : () => setState(() {
                    _address.text = l.demoLabSamplePosition;
                    _failed = false;
                  }),
            icon: const Icon(Icons.location_on_outlined, size: 18),
            label: Text(l.demoLabUseSamplePosition),
          ),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: FilledButton(
            key: const Key('save-demo-lab-address'),
            onPressed: _saving || _address.text.trim().isEmpty ? null : _save,
            child: Text(l.demoLabApplyAddress),
          ),
        ),
      ],
    );
  }
}
