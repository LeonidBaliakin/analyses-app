import 'package:design_system/design_system.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:material_ui/material_ui.dart';

import '../../features/capture/capture.dart';
import '../../features/settings/settings.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../presentation/reference_widgets.dart';
import 'shell_menus.dart';

class AppShell extends StatelessWidget {
  const AppShell({
    required this.navigationShell,
    required this.settings,
    this.onAdd,
    this.onEvent,
    this.onDiary,
    this.onSupport,
    this.onHistory,
    this.onToggleExample,
    this.showingExample,
    this.accountActions,
    this.accountCaption,
    this.onDirectoryOpened,
    super.key,
  });
  final StatefulNavigationShell navigationShell;
  final SettingsViewModel settings;
  final VoidCallback? onAdd;
  final Widget? accountActions, accountCaption;
  final VoidCallback? onEvent, onDiary, onSupport, onHistory, onToggleExample;
  final ValueListenable<bool>? showingExample;
  final VoidCallback? onDirectoryOpened;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context), p = OrangePalette.of(context);
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final labels = [
      l.homeTitle,
      l.doctorsNav,
      l.addAnalysis,
      l.labsNav,
      l.homeMore,
    ];
    void select(int i) {
      if (i == 2) {
        if (onAdd != null) {
          onAdd!();
        } else {
          showAddAnalysis(context);
        }
      } else if (i == 4) {
        showShellMore(
          context,
          onResults: () => navigationShell.goBranch(1),
          onSharing: () => navigationShell.goBranch(5),
          onSettings: () => navigationShell.goBranch(6),
          onEvent: onEvent,
          onDiary: onDiary,
          onSupport: onSupport,
          onHistory: onHistory,
          onToggleExample: onToggleExample,
          example: showingExample?.value ?? false,
        );
      } else {
        navigationShell.goBranch(switch (i) {
          1 => 3,
          3 => 2,
          _ => 0,
        });
        if (i == 1 || i == 3) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (context.mounted) onDirectoryOpened?.call();
          });
        }
      }
    }

    final current = navigationShell.currentIndex;
    final active = switch (current) {
      0 => 0,
      2 => 3,
      3 => 1,
      4 => -1,
      _ => 4,
    };
    final title = [
      l.homeTitle,
      l.analysisHistory,
      l.labsNav,
      l.nearbyDoctors,
      l.profile,
      l.sharePageTitle,
      l.settings,
    ][current];
    return LayoutBuilder(
      builder: (context, c) {
        final wide = c.maxWidth >= AppLayout.railBreakpoint;
        return PopScope(
          canPop: current == 0,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop) navigationShell.goBranch(0);
          },
          child: OrangePageBackground(
            child: Scaffold(
              backgroundColor: OrangePalette.transparent,
              extendBody: !wide,
              appBar: AppBar(
                toolbarHeight: scale > 1.4
                    ? 68
                    : wide
                    ? 61
                    : 53,
                automaticallyImplyLeading: false,
                titleSpacing: 12,
                title: Row(
                  children: [
                    const OrangeLogo(),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -.3,
                            ),
                          ),
                          if (wide)
                            accountCaption ??
                                Text(
                                  l.guestCaption,
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    color: p.muted,
                                  ),
                                ),
                        ],
                      ),
                    ),
                  ],
                ),
                actions: [
                  const ShellNotificationsMenu(),
                  accountActions ??
                      ShellProfileMenu(
                        onProfile: () => navigationShell.goBranch(4),
                      ),
                  const SizedBox(width: 5),
                ],
                bottom: PreferredSize(
                  preferredSize: const Size.fromHeight(1),
                  child: ColoredBox(
                    color: p.line,
                    child: const SizedBox(height: 1),
                  ),
                ),
              ),
              body: SafeArea(
                bottom: wide,
                child: Column(
                  children: [
                    ListenableBuilder(
                      listenable: settings,
                      builder: (context, _) =>
                          settings.error == SettingsError.load
                          ? MaterialBanner(
                              content: Text(l.preferencesLoadError),
                              actions: [
                                TextButton(
                                  onPressed: () => navigationShell.goBranch(6),
                                  child: Text(l.settings),
                                ),
                              ],
                            )
                          : const SizedBox.shrink(),
                    ),
                    if (showingExample != null && onToggleExample != null)
                      ValueListenableBuilder<bool>(
                        valueListenable: showingExample!,
                        builder: (context, example, _) {
                          if (!example ||
                              current != 1 &&
                                  current != 2 &&
                                  current != 3 &&
                                  current != 5) {
                            return const SizedBox.shrink();
                          }
                          if (current == 1 || current == 3) {
                            return LayoutBuilder(
                              builder: (context, constraints) => SizedBox(
                                width: constraints.maxWidth < 1180
                                    ? constraints.maxWidth
                                    : 1180,
                                child: Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: constraints.maxWidth < 760
                                        ? 12
                                        : 16,
                                  ),
                                  child: Wrap(
                                    key: const Key('compact-example-notice'),
                                    spacing: 9,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      Text(
                                        l.demoTitle,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: p.secondary,
                                        ),
                                      ),
                                      TextButton(
                                        onPressed: onToggleExample,
                                        style: TextButton.styleFrom(
                                          minimumSize: const Size(0, 30),
                                          padding: EdgeInsets.zero,
                                          tapTargetSize:
                                              MaterialTapTargetSize.shrinkWrap,
                                        ),
                                        child: Text(
                                          l.homeOwnData,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            decoration:
                                                TextDecoration.underline,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }
                          return Padding(
                            padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                            child: Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  l.demoTitle,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                TextButton(
                                  onPressed: onToggleExample,
                                  child: Text(l.homeOwnData),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: navigationShell),
                          if (wide)
                            Center(
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  0,
                                  18,
                                  16,
                                  18,
                                ),
                                child: Container(
                                  key: const Key('desktop-navigation'),
                                  width: 92,
                                  decoration: BoxDecoration(
                                    color: p.navigationSurface,
                                    borderRadius: BorderRadius.circular(24),
                                    border: Border.all(
                                      color: p.navigationBorder,
                                    ),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 8,
                                  ),
                                  child: SingleChildScrollView(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        for (var i = 0; i < labels.length; i++)
                                          _NavButton(
                                            label: labels[i],
                                            index: i,
                                            selected: i == active,
                                            onTap: () => select(i),
                                            rail: true,
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              bottomNavigationBar: wide
                  ? null
                  : SafeArea(
                      top: false,
                      minimum: const EdgeInsets.fromLTRB(10, 0, 10, 8),
                      child: SizedBox(
                        key: const Key('bottom-navigation'),
                        height: scale > 1.4 ? 104 : 86,
                        child: Stack(
                          clipBehavior: Clip.none,
                          alignment: Alignment.bottomCenter,
                          children: [
                            Container(
                              height: scale > 1.4 ? 88 : 70,
                              decoration: BoxDecoration(
                                color: p.navigationSurface,
                                borderRadius: BorderRadius.circular(22),
                                border: Border.all(color: p.navigationBorder),
                                boxShadow: [
                                  BoxShadow(
                                    color: p.navigationShadow,
                                    blurRadius: 20,
                                    offset: const Offset(0, 5),
                                  ),
                                ],
                              ),
                            ),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                for (var i = 0; i < labels.length; i++)
                                  Expanded(
                                    child: i == 2
                                        ? SizedBox(
                                            height: scale > 1.4 ? 104 : 86,
                                            child: Column(
                                              children: [
                                                Semantics(
                                                  button: true,
                                                  excludeSemantics: true,
                                                  label: l.addAnalysis,
                                                  onTap: () => select(2),
                                                  child: InkWell(
                                                    key: const Key(
                                                      'add-analysis',
                                                    ),
                                                    onTap: () => select(2),
                                                    customBorder:
                                                        const CircleBorder(),
                                                    child: Container(
                                                      width: 48,
                                                      height: 48,
                                                      decoration: BoxDecoration(
                                                        gradient: OrangePalette
                                                            .orangeGradient,
                                                        shape: BoxShape.circle,
                                                        border: Border.all(
                                                          color: p.card,
                                                          width: 4,
                                                        ),
                                                        boxShadow: [
                                                          BoxShadow(
                                                            color: p
                                                                .navigationAccentShadow,
                                                            blurRadius: 15,
                                                            offset:
                                                                const Offset(
                                                                  0,
                                                                  5,
                                                                ),
                                                          ),
                                                        ],
                                                      ),
                                                      child: const Icon(
                                                        Icons.add,
                                                        color: OrangePalette
                                                            .onBrand,
                                                        size: 25,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(height: 5),
                                                Flexible(
                                                  child: ExcludeSemantics(
                                                    child: _NavigationCaption(
                                                      l.addAnalysis
                                                          .replaceFirst(
                                                            ' ',
                                                            '\n',
                                                          ),
                                                      maxLines: 2,
                                                      fit: scale > 1.4,
                                                      style: const TextStyle(
                                                        color: OrangePalette
                                                            .orange,
                                                        fontSize: 9.5,
                                                        height: 1.15,
                                                        fontWeight:
                                                            FontWeight.w800,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          )
                                        : _NavButton(
                                            label: labels[i],
                                            index: i,
                                            selected: i == active,
                                            onTap: () => select(i),
                                          ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
            ),
          ),
        );
      },
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.label,
    required this.index,
    required this.selected,
    required this.onTap,
    this.rail = false,
  });
  final String label;
  final int index;
  final bool selected, rail;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final p = OrangePalette.of(context),
        scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 2, 0, 2),
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        excludeSemantics: true,
        onTap: onTap,
        child: Tooltip(
          message: label,
          child: Material(
            color: OrangePalette.transparent,
            child: InkWell(
              key: Key('nav-$index'),
              onTap: onTap,
              borderRadius: BorderRadius.circular(16),
              child: Ink(
                height: rail
                    ? scale > 1.4
                          ? 100
                          : 58
                    : scale > 1.4
                    ? 76
                    : 56,
                decoration: BoxDecoration(
                  gradient: selected ? OrangePalette.orangeGradient : null,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: selected
                      ? [
                          BoxShadow(
                            color: p.navigationAccentShadow,
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ]
                      : null,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 2,
                    vertical: 6,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ExcludeSemantics(
                        child: index == 4
                            ? Icon(
                                Icons.more_horiz,
                                color: selected
                                    ? OrangePalette.onBrand
                                    : p.secondary,
                              )
                            : OriginalIcon(
                                ['summary', 'docs', 'add', 'book'][index],
                                color: selected
                                    ? OrangePalette.onBrand
                                    : p.secondary,
                              ),
                      ),
                      const SizedBox(height: 4),
                      Flexible(
                        child: _NavigationCaption(
                          scale > 1.4 ? label.replaceFirst(' ', '\n') : label,
                          maxLines: rail || scale > 1.4 ? 2 : 1,
                          fit: scale > 1.4,
                          style: TextStyle(
                            fontSize: rail ? 10.5 : 10,
                            fontWeight: FontWeight.w800,
                            height: 1.2,
                            color: selected
                                ? OrangePalette.onBrand
                                : p.secondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavigationCaption extends StatelessWidget {
  const _NavigationCaption(
    this.label, {
    required this.maxLines,
    required this.fit,
    required this.style,
  });

  final String label;
  final int maxLines;
  final bool fit;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final text = Text(
      label,
      textAlign: TextAlign.center,
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
      style: style,
    );
    return fit ? FittedBox(fit: BoxFit.scaleDown, child: text) : text;
  }
}
