import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

@immutable
class OrangePalette extends ThemeExtension<OrangePalette> {
  const OrangePalette({
    required this.brightness,
    required this.paper,
    required this.card,
    required this.line,
    required this.ink,
    required this.secondary,
    required this.muted,
    required this.accent,
    required this.accentSoft,
    required this.orangeSoft,
    required this.green,
    required this.greenSoft,
    required this.red,
    required this.redSoft,
    required this.blue,
    required this.blueSoft,
  });

  final Brightness brightness;
  final Color paper, card, line, ink, secondary, muted, accent, accentSoft;
  final Color orangeSoft, green, greenSoft, red, redSoft, blue, blueSoft;
  bool get _dark => brightness == Brightness.dark;

  // Shared colors from index.html. Theme-specific roles use the accessors below.
  static const onBrand = Color(0xFFFFFFFF);
  static const qrInk = Color(0xFF000000);
  static const transparent = Color(0x00000000);
  static const orange = Color(0xFFEE6A1F); // --or
  static const previous = Color(0xFFE8590C); // --prev
  static const _orangeHighlight = Color(0xFFFB923C);
  static const logoGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFF97316), _orangeHighlight],
  );
  static const orangeGradient = LinearGradient(
    colors: [_orangeHighlight, previous],
    transform: _CssGradientAngle(160),
  );
  static const specialtyGradient = LinearGradient(
    colors: [Color(0xFF9B7BEA), Color(0xFF7C5CE0)],
    transform: _CssGradientAngle(160),
  );
  static const uploadGradient = LinearGradient(
    colors: [Color(0xFF9B79DF), Color(0xFF7857BC)],
    transform: _CssGradientAngle(170),
  );
  static const bloodGroup = Color(0xFFC8364B);
  static const metabolismGroup = Color(0xFFC98410);
  static const hormoneGroup = Color(0xFF7B4FD0);
  static const organGroup = Color(0xFF14907F);
  static const immunityGroup = Color(0xFF2B6FD4);
  static const tumorGroup = Color(0xFFB83A82);

  static const warmGroupInk = Color(0xFF21180A);
  static const labCheapBorder = Color(0xFF22C55E);
  static const labNearBorder = Color(0xFF3B82F6);
  static const appointmentFast = Color(0xFF6747B4);
  static const appointmentFastBorder = Color(0xFF7957CA);
  static const labCheapGradient = LinearGradient(
    colors: [labCheapBorder, Color(0xFF15803D)],
    transform: _CssGradientAngle(160),
  );
  static const labNearGradient = LinearGradient(
    colors: [labNearBorder, Color(0xFF1D4ED8)],
    transform: _CssGradientAngle(160),
  );
  static const tourHighlight = Color(0xFFFFA45E);
  static const tourNext = Color(0xFFFFAC65);
  static const tourNextInk = Color(0xFF321900);
  static const pageVioletGlow = Color(0xFFEAE2FA);
  static const pageOrangeGlow = Color(0xFFFAE9E0);

  // These roles take their light values from the corresponding HTML selectors.
  Color get onAccent => _dark ? const Color(0xFF251739) : onBrand;
  Color get accentInk => _dark ? accent : const Color(0xFF56359C);
  Color get mutedSurface => _dark ? accentSoft : const Color(0xFFF2F0F7);
  Color get referenceBand => _dark
      ? greenSoft.withValues(alpha: .5)
      : const Color(0xFF20C05C).withValues(alpha: .10);
  Color get cardSurface => _dark ? card : card.withValues(alpha: .82);
  Color get navigationSurface => _dark ? card : card.withValues(alpha: .55);
  Color get navigationBorder => _dark ? line : card.withValues(alpha: .70);
  Color get navigationShadow => const Color(0xFF3C2878).withValues(alpha: .09);
  Color get navigationAccentShadow => previous.withValues(alpha: .35);
  Color get appBarSurface => _dark ? paper : paper.withValues(alpha: .72);
  Color get dialogScrim => _dark
      ? qrInk.withValues(alpha: .54)
      : const Color(0xFF0A141A).withValues(alpha: .45);
  Color get dialogCloseSurface => onBrand.withValues(alpha: .25);
  Color get uploadCloseSurface => const Color(0x36FFFFFF);

  List<BoxShadow> get cardShadows => _dark
      ? [
          BoxShadow(
            color: qrInk.withValues(alpha: .035),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ]
      : [
          BoxShadow(
            color: const Color(0xFF322850).withValues(alpha: .07),
            blurRadius: 3,
            offset: const Offset(0, 1),
          ),
          BoxShadow(
            color: const Color(0xFF322850).withValues(alpha: .04),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ];

  LinearGradient headerGradient([Color? color]) {
    final base = color ?? const Color(0xFF926DDE); // --head
    return LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color.lerp(base, onBrand, .07)!, Color.lerp(base, qrInk, .13)!],
    );
  }

  Color emptyHeader(Color color) => Color.lerp(card, color, .38)!;

  Color get launchInk => _dark ? onBrand : const Color(0xFFA9400B);
  Color get launchSurface => _dark ? orangeSoft : const Color(0xFFFFF0E5);
  Color get captureInk => _dark ? ink : const Color(0xFF893900);
  Color get captureSurface => _dark ? orangeSoft : const Color(0xFFFFF1E6);
  Color get captureBorder => _dark ? line : const Color(0xFFEAB387);
  Color get labNameInk => _dark ? accent : const Color(0xFF6B63A8);
  Color get homeIconInk => _dark ? accent : const Color(0xFF6541A9);
  Color get homeIconSurface => _dark ? accentSoft : const Color(0xFFEEE8FA);
  Color get diaryShortcutInk => _dark ? green : const Color(0xFF166944);
  Color get diaryShortcutSurface => _dark ? greenSoft : const Color(0xFFE1F3EB);
  Color get eventShortcutSurface =>
      _dark ? orangeSoft : const Color(0xFFFFF0E3);
  Color get visitAccent => _dark ? accent : const Color(0xFF7956D9);
  Color get visitTint => _dark ? accentSoft : const Color(0xFFF0E9FF);
  Color get visitEventAccent => _dark ? tourNext : const Color(0xFFC65B17);
  Color get visitEventTint => launchSurface;
  Color get visitEventAction => _dark ? tourNext : const Color(0xFF913B0C);
  Color get visitCompareTint => _dark ? accentSoft : const Color(0xFFF3EEFF);
  Color get medication => _dark ? accent : const Color(0xFF7A4FD0);
  Color get warningInk => _dark ? tourNext : const Color(0xFF963B0C);

  Color get historyHigh => _dark ? red : const Color(0xFFA91D35);
  Color get historyHighSurface => _dark ? redSoft : const Color(0xFFFDECEC);
  Color get historyLow => _dark ? blue : const Color(0xFF184CA0);
  Color get historyLowSurface => _dark ? blueSoft : const Color(0xFFE8F0FE);
  Color get historyHeader => _dark ? accentSoft : const Color(0xFFF7F5FC);
  Color get receivedHistoryHeader =>
      _dark ? accentSoft : const Color(0xFFEEE7FB);
  Color get receivedHistoryHeaderInk => _dark ? ink : const Color(0xFF39245F);
  Color get historyLatestSurface =>
      _dark ? accentSoft : const Color(0xFFFAF7FE);
  Color get trendOk => _dark ? green : const Color(0xFF11804E);
  Color get eventMedication => _dark ? accent : const Color(0xFF6944BE);
  Color get eventIllness => _dark ? trendHigh : const Color(0xFFA33E23);
  Color get eventComplaint => _dark ? red : const Color(0xFF9B3D6D);
  Color get eventMeasurement => _dark ? green : const Color(0xFF25695F);
  Color get eventRangeSurface => _dark ? accentSoft : const Color(0xFFEEE9FF);
  Color get eventRangeBorder => _dark ? accent : const Color(0xFF987BCE);

  Color get profileFilledSurface => _dark ? greenSoft : const Color(0xFFEFF9F1);
  Color get profileFilledBorder => _dark ? green : const Color(0xFFA5D1B3);
  Color get profileFilledStripe => _dark ? green : const Color(0xFF4B9C68);
  Color get profileFilledIconSurface => _dark ? card : const Color(0xFFD9F0E0);
  Color get profileFilledIcon => _dark ? green : const Color(0xFF1E7043);
  Color get profilePartialSurface =>
      _dark ? orangeSoft : const Color(0xFFFFFAE7);
  Color get profilePartialBorder =>
      _dark ? warningInk : const Color(0xFFE3C46B);
  Color get profilePartialStripe =>
      _dark ? warningInk : const Color(0xFFBD9028);
  Color get profilePartialIconSurface => _dark ? card : const Color(0xFFF8EDC2);
  Color get profilePartialIcon => _dark ? warningInk : const Color(0xFF7B550C);
  Color get profilePartialPill => _dark ? card : const Color(0xFFF5E8B7);
  Color get profilePartialPillInk =>
      _dark ? warningInk : const Color(0xFF704C08);
  Color get trendHigh =>
      _dark ? const Color(0xFFFFBB78) : const Color(0xFFAB5300);
  Color get trendLow => _dark ? blue : const Color(0xFF275D9B);
  Color get comparisonTrack =>
      _dark ? Color.lerp(line, accent, .26)! : const Color(0xFFC2BFE7);
  LinearGradient get rangeTrack => _dark
      ? LinearGradient(colors: [line, line])
      : const LinearGradient(colors: [Color(0xFFB4BBE9), Color(0xFFBFC6EF)]);
  LinearGradient get comparisonReference => _dark
      ? LinearGradient(
          colors: [
            Color.lerp(greenSoft, green, .28)!,
            Color.lerp(greenSoft, green, .66)!,
          ],
        )
      : const LinearGradient(colors: [Color(0xFF9FE6B8), Color(0xFF59CB84)]);

  Color get tourScrim => _dark
      ? const Color(0xB3100D1D)
      : const Color(0xFF2E2E34).withValues(alpha: .44);
  Color get tourSurface => _dark
      ? const Color(0xFF252034)
      : const Color(0xFFF9F9FB).withValues(alpha: .93);
  Color get tourBorder =>
      _dark ? const Color(0xFF625669) : const Color(0xFFD1CFD6);
  Color get tourInk => _dark ? onBrand : const Color(0xFF282630);
  Color get tourSecondary => _dark ? const Color(0xFFCEC4DA) : tourInk;
  Color get tourStep => _dark ? tourNext : accent;
  Color get tourPendingStep => _dark ? const Color(0xFF766D81) : line;
  Color get tourButton => _dark ? const Color(0xFF392E4C) : card;
  Color get tourButtonInk => _dark ? onBrand : const Color(0xFF292733);
  Color get tourButtonBorder =>
      _dark ? const Color(0xFF7E6992) : const Color(0xFFCFCBD5);

  static String cssHex(Color color) =>
      '#${(color.toARGB32() & 0xffffff).toRadixString(16).padLeft(6, '0')}';

  // Legacy demo order. New records select named tokens by stable category.
  static const systemColors = [
    bloodGroup,
    metabolismGroup,
    hormoneGroup,
    organGroup,
    immunityGroup,
    tumorGroup,
  ];

  static const light = OrangePalette(
    brightness: Brightness.light,
    paper: Color(0xFFF4F2F9),
    card: onBrand,
    line: Color(0xFFE7E3F0),
    ink: Color(0xFF1C1930),
    secondary: Color(0xFF4A4660),
    muted: Color(0xFF685F78),
    accent: Color(0xFF7C5CE0),
    accentSoft: Color(0xFFF0EDFB),
    orangeSoft: Color(0xFFFFF1E8),
    green: Color(0xFF15803D),
    greenSoft: Color(0xFFE7F8EE),
    red: Color(0xFFDC2626),
    redSoft: Color(0xFFFEE2E2),
    blue: Color(0xFF2563EB),
    blueSoft: Color(0xFFDBEAFE),
  );
  static const dark = OrangePalette(
    brightness: Brightness.dark,
    paper: Color(0xFF17141F),
    card: Color(0xFF24202F),
    line: Color(0xFF494054),
    ink: Color(0xFFF4EFFB),
    secondary: Color(0xFFD0C7DD),
    muted: Color(0xFFB1A5C0),
    accent: Color(0xFFB49AFF),
    accentSoft: Color(0xFF36294F),
    orangeSoft: Color(0xFF42291F),
    green: Color(0xFF87D7A5),
    greenSoft: Color(0xFF203C2B),
    red: Color(0xFFFFAAA9),
    redSoft: Color(0xFF49262F),
    blue: Color(0xFF9ABEFF),
    blueSoft: Color(0xFF243550),
  );
  static OrangePalette of(BuildContext context) =>
      Theme.of(context).extension<OrangePalette>()!;

  @override
  OrangePalette copyWith() => this;

  @override
  OrangePalette lerp(OrangePalette? other, double t) {
    if (other == null) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    return OrangePalette(
      brightness: t < .5 ? brightness : other.brightness,
      paper: c(paper, other.paper),
      card: c(card, other.card),
      line: c(line, other.line),
      ink: c(ink, other.ink),
      secondary: c(secondary, other.secondary),
      muted: c(muted, other.muted),
      accent: c(accent, other.accent),
      accentSoft: c(accentSoft, other.accentSoft),
      orangeSoft: c(orangeSoft, other.orangeSoft),
      green: c(green, other.green),
      greenSoft: c(greenSoft, other.greenSoft),
      red: c(red, other.red),
      redSoft: c(redSoft, other.redSoft),
      blue: c(blue, other.blue),
      blueSoft: c(blueSoft, other.blueSoft),
    );
  }
}

/// CSS angles start at the top. The gradient line spans the box's projection.
class _CssGradientAngle extends GradientTransform {
  const _CssGradientAngle(this.degrees);
  final double degrees;

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) {
    final angle = (degrees - 90) * math.pi / 180;
    final width = bounds.width;
    final length =
        width * math.cos(angle).abs() + bounds.height * math.sin(angle).abs();
    final center = bounds.center;
    final scale = width == 0 ? 1.0 : length / width;
    return Matrix4.identity()
      ..translateByDouble(center.dx, center.dy, 0, 1)
      ..rotateZ(angle)
      ..scaleByDouble(scale, scale, 1, 1)
      ..translateByDouble(-center.dx, -center.dy, 0, 1);
  }
}
