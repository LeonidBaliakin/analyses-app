import 'dart:convert';
import 'dart:io';

import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final root = _workspaceRoot();
  final html = File('${root.path}/index.html').readAsStringSync();
  final css = RegExp(r'<style\b[^>]*>(.*?)</style>', dotAll: true)
      .allMatches(html)
      .map((match) => match[1]!)
      .join('\n')
      .replaceAll(RegExp(r'/\*.*?\*/', dotAll: true), '');
  final p = OrangePalette.light;

  test('light palette matches the CSS custom properties', () {
    final tokens = {
      'paper': p.paper,
      'card': p.card,
      'line': p.line,
      'ink': p.ink,
      'ink2': p.secondary,
      'ink3': p.muted,
      'accent': p.accent,
      'accent-soft': p.accentSoft,
      'prev': OrangePalette.previous,
      'prev-soft': p.orangeSoft,
      'hi': p.red,
      'hi-soft': p.redSoft,
      'lo': p.blue,
      'lo-soft': p.blueSoft,
      'ok': p.green,
      'ok-soft': p.greenSoft,
      'mute-soft': p.mutedSurface,
      'or': OrangePalette.orange,
      'med': p.medication,
      'band': p.referenceBand,
    };
    for (final MapEntry(key: name, value: color) in tokens.entries) {
      final value = RegExp('--$name:\\s*([^;}]+)').firstMatch(html)?.group(1);
      expect(value, isNotNull, reason: '--$name');
      expect(color.toARGB32(), _cssColor(value!).toARGB32(), reason: '--$name');
    }

    final groups = RegExp(r"\{t:'[^']+',c:'(#[a-fA-F\d]{6})',g:\[")
        .allMatches(html)
        .map((match) => _cssColor(match[1]!).toARGB32());
    expect(OrangePalette.systemColors.map((c) => c.toARGB32()), groups);
  });

  test('component tokens match their HTML declarations', () {
    final colors = {
      ('.top', 'background'): p.appBarSurface,
      ('.side', 'background'): p.navigationSurface,
      ('.side', 'border'): p.navigationBorder,
      ('.card,.panel,.tile', 'background'): p.cardSurface,
      ('.modal', 'background'): p.dialogScrim,
      ('.mbox.sysbox .x', 'background'): p.dialogCloseSurface,
      ('.mbox:has(.upload-launch) .mbox-h .x', 'background'):
          p.uploadCloseSurface,
      ('.more-menu,.upload-launch', '--launch-icon'): p.launchInk,
      ('.more-menu,.upload-launch', '--launch-icon-bg'): p.launchSurface,
      ('.browse-preset', 'color'): p.captureInk,
      ('.browse-preset', 'background'): p.captureSurface,
      ('.browse-preset', 'border-color'): p.captureBorder,
      ('.labtag', 'color'): p.labNameInk,
      ('.home-icon', 'color'): p.homeIconInk,
      ('.home-icon', 'background'): p.homeIconSurface,
      ('.diary-shortcut .home-icon', 'color'): p.diaryShortcutInk,
      ('.diary-shortcut .home-icon', 'background'): p.diaryShortcutSurface,
      ('.event-shortcut .home-icon', 'background'): p.eventShortcutSurface,
      ('.visit17', '--visit-accent'): p.visitAccent,
      ('.visit17', '--visit-tint'): p.visitTint,
      ('.visit-events', '--visit-accent'): p.visitEventAccent,
      ('.visit-events', '--visit-tint'): p.visitEventTint,
      ('.ctx-actions .visit-add-event', 'color'): p.visitEventAction,
      ('.ctxr.cmp', 'background'): p.visitCompareTint,
      ('.c-warn', 'color'): p.warningInk,
      ('.htab td.c-h', 'color'): p.historyHigh,
      ('.htab td.c-h', 'background'): p.historyHighSurface,
      ('.htab td.c-l', 'color'): p.historyLow,
      ('.htab td.c-l', 'background'): p.historyLowSurface,
      ('.htab th', 'background'): p.historyHeader,
      ('#pv.doctor-screen .htab th[data-latest-date]', 'background'):
          p.receivedHistoryHeader,
      ('#pv.doctor-screen .htab th[data-latest-date]', 'color'):
          p.receivedHistoryHeaderInk,
      (
        '#pv.doctor-screen .htab td[data-latest-date]:not(.c-h):not(.c-l)',
        'background',
      ): p.historyLatestSurface,
      ('.htab tr.hg td.hn', 'color'): p.accentInk,
      ('.event-track[data-type="med"] .event-marker', '--event-color'):
          p.eventMedication,
      ('.event-track[data-type="ill"] .event-marker', '--event-color'):
          p.eventIllness,
      ('.event-track[data-type="cmp"] .event-marker', '--event-color'):
          p.eventComplaint,
      ('.event-track[data-type="measure"] .event-marker', '--event-color'):
          p.eventMeasurement,
      ('.event-marker.is-range', 'background'): p.eventRangeSurface,
      ('.event-marker.is-range', 'border-color'): p.eventRangeBorder,
      ('.trend-within', 'color'): p.trendOk,
      ('.trend-over', 'color'): p.trendHigh,
      ('.trend-below', 'color'): p.trendLow,
      ('.home-comparison-track', 'background'): p.comparisonTrack,
      ('.system-widget .system-widget-header.warm', 'color'):
          OrangePalette.warmGroupInk,
      ('.lab.cheap', 'border'): OrangePalette.labCheapBorder,
      ('.lab.near', 'border'): OrangePalette.labNearBorder,
      ('#specs .b-fast', 'background'): OrangePalette.appointmentFast,
      ('#specs .lab.fast', 'border-color'): OrangePalette.appointmentFastBorder,
      ('#ptiles .tile.profile-filled', 'background'): p.profileFilledSurface,
      ('#ptiles .tile.profile-filled', 'border-color'): p.profileFilledBorder,
      ('#ptiles .tile.profile-filled', 'box-shadow'): p.profileFilledStripe,
      ('#ptiles .tile.profile-partial', 'background'): p.profilePartialSurface,
      ('#ptiles .tile.profile-partial', 'border-color'): p.profilePartialBorder,
      ('#ptiles .tile.profile-partial', 'box-shadow'): p.profilePartialStripe,
      ('#ptiles .profile-filled .tile-h .bic', 'background'):
          p.profileFilledIconSurface,
      ('#ptiles .profile-filled .tile-h .bic', 'color'): p.profileFilledIcon,
      ('#ptiles .profile-partial .tile-h .bic', 'background'):
          p.profilePartialIconSurface,
      ('#ptiles .profile-partial .tile-h .bic', 'color'): p.profilePartialIcon,
      ('#ptiles .profile-partial .chip.c-warn', 'background'):
          p.profilePartialPill,
      ('#ptiles .profile-partial .chip.c-warn', 'color'):
          p.profilePartialPillInk,
      ('#tut::before', 'background'): p.tourScrim,
      ('.tour-target', 'border'): OrangePalette.tourHighlight,
      ('#tut .tbox', 'background'): p.tourSurface,
      ('#tut .tbox', 'color'): p.tourInk,
      ('#tut .tbox', 'border'): p.tourBorder,
      ('#tut #tNext', 'background'): OrangePalette.tourNext,
      ('#tut #tNext', 'color'): OrangePalette.tourNextInk,
      ('#tut #tSkip,#tut #tPrev', 'background'): p.tourButton,
      ('#tut #tSkip,#tut #tPrev', 'color'): p.tourButtonInk,
      ('#tut #tSkip,#tut #tPrev', 'border-color'): p.tourButtonBorder,
    };
    for (final MapEntry(key: (selector, property), value: color)
        in colors.entries) {
      final value = _property(css, selector, property);
      expect(
        color.toARGB32(),
        _cssColor(value).toARGB32(),
        reason: '$selector $property',
      );
    }
  });

  test('brand, chart and navigation gradient stops match CSS', () {
    final gradients = {
      ('.brand-ic', 'background'): OrangePalette.logoGradient,
      (':root', '--or-g'): OrangePalette.orangeGradient,
      ('.spic', 'background-image'): OrangePalette.specialtyGradient,
      ('.mbox:has(.upload-launch) .mbox-h', 'background'):
          OrangePalette.uploadGradient,
      ('.b-cheap', 'background'): OrangePalette.labCheapGradient,
      ('.b-near', 'background'): OrangePalette.labNearGradient,
      ('.home-comparison-reference', 'background'): p.comparisonReference,
      ('.sc3-pill', 'background'): p.rangeTrack,
    };
    List<int> hexColors(String value) =>
        RegExp(r'#[a-fA-F\d]{6}')
            .allMatches(value)
            .map((m) => _cssColor(m[0]!).toARGB32())
            .toList();
    for (final MapEntry(key: (selector, property), value: gradient)
        in gradients.entries) {
      expect(
        gradient.colors.map((c) => c.toARGB32()),
        hexColors(_property(css, selector, property)),
        reason: selector,
      );
    }
    expect(
      [
        OrangePalette.pageVioletGlow,
        OrangePalette.pageOrangeGlow,
      ].map((c) => c.toARGB32()),
      hexColors(
        _property(css, 'body', 'background', contains: 'radial-gradient'),
      ),
    );
    final header = _cssColor(_property(css, ':root', '--head'));
    final overlayColors = RegExp(r'rgba\([^)]+\)')
        .allMatches(_property(css, '.card-h,.blk-h', 'background-image'));
    expect(
      p.headerGradient().colors.map((c) => c.toARGB32()),
      overlayColors.map(
        (m) => Color.alphaBlend(_cssColor(m[0]!), header).toARGB32(),
      ),
    );
  });

  test(
    'Material themes use palette roles and web manifest matches the prototype',
    () {
      for (final (palette, theme) in [
        (p, AppTheme.light),
        (OrangePalette.dark, AppTheme.dark),
      ]) {
        expect(theme.scaffoldBackgroundColor, palette.paper);
        expect(theme.colorScheme.primary, palette.accent);
        expect(theme.colorScheme.onPrimary, palette.onAccent);
        expect(theme.colorScheme.surface, palette.card);
        expect(theme.colorScheme.onSurface, palette.ink);
        expect(theme.colorScheme.outline, palette.line);
        expect(theme.colorScheme.error, palette.red);
        expect(theme.colorScheme.surfaceTint, OrangePalette.transparent);
      }
      final manifest = jsonDecode(
        File('${root.path}/apps/health_app/web/manifest.json')
            .readAsStringSync(),
      ) as Map<String, dynamic>;
      final htmlThemeColor = RegExp(
        r'<meta name="theme-color" content="([^"]+)"',
      ).firstMatch(html)![1]!;
      expect(
        _cssColor(manifest['theme_color'] as String),
        _cssColor(htmlThemeColor),
      );
      expect(_cssColor(manifest['background_color'] as String), p.paper);
    },
  );

  test('Dart UI defines color literals only in the palette', () {
    final literal = RegExp(
      r'\b(?:Colors\.\w+|CupertinoColors\.\w+|Color\s*(?:\(|\.from\w*\s*\()'
      r'|ColorScheme\.fromSeed\(|PdfColor\.fromInt\(\s*0x)',
    );
    final violations = [
      for (final path in ['apps/health_app/lib', 'packages/design_system/lib'])
        for (final file in Directory(
          '${root.path}/$path',
        ).listSync(recursive: true).whereType<File>())
          if (file.path.endsWith('.dart') &&
              file.uri.pathSegments.last != 'orange_palette.dart')
            for (final (index, line) in file.readAsLinesSync().indexed)
              if (literal.hasMatch(line)) '${file.path}:${index + 1}',
    ];
    expect(violations, isEmpty);
  });
}

