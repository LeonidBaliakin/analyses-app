import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_app/features/capture/capture.dart';
import 'package:health_app/features/summary/summary.dart';
import 'package:health_app/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medical_domain/medical_domain.dart';

final l = lookupAppLocalizations(const Locale('en'));

HomeMeasurement measurement(
  String id,
  DiaryPressurePart part,
  String value, {
  int day = 3,
}) => HomeMeasurement(
  id: id,
  profileId: 'test-profile',
  name: part == DiaryPressurePart.systolic ? l.diarySystolic : l.diaryDiastolic,
  value: SourceValue(value, ResultValueKind.numeric),
  source: diarySource(DiaryKind.pressure),
  date: CalendarDate(2026, 12, day),
  unit: 'mmHg',
);

void main() {
  test('keeps repeated pressure pairs distinct and does not guess older ambiguous pairs', () {
    final p = DiaryPressurePart.values;
    final readings = homeDiarySeries([
      measurement('new-a${p[0].suffix}', p[0], '120'),
      measurement('new-b${p[1].suffix}', p[1], '82'),
      measurement('new-b${p[0].suffix}', p[0], '124'),
      measurement('new-a${p[1].suffix}', p[1], '78'),
      measurement('legacy-one', p[0], '121', day: 2),
      measurement('legacy-two', p[0], '122', day: 2),
      measurement('legacy-three', p[1], '81', day: 2),
    ], l);
    final pressure = readings.first;
    expect(pressure.title, l.diaryPressure);
    expect(
      pressure.readings
          .map((row) => '${row.primary.raw}/${row.secondary!.raw}')
          .toSet(),
      {'120/78', '124/82'},
    );
    expect(
      readings
          .skip(1)
          .expand((s) => s.readings)
          .every((r) => r.secondary == null),
      isTrue,
    );
  });

  testWidgets('pressure shows one current pair with a two-series legend', (
    tester,
  ) async {
    final p = DiaryPressurePart.values;
    final series = homeDiarySeries([
      measurement('first${p[0].suffix}', p[0], '120', day: 2),
      measurement('first${p[1].suffix}', p[1], '79', day: 2),
      measurement('second${p[0].suffix}', p[0], '123'),
      measurement('second${p[1].suffix}', p[1], '81'),
    ], l).single;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: HomeDiaryPreview(series: series)),
      ),
    );
    expect(find.text('123/81 mmHg'), findsOneWidget);
    expect(find.text('Systolic'), findsOneWidget);
    expect(find.text('Diastolic'), findsOneWidget);
  });
}
