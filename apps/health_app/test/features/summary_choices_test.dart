import 'package:flutter_test/flutter_test.dart';
import 'package:health_app/features/summary/summary.dart';

void main() {
  test(
    'presets, partial group controls and empty restoration are distinct',
    () async {
      Set<int>? stored;
      final model = SummaryViewModel(
        systemIds: [0, 1, 2, 3],
        saveSelection: (ids) async {
          stored = ids;
          return true;
        },
      );
      addTearDown(model.dispose);
      model.selectPreset(
        SummaryPreset.withData,
        withData: {0, 2},
        outsideRange: {2},
      );
      expect(model.visible, {0, 2});
      model.toggleWholeSection([0, 1]);
      expect(model.visible, {0, 1, 2});
      model.toggleSection([0, 1]);
      expect(model.visible, {2});
      model.selectPreset(
        SummaryPreset.outsideRange,
        withData: {0, 2},
        outsideRange: {2, 99},
      );
      expect(model.visible, {2});
      model.selectPreset(
        SummaryPreset.none,
        withData: {0, 2},
        outsideRange: {2},
      );
      await model.selectionsSettled;
      final restored = SummaryViewModel(
        systemIds: [0, 1, 2, 3],
        initialVisible: stored,
      );
      addTearDown(restored.dispose);
      expect(restored.visible, isEmpty);
      model.selectPreset(
        SummaryPreset.all,
        withData: {0, 2},
        outsideRange: {2},
      );
      expect(model.visible, {0, 1, 2, 3});
    },
  );

  test(
    'failed choice can retry; stale failure cannot hide later success',
    () async {
      var attempt = 0;
      final model = SummaryViewModel(saveSelection: (_) async => ++attempt > 1);
      addTearDown(model.dispose);
      model.selectSystems({1});
      await model.selectionsSettled;
      expect(model.selectionSaveFailed, isTrue);
      model.retrySelectionSave();
      await model.selectionsSettled;
      expect(model.selectionSaveFailed, isFalse);
      model.selectSystems({1, 2});
      model.selectSystems({2, 3});
      await model.selectionsSettled;
      expect(model.visible, {2, 3});
      expect(model.selectionSaveFailed, isFalse);
    },
  );

  test(
    'HTML aliases find source names without changing medical identifiers',
    () {
      expect(SummarySearch.matches('Глюкоза', 'сахар'), isTrue);
      expect(SummarySearch.matches('25(OH) витамин D', 'vitamin d'), isTrue);
      expect(SummarySearch.matches('ЛПНП', 'LDL'), isTrue);
      expect(SummarySearch.matches('Ферритин', 'железо'), isTrue);
      expect(SummarySearch.matches('ТТГ', 'tsh'), isTrue);
      expect(SummarySearch.matches('Алат', 'alt'), isTrue);
      expect(SummarySearch.matches('Креатинин', 'сахар'), isFalse);
      expect(SummarySearch.highlights('  Глюкоза в плазме', 'сахар'), [(2, 9)]);
    },
  );
}
