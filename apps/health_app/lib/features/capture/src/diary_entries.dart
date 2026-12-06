import 'package:flutter/widgets.dart' show Locale;
import 'package:medical_domain/medical_domain.dart';

import '../../../l10n/generated/app_localizations.dart';

enum DiaryKind { glucose, pressure, sleep }

String diarySource(DiaryKind kind) => 'orange-of-health:diary:${kind.name}';

enum DiaryPressurePart {
  systolic('-diary-systolic'),
  diastolic('-diary-diastolic');

  const DiaryPressurePart(this.suffix);
  final String suffix;

  static DiaryPressurePart? of(HomeMeasurement entry) {
    if (entry.source != diarySource(DiaryKind.pressure) ||
        entry.unit != 'mmHg') {
      return null;
    }
    for (final part in values) {
      if (entry.id.endsWith(part.suffix)) return part;
    }
    for (final locale in const [Locale('en'), Locale('ru')]) {
      final labels = lookupAppLocalizations(locale);
      if (entry.name == labels.diarySystolic) return systolic;
      if (entry.name == labels.diaryDiastolic) return diastolic;
    }
    return null;
  }

  String pairId(String id) =>
      id.endsWith(suffix) ? id.substring(0, id.length - suffix.length) : '';
}
