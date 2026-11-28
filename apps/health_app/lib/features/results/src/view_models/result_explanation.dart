import '../../../../l10n/generated/app_localizations.dart';

/// Original prototype reference texts, not a model inference or a diagnosis.
final class ResultExplanation {
  const ResultExplanation(this.what, this.why, this.influences);
  final String what, why, influences;
}

ResultExplanation? resultExplanation(AppLocalizations l, String sourceName) {
  final candidates = <String, ResultExplanation>{
    r'^Лейкоциты': ResultExplanation(
      l.resultUIExplain0What,
      l.resultUIExplain0Why,
      l.resultUIExplain0Influences,
    ),
    r'^Нейтрофилы': ResultExplanation(
      l.resultUIExplain1What,
      l.resultUIExplain1Why,
      l.resultUIExplain1Influences,
    ),
    r'^Моноциты': ResultExplanation(
      l.resultUIExplain2What,
      l.resultUIExplain2Why,
      l.resultUIExplain2Influences,
    ),
    r'^Эозинофилы': ResultExplanation(
      l.resultUIExplain3What,
      l.resultUIExplain3Why,
      l.resultUIExplain3Influences,
    ),
    r'^Лимфоциты': ResultExplanation(
      l.resultUIExplain4What,
      l.resultUIExplain4Why,
      l.resultUIExplain4Influences,
    ),
    r'^(Гематокрит|Эритроциты|Гемоглобин)': ResultExplanation(
      l.resultUIExplain5What,
      l.resultUIExplain5Why,
      l.resultUIExplain5Influences,
    ),
    r'^Глюкоза': ResultExplanation(
      l.resultUIExplain6What,
      l.resultUIExplain6Why,
      l.resultUIExplain6Influences,
    ),
    r'^HbA1c': ResultExplanation(
      l.resultUIExplain7What,
      l.resultUIExplain7Why,
      l.resultUIExplain7Influences,
    ),
    r'^Инсулин': ResultExplanation(
      l.resultUIExplain8What,
      l.resultUIExplain8Why,
      l.resultUIExplain8Influences,
    ),
    r'^HOMA-IR': ResultExplanation(
      l.resultUIExplain9What,
      l.resultUIExplain9Why,
      l.resultUIExplain9Influences,
    ),
    r'ЛПНП': ResultExplanation(
      l.resultUIExplain10What,
      l.resultUIExplain10Why,
      l.resultUIExplain10Influences,
    ),
    r'ЛПВП': ResultExplanation(
      l.resultUIExplain11What,
      l.resultUIExplain11Why,
      l.resultUIExplain11Influences,
    ),
    r'не-ЛПВП|Холестерин общий': ResultExplanation(
      l.resultUIExplain12What,
      l.resultUIExplain12Why,
      l.resultUIExplain12Influences,
    ),
    r'^Триглицериды': ResultExplanation(
      l.resultUIExplain13What,
      l.resultUIExplain13Why,
      l.resultUIExplain13Influences,
    ),
    r'^Железо': ResultExplanation(
      l.resultUIExplain14What,
      l.resultUIExplain14Why,
      l.resultUIExplain14Influences,
    ),
    r'^Ферритин': ResultExplanation(
      l.resultUIExplain15What,
      l.resultUIExplain15Why,
      l.resultUIExplain15Influences,
    ),
    r'IgE|IgG': ResultExplanation(
      l.resultUIExplain16What,
      l.resultUIExplain16Why,
      l.resultUIExplain16Influences,
    ),
    r'^Мочевая кислота': ResultExplanation(
      l.resultUIExplain17What,
      l.resultUIExplain17Why,
      l.resultUIExplain17Influences,
    ),
  };
  for (final e in candidates.entries) {
    if (RegExp(e.key).hasMatch(sourceName)) {
      return e.value;
    }
  }
  return null;
}

String resultSpecialtyLabel(AppLocalizations l, String sourceName) =>
    switch (sourceName) {
      'терапевт' => l.resultUISpecialtyPhysician,
      'эндокринолог' => l.resultUISpecialtyEndocrinologist,
      'гематолог' => l.resultUISpecialtyHaematologist,
      'кардиолог' => l.resultUISpecialtyCardiologist,
      'гастроэнтеролог' => l.resultUISpecialtyGastroenterologist,
      'гинеколог' => l.resultUISpecialtyGynaecologist,
      'нефролог' => l.resultUISpecialtyNephrologist,
      'аллерголог-иммунолог' => l.resultUISpecialtyAllergist,
      'уролог' => l.resultUISpecialtyUrologist,
      'инфекционист' => l.resultUISpecialtyInfectious,
      'ревматолог' => l.resultUISpecialtyRheumatologist,
      'онколог' => l.resultUISpecialtyOncologist,
      _ => sourceName,
    };
