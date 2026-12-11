import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../presentation/reference_widgets.dart';

ButtonStyle _headerButtonStyle(BuildContext context) {
  final p = OrangePalette.of(context);
  return IconButton.styleFrom(
    backgroundColor: p.card,
    foregroundColor: p.secondary,
    side: BorderSide(color: p.line),
    padding: const EdgeInsets.all(8),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
  );
}

class ShellProfileMenu extends StatelessWidget {
  const ShellProfileMenu({
    required this.onProfile,
    this.onAccount,
    this.accountLabel,
    this.signOut = false,
    super.key,
  });

  final VoidCallback onProfile;
  final VoidCallback? onAccount;
  final String? accountLabel;
  final bool signOut;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return PopupMenuButton<VoidCallback>(
      key: const Key('shell-profile-menu'),
      style: _headerButtonStyle(context),
      tooltip: l.homeProfileMenu,
      icon: const Icon(Icons.person_outline),
      onSelected: (action) => action(),
      itemBuilder: (context) => [
        PopupMenuItem(
          value: onProfile,
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.person_outline),
            title: Text(l.profile),
          ),
        ),
        if (accountLabel case final label?)
          PopupMenuItem(
            value: onAccount,
            enabled: onAccount != null,
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(signOut ? Icons.logout : Icons.login),
              title: Text(label),
            ),
          ),
      ],
    );
  }
}

class ShellNotificationsMenu extends StatelessWidget {
  const ShellNotificationsMenu({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return PopupMenuButton<void>(
      key: const Key('shell-notifications'),
      style: _headerButtonStyle(context),
      tooltip: l.notifications,
      icon: const Icon(Icons.notifications_none_outlined),
      itemBuilder: (context) => [
        PopupMenuItem(
          enabled: false,
          child: Text(
            l.homeNoNotifications,
            style: TextStyle(color: OrangePalette.of(context).secondary),
          ),
        ),
      ],
    );
  }
}

Future<void> showShellMore(
  BuildContext context, {
  required VoidCallback onResults,
  required VoidCallback onSharing,
  required VoidCallback onSettings,
  VoidCallback? onEvent,
  VoidCallback? onDiary,
  VoidCallback? onSupport,
  VoidCallback? onHistory,
  VoidCallback? onToggleExample,
  bool example = false,
}) {
  final l = AppLocalizations.of(context);
  return showReferenceSheet(
    context,
    l.homeMore,
    Builder(
      builder: (context) {
        final p = OrangePalette.of(context);
        return LayoutBuilder(
          builder: (context, constraints) {
            final entries = [
              (
                'results',
                Icons.description_outlined,
                l.analysisHistory,
                onResults,
              ),
              (
                'history',
                Icons.table_chart_outlined,
                l.historyDynamics,
                onHistory,
              ),
              ('sharing', Icons.qr_code_2, l.moreShare, onSharing),
              (
                'events',
                Icons.event_note_outlined,
                l.moreEventEntries,
                onEvent,
              ),
              (
                'diary',
                Icons.calendar_month_outlined,
                l.measurementDiary,
                onDiary,
              ),
              ('settings', Icons.tune, l.settings, onSettings),
              ('support', Icons.headset_mic_outlined, l.support, onSupport),
              (
                'example',
                example ? Icons.person_outline : Icons.image_outlined,
                example ? l.homeOwnData : l.localExample,
                onToggleExample,
              ),
            ];
            final columns =
                constraints.maxWidth >= 264 &&
                    MediaQuery.textScalerOf(context).scale(1) <= 1.4
                ? 2
                : 1;
            final width = (constraints.maxWidth - (columns - 1) * 8) / columns;
            final compact = width < 160;
            void select(VoidCallback action) {
              Navigator.of(context).pop();
              action();
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final (id, icon, label, action) in entries)
                      if (action != null)
                        SizedBox(
                          width: width,
                          child: OutlinedButton(
                            key: ValueKey('more-$id'),
                            onPressed: () => select(action),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: id == 'example'
                                  ? p.accent
                                  : null,
                              backgroundColor: id == 'example'
                                  ? p.accentSoft
                                  : null,
                              side: BorderSide(color: p.line),
                              minimumSize: const Size(0, 60),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 8,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(13),
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: compact ? 29 : 34,
                                  height: compact ? 29 : 34,
                                  decoration: BoxDecoration(
                                    color: id == 'example'
                                        ? p.card
                                        : p.launchSurface,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(
                                    icon,
                                    color: id == 'example'
                                        ? p.accent
                                        : p.launchInk,
                                    size: compact ? 18 : 21,
                                  ),
                                ),
                                const SizedBox(width: 7),
                                Expanded(
                                  child: Text(
                                    label,
                                    style: TextStyle(
                                      fontSize: compact ? 12 : 14,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                  ],
                ),
              ],
            );
          },
        );
      },
    ),
    maxWidth: 480,
  );
}