Directory _workspaceRoot() {
  var dir = Directory.current;
  while (!File('${dir.path}/.flutter-version').existsSync()) {
    final parent = dir.parent;
    if (parent.path == dir.path) throw StateError('Missing workspace root');
    dir = parent;
  }
  return dir;
}

String _property(
  String html,
  String selector,
  String name, {
  String? contains,
}) {
  final rules = RegExp(
    '(?<![^{}])\\s*${RegExp.escape(selector)}\\s*\\{([^{}]*)\\}',
  );
  final property = RegExp('(?:^|;)\\s*${RegExp.escape(name)}:\\s*([^;]+)');
  final values = rules
      .allMatches(html)
      .map((rule) => property.firstMatch(rule[1]!)?.group(1))
      .nonNulls
      .where((value) => contains == null || value.contains(contains));
  return values.last;
}

Color _cssColor(String declaration) {
  final rgb = RegExp(r'rgba?\(([^)]+)\)').firstMatch(declaration);
  if (rgb != null) {
    final parts = rgb[1]!.split(RegExp(r'[,/\s]+'));
    final alpha = parts.last.endsWith('%')
        ? double.parse(parts.last.replaceFirst('%', '')) / 100
        : double.parse(parts.last);
    return Color.fromARGB(
      255,
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    ).withValues(alpha: parts.length == 4 ? alpha : 1);
  }
  final hex = RegExp(r'#([a-fA-F\d]{3,8})\b').firstMatch(declaration)![1]!;
  final expanded = hex.length == 3
      ? hex.split('').map((c) => '$c$c').join()
      : hex;
  return Color(
    int.parse(
      expanded.length == 8
          ? '${expanded.substring(6)}${expanded.substring(0, 6)}'
          : 'ff$expanded',
      radix: 16,
    ),
  );
}
