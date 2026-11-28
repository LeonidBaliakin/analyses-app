import '../../../../l10n/generated/app_localizations.dart';
import '../../../../presentation/context_chart_data.dart';
import '../../../../presentation/demo_catalog.dart';

/// Source VALID descriptions apply only to DemoSystem. This projection does
/// not compute expiry, deadlines or reminders for confirmed medical records.
final class DemoSystemGuidance {
  const DemoSystemGuidance(this.duration, this.details, this.lastSample);
  final String duration, details;
  final String? lastSample;
}

DemoSystemGuidance? demoSystemGuidance(AppLocalizations l, DemoSystem system) {
  final String duration, details;
  switch (system.id) {
    case 1:
    case 12:
    case 15:
      duration = l.resultUIValidityFourteenDays;
      details = l.resultUIValidityCommon;
    case 8:
    case 9:
      duration = l.resultUIValidityFourteenDays;
      details = l.resultUIValidityBiochemistry;
    case 14:
      duration = l.resultUIValidityMonth;
      details = l.resultUIValidityInfections;
    default:
      return null;
  }
  final samples =
      system.results.map((r) => r.current).whereType<DemoPoint>().toList()
        ..sort(
          (a, b) =>
              demoCalendarDate(b.date).compareTo(demoCalendarDate(a.date)),
        );
  return DemoSystemGuidance(duration, details, samples.firstOrNull?.date);
}

String? demoAlsoSpecialties(AppLocalizations l, int systemId) =>
    switch (systemId) {
      0 => l.resultUIAlso0,
      1 || 11 => l.resultUIAlsoAlmostAll,
      2 => l.resultUIAlso2,
      3 => l.resultUIAlso3,
      5 => l.resultUIAlso5,
      6 => l.resultUIAlso6,
      7 => l.resultUIAlso7,
      8 => l.resultUIAlso8,
      9 => l.resultUIAlso9,
      10 => l.resultUIAlso10,
      12 => l.resultUIAlso12,
      13 => l.resultUIAlso13,
      14 => l.resultUIAlso14,
      15 => l.resultUIAlso15,
      _ => null,
    };
