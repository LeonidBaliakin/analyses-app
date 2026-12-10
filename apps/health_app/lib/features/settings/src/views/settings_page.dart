import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../presentation/reference_widgets.dart';
import '../../../account/account.dart' show DemoPhoneFormatter;
import '../../../device_access/device_access.dart';
import '../models/app_preferences.dart';
import '../view_models/settings_view_model.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({
    required this.viewModel,
    required this.onClose,
    required this.onStartIntroduction,
    this.onOpenAccount,
    this.onOpenSharing,
    this.onSupport,
    this.onRequestDeletion,
    this.exampleSignedIn,
    this.onConfigureHome,
    this.demoMode = false,
    this.accessToMine,
    this.sharedWithMe,
    super.key,
  });
  final SettingsViewModel viewModel;
  final bool demoMode;
  final bool? exampleSignedIn;
  final Widget? accessToMine, sharedWithMe;
  final VoidCallback onClose;
  final VoidCallback onStartIntroduction;
  final VoidCallback? onOpenAccount, onOpenSharing, onConfigureHome;
  final VoidCallback? onSupport, onRequestDeletion;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context),
        p = OrangePalette.of(context),
        model = viewModel;
    return ListenableBuilder(
      listenable: model,
      builder: (context, _) => ReferencePage(
        showDemoNotice: demoMode,
        children: [
          if (onConfigureHome != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: PaperCard(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: OutlinedButton.icon(
                    onPressed: onConfigureHome,
                    icon: const Icon(Icons.tune, size: 18),
                    label: Text(l.homeConfigureFromSettings),
                  ),
                ),
              ),
            ),
          PaperCard(
            padding: const EdgeInsets.fromLTRB(18, 15, 18, 15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                QuietFold(
                  title: Text(l.account),
                  initiallyExpanded: true,
                  children: [
                    if (exampleSignedIn case final signedIn?) ...[
                      _ExampleContactFields(model: model),
                      if (signedIn)
                        Text(
                          l.exampleContactsSignedIn,
                          style: TextStyle(fontSize: 12, color: p.secondary),
                        ),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: TextButton(
                          onPressed: onOpenAccount,
                          child: Text(
                            signedIn ? l.demoLogout : l.signInRegister,
                          ),
                        ),
                      ),
                    ] else if (onOpenAccount != null) ...[
                      Text(
                        l.accountDescription,
                        style: TextStyle(fontSize: 12, color: p.secondary),
                      ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton(
                          onPressed: onOpenAccount,
                          child: Text(l.accountManage),
                        ),
                      ),
                    ] else ...[
                      for (final pair in [
                        (l.nameLabel, 'Алексей'),
                        (l.phoneLabel, '+7 921 000-00-00'),
                        (l.emailLabel, ''),
                      ])
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                pair.$1,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: p.secondary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              TextFormField(
                                initialValue: pair.$2,
                                readOnly: true,
                                decoration: InputDecoration(
                                  isDense: true,
                                  filled: true,
                                  fillColor: p.paper,
                                  contentPadding: const EdgeInsets.all(10),
                                ),
                              ),
                            ],
                          ),
                        ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton(
                          onPressed: () => showUnavailable(context, l.signIn),
                          child: Text(
                            l.signInRegister,
                            style: const TextStyle(
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                for (final title in [l.accessToMine, l.sharedWithMe])
                  QuietFold(
                    title: Text(title),
                    children: [
                      if (title == l.accessToMine && accessToMine != null)
                        accessToMine!
                      else if (title == l.sharedWithMe && sharedWithMe != null)
                        sharedWithMe!
                      else
                        Text(
                          l.noSharedAccess,
                          style: TextStyle(fontSize: 12, color: p.secondary),
                        ),
                      if (title == l.accessToMine && onOpenSharing != null)
                        TextButton(
                          onPressed: onOpenSharing,
                          child: Text(l.sharingTitle),
                        ),
                    ],
                  ),
                QuietFold(
                  title: Text(l.notificationsAndPermissions),
                  children: [
                    if (exampleSignedIn != null) ...[
                      _ExampleNotificationChannels(model: model),
                      const SizedBox(height: 6),
                      Text(
                        l.exampleNotificationsLocal,
                        style: TextStyle(fontSize: 12, color: p.secondary),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        l.appPermissions,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ] else ...[
                      Text(
                        l.notifications,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Wrap(
                        spacing: 7,
                        children: [
                          for (final channel in ['Telegram', 'VK', 'Email'])
                            OutlinedButton(
                              onPressed: () =>
                                  showUnavailable(context, channel),
                              child: Text(channel),
                            ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 12),
                    const DeviceAccessSettings(),
                  ],
                ),
                if (onSupport != null)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.headset_mic_outlined),
                    title: Text(l.support),
                    onTap: onSupport,
                  ),
                QuietFold(
                  key: const Key('appearance-fold'),
                  title: Text(l.appearance),
                  children: [
                    SectionHeading(l.appearance),
                    const SizedBox(height: 6),
                    Text(
                      l.preferencesDescription,
                      style: TextStyle(fontSize: 12, color: p.muted),
                    ),
                    const SizedBox(height: 18),
                    AppSelect<AppLanguage>(
                      label: l.language,
                      value: model.preferences.language,
                      options: [
                        AppSelectOption(
                          value: AppLanguage.system,
                          label: l.systemLanguage,
                          icon: Icons.language_rounded,
                        ),
                        AppSelectOption(
                          value: AppLanguage.ru,
                          label: l.russian,
                          icon: Icons.language_rounded,
                        ),
                        AppSelectOption(
                          value: AppLanguage.en,
                          label: l.english,
                          icon: Icons.language_rounded,
                        ),
                      ],
                      onChanged: model.isBusy ? null : model.setLanguage,
                    ),
                    const SizedBox(height: 20),
                    AppSelect<AppThemeMode>(
                      label: l.theme,
                      value: model.preferences.themeMode,
                      options: [
                        AppSelectOption(
                          value: AppThemeMode.system,
                          label: l.systemTheme,
                          icon: Icons.brightness_auto_rounded,
                        ),
                        AppSelectOption(
                          value: AppThemeMode.light,
                          label: l.lightTheme,
                          icon: Icons.light_mode_outlined,
                        ),
                        AppSelectOption(
                          value: AppThemeMode.dark,
                          label: l.darkTheme,
                          icon: Icons.dark_mode_outlined,
                        ),
                      ],
                      onChanged: model.isBusy ? null : model.setThemeMode,
                    ),
                    if (model.isBusy) ...[
                      const SizedBox(height: 18),
                      LinearProgressIndicator(
                        semanticsLabel: l.savingPreferences,
                      ),
                    ],
                    if (model.error != null) ...[
                      const SizedBox(height: 18),
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          model.error == SettingsError.load
                              ? l.preferencesLoadError
                              : l.preferencesSaveError,
                          style: TextStyle(color: p.red),
                        ),
                      ),
                      if (model.error == SettingsError.load)
                        TextButton(
                          onPressed: model.isBusy ? null : model.load,
                          child: Text(l.retry),
                        ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          if (onRequestDeletion != null)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                style: TextButton.styleFrom(foregroundColor: p.red),
                onPressed: onRequestDeletion,
                child: Text(l.supportDeleteData),
              ),
            ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton(
              onPressed: onStartIntroduction,
              child: Text(l.restartTour),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExampleContactFields extends StatelessWidget {
  const _ExampleContactFields({required this.model});

  final SettingsViewModel model;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = OrangePalette.of(context);
    final contacts = model.exampleContacts;
    final loadFailed = model.exampleContactsError == SettingsError.load;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!loadFailed) ...[
          TextFormField(
            key: const Key('example-contact-name'),
            initialValue: contacts.name,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(labelText: l.nameLabel, isDense: true),
            onChanged: (value) => model.updateExampleContacts(name: value),
          ),
          const SizedBox(height: 10),
          TextFormField(
            key: const Key('example-contact-phone'),
            initialValue: contacts.phone,
            keyboardType: TextInputType.phone,
            inputFormatters: const [DemoPhoneFormatter()],
            decoration: InputDecoration(
              labelText: l.phoneLabel,
              hintText: '+7 (___) ___-__-__',
              isDense: true,
            ),
            onChanged: (value) =>
                model.updateExampleContacts(phone: value == '+7' ? '' : value),
          ),
          const SizedBox(height: 10),
          TextFormField(
            key: const Key('example-contact-email'),
            initialValue: contacts.email,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(labelText: l.emailLabel, isDense: true),
            onChanged: (value) => model.updateExampleContacts(email: value),
          ),
          const SizedBox(height: 8),
        ],
        if (model.exampleContactsError != null) ...[
          Semantics(
            liveRegion: true,
            child: Text(
              loadFailed ? l.preferencesLoadError : l.exampleContactsSaveError,
              style: TextStyle(color: p.red),
            ),
          ),
          TextButton(
            onPressed: model.isBusy
                ? null
                : loadFailed
                ? model.loadExampleContacts
                : model.updateExampleContacts,
            child: Text(l.retry),
          ),
        ],
      ],
    );
  }
}

class _ExampleNotificationChannels extends StatelessWidget {
  const _ExampleNotificationChannels({required this.model});

  final SettingsViewModel model;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = OrangePalette.of(context);
    const key = SettingsViewModel.exampleChannelSelection;
    final selected = model.preferences.uiSelections[key] ?? const [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 7,
          runSpacing: 4,
          children: [
            for (final (id, label) in [
              ('tg', 'Telegram'),
              ('vk', 'VK'),
              ('max', 'MAX'),
              ('email', l.emailLabel),
              ('push', 'Push'),
            ])
              FilterChip(
                key: ValueKey('example-notification-$id'),
                label: Text(label),
                selected: selected.contains(id),
                showCheckmark: false,
                selectedColor: p.accentSoft,
                side: BorderSide(
                  color: selected.contains(id) ? p.accent : p.line,
                ),
                onSelected: (_) => model.toggleUiSelection(key, id),
              ),
          ],
        ),
        if (model.error == SettingsError.save)
          Semantics(
            liveRegion: true,
            child: Text(
              l.preferencesSaveError,
              style: TextStyle(color: OrangePalette.of(context).red),
            ),
          ),
      ],
    );
  }
}
