import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../../presentation/reference_widgets.dart';

Future<bool> showDemoSignIn(BuildContext context) async {
  var signedIn = false;
  await showReferenceSheet(
    context,
    AppLocalizations.of(context).demoLogin,
    _DemoSignIn(onSignedIn: () => signedIn = true),
    maxWidth: 480,
  );
  return signedIn;
}

Future<bool> confirmSignOut(BuildContext context, {bool demo = false}) async {
  final l = AppLocalizations.of(context);
  return await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l.accountLogoutTitle),
          content: demo ? null : Text(l.accountLogoutBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l.localCancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(demo ? l.demoLogout : l.accountLogout),
            ),
          ],
        ),
      ) ??
      false;
}

class DemoPhoneFormatter extends TextInputFormatter {
  const DemoPhoneFormatter();

  static String digits(String text) => text.replaceAll(RegExp(r'\D'), '');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (!newValue.composing.isCollapsed ||
        newValue.text.isEmpty ||
        newValue.text == '+') {
      return newValue;
    }
    final text = newValue.text;
    var national = digits(text);
    if (text.startsWith('+7') ||
        national == '7' ||
        national == '8' ||
        national.length > 10 &&
            (national.startsWith('7') || national.startsWith('8'))) {
      national = national.substring(1);
    }
    if (national.length > 10) national = national.substring(0, 10);
    final formatted = StringBuffer('+7');
    for (final (index, digit) in national.split('').indexed) {
      formatted.write(switch (index) {
        0 => ' (',
        3 => ') ',
        6 || 8 => '-',
        _ => '',
      });
      formatted.write(digit);
    }
    final result = formatted.toString();
    final position = newValue.selection.extentOffset;
    if (position < 0 || position == text.length) {
      return TextEditingValue(
        text: result,
        selection: TextSelection.collapsed(offset: result.length),
      );
    }
    if (text.length < oldValue.text.length &&
        digits(text) == digits(oldValue.text)) {
      // Keep the caret on the deleted side of the separator so Backspace
      // can continue into the previous digit.
      return TextEditingValue(
        text: result,
        selection: TextSelection.collapsed(
          offset: position.clamp(0, result.length),
        ),
      );
    }
    var remaining =
        digits(text.substring(position)).length -
        (digits(text).length - digits(result).length).clamp(0, 10);
    var cursor = result.length;
    while (cursor > 2 && remaining > 0) {
      cursor--;
      if (digits(result[cursor]).isNotEmpty) remaining--;
    }
    return TextEditingValue(
      text: result,
      selection: TextSelection.collapsed(offset: cursor),
    );
  }
}

class _DemoSignIn extends StatefulWidget {
  const _DemoSignIn({required this.onSignedIn});
  final VoidCallback onSignedIn;

  @override
  State<_DemoSignIn> createState() => _DemoSignInState();
}

class _DemoSignInState extends State<_DemoSignIn> {
  final _form = GlobalKey<FormState>();
  final _contact = TextEditingController(), _code = TextEditingController();
  final _focus = FocusNode();
  bool _phone = true, _verifying = false;

  @override
  void dispose() {
    _contact.dispose();
    _code.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    if (_verifying) {
      widget.onSignedIn();
      Navigator.pop(context);
    } else {
      _code.clear();
      setState(() => _verifying = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_verifying) ...[
            Text(_contact.text),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('demo-code'),
              controller: _code,
              focusNode: _focus,
              autofocus: true,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(6),
              ],
              decoration: InputDecoration(labelText: l.demoLoginCode),
              onFieldSubmitted: (_) => _submit(),
              validator: (value) =>
                  value == '123456' ? null : l.demoLoginWrongCode,
            ),
            const SizedBox(height: 8),
            Text(l.demoLoginCodeHint),
            Wrap(
              children: [
                TextButton(
                  onPressed: () {
                    _form.currentState!.reset();
                    _code.clear();
                    _focus.requestFocus();
                  },
                  child: Text(l.demoLoginResendCode),
                ),
                TextButton(
                  onPressed: () => setState(() => _verifying = false),
                  child: Text(l.demoLoginEditContact),
                ),
              ],
            ),
          ] else ...[
            Text(l.demoLoginExplanation),
            Wrap(
              spacing: 8,
              children: [
                for (final phone in [true, false])
                  ChoiceChip(
                    label: Text(
                      phone ? l.demoLoginByPhone : l.demoLoginByEmail,
                    ),
                    selected: _phone == phone,
                    onSelected: (_) {
                      if (_phone == phone) return;
                      _contact.clear();
                      setState(() => _phone = phone);
                    },
                  ),
              ],
            ),
            TextFormField(
              key: ValueKey('demo-contact-$_phone'),
              controller: _contact,
              keyboardType: _phone
                  ? TextInputType.phone
                  : TextInputType.emailAddress,
              inputFormatters: _phone ? [const DemoPhoneFormatter()] : null,
              decoration: InputDecoration(
                labelText: _phone ? l.phoneLabel : l.emailLabel,
                hintText: _phone ? '+7 (___) ___-__-__' : null,
              ),
              onFieldSubmitted: (_) => _submit(),
              validator: (value) {
                if (_phone) {
                  return DemoPhoneFormatter.digits(value!).length == 11
                      ? null
                      : l.demoLoginBadPhone;
                }
                return RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                        .hasMatch(value!.trim())
                    ? null
                    : l.supportCheckEmail;
              },
            ),
          ],
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _submit,
            child: Text(_verifying ? l.signIn : l.demoLoginGetCode),
          ),
        ],
      ),
    );
  }
}
