import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_app/data/reports/history_pdf.dart';
import 'package:health_app/features/history/history.dart';
import 'package:medical_domain/medical_domain.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('app.analyses.health_app/pdf_export');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final day = CalendarDate(2026, 12, 5);
  final report = HistoryPrintSnapshot(
    rows: const [],
    dates: [day],
    events: const [],
    period: ReportPeriod(day, day),
    isDemo: true,
  );

  setUp(() {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() {
      debugDefaultTargetPlatformOverride = null;
      messenger.setMockMethodCallHandler(channel, null);
    });
  });

  test(
    'Android save sends the generated PDF to the system destination picker',
    () async {
      messenger.setMockMethodCallHandler(channel, (call) async {
        expect(call.method, 'savePdf');
        final arguments = call.arguments as Map<Object?, Object?>;
        expect(arguments['filename'], 'analysis-history.pdf');
        final bytes = arguments['bytes']! as Uint8List;
        expect(ascii.decode(bytes.take(4).toList()), '%PDF');
        return true;
      });

      expect(await exportHistoryPdf(report, 'en', false), isTrue);
    },
  );

  test('Android picker cancellation returns false', () async {
    messenger.setMockMethodCallHandler(channel, (call) async => false);

    expect(await exportHistoryPdf(report, 'en', false), isFalse);
  });
}
