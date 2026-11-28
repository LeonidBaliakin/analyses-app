import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:health_app/features/settings/settings.dart';

import '../support/memory_preferences_repository.dart';

void main() {
  test('restores preferences after recreating the ViewModel', () async {
    final repository = MemoryPreferencesRepository();
    final first = SettingsViewModel(repository: repository);
    await first.load();
    await first.setLanguage(AppLanguage.ru);
    await first.setThemeMode(AppThemeMode.dark);
    first.dispose();

    final second = SettingsViewModel(repository: repository);
    addTearDown(second.dispose);
    await second.load();
    expect(second.preferences.language, AppLanguage.ru);
    expect(second.preferences.themeMode, AppThemeMode.dark);
  });

  test('failed write retains the saved value and allows retry', () async {
    final repository = MemoryPreferencesRepository()..failWrite = true;
    final model = SettingsViewModel(repository: repository);
    addTearDown(model.dispose);
    await model.setThemeMode(AppThemeMode.dark);
    expect(model.error, SettingsError.save);
    expect(model.preferences.themeMode, AppThemeMode.system);
    repository.failWrite = false;
    await model.setThemeMode(AppThemeMode.dark);
    expect(model.error, isNull);
    expect(model.preferences.themeMode, AppThemeMode.dark);
  });

  test('failed read uses defaults and can be retried', () async {
    final repository = MemoryPreferencesRepository()
      ..failRead = true
      ..value = const AppPreferences(language: AppLanguage.en);
    final model = SettingsViewModel(repository: repository);
    addTearDown(model.dispose);
    await model.load();
    expect(model.error, SettingsError.load);
    expect(model.preferences.language, AppLanguage.system);
    repository.failRead = false;
    await model.load();
    expect(model.preferences.language, AppLanguage.en);
    expect(model.error, isNull);
  });

  test(
    'queues independent updates without overwriting successful choices',
    () async {
      final repository = MemoryPreferencesRepository()
        ..writeGate = Completer<void>();
      final model = SettingsViewModel(repository: repository);
      addTearDown(model.dispose);
      final language = model.setLanguage(AppLanguage.ru);
      final theme = model.setThemeMode(AppThemeMode.dark);
      final chart = model.saveChartVisibility({'layer.med': false});
      final systems = model.setUiSelection('summary.systems', ['1', '5']);
      final tests = model.setUiSelection('result.tests', ['0-1']);
      final introduction = model.completeIntroduction();
      await Future<void>.delayed(Duration.zero);
      expect(model.isBusy, isTrue);
      expect(repository.writes, 1);
      repository.writeGate!.complete();
      await Future.wait([language, theme, chart, systems, tests, introduction]);
      expect(model.isBusy, isFalse);
      expect(model.preferences.language, AppLanguage.ru);
      expect(model.preferences.themeMode, AppThemeMode.dark);
      expect(model.preferences.chartVisibility, {'layer.med': false});
      expect(model.preferences.uiSelections, {
        'summary.systems': ['1', '5'],
        'result.tests': ['0-1'],
      });
      expect(model.preferences.introductionCompleted, isTrue);
      final restarted = SettingsViewModel(repository: repository);
      addTearDown(restarted.dispose);
      await restarted.load();
      expect(
        restarted.preferences.uiSelections,
        model.preferences.uiSelections,
      );
      expect(restarted.preferences.themeMode, AppThemeMode.dark);
    },
  );

  test('rapid toggles retain different identifiers after restart', () async {
    final repository = MemoryPreferencesRepository()
      ..writeGate = Completer<void>();
    final model = SettingsViewModel(repository: repository);
    addTearDown(model.dispose);
    final first = model.toggleUiSelection('result.tests', '0-1');
    final second = model.toggleUiSelection('result.tests', '0-2');
    await Future<void>.delayed(Duration.zero);
    expect(repository.writes, 1);
    repository.writeGate!.complete();
    expect(await first, isTrue);
    expect(await second, isTrue);
    expect(model.preferences.uiSelections['result.tests'], ['0-1', '0-2']);
    final restarted = SettingsViewModel(repository: repository);
    addTearDown(restarted.dispose);
    await restarted.load();
    expect(restarted.preferences.uiSelections['result.tests'], ['0-1', '0-2']);
  });

  test('rapid double toggle removes the identifier', () async {
    final repository = MemoryPreferencesRepository()
      ..writeGate = Completer<void>();
    final model = SettingsViewModel(repository: repository);
    addTearDown(model.dispose);
    final first = model.toggleUiSelection('result.doctors', '0-1');
    final second = model.toggleUiSelection('result.doctors', '0-1');
    await Future<void>.delayed(Duration.zero);
    expect(repository.writes, 1);
    repository.writeGate!.complete();
    expect(await first, isTrue);
    expect(await second, isTrue);
    expect(model.preferences.uiSelections['result.doctors'], isEmpty);
    expect(repository.value.uiSelections['result.doctors'], isEmpty);
  });

  test('selection failure preserves stored choices and retries current identifiers', () async {
    final repository = MemoryPreferencesRepository();
    final model = SettingsViewModel(repository: repository);
    addTearDown(model.dispose);
    await model.setUiSelection('summary.systems', ['0']);
    repository.failWrite = true;
    expect(await model.setUiSelection('summary.systems', ['1']), isFalse);
    expect(model.preferences.uiSelections['summary.systems'], ['0']);
    repository.failWrite = false;
    final ids = ['1', '1', '', '2'];
    final pending = model.setUiSelection('summary.systems', ids);
    ids.add('99');
    expect(await pending, isTrue);
    expect(model.preferences.uiSelections['summary.systems'], ['1', '2']);
    expect(await model.setUiSelection('summary.systems', []), isTrue);
    expect(
      model.preferences.uiSelections.containsKey('summary.systems'),
      isTrue,
    );
    expect(model.preferences.uiSelections['summary.systems'], isEmpty);
  });

  test(
    'disposal stops notifications and skips queued operations not started',
    () async {
      final repository = MemoryPreferencesRepository()
        ..writeGate = Completer<void>();
      final model = SettingsViewModel(repository: repository);
      var notifications = 0;
      model.addListener(() => notifications++);
      final first = model.setLanguage(AppLanguage.ru);
      final second = model.setUiSelection('result.tests', ['0-1']);
      await Future<void>.delayed(Duration.zero);
      expect(repository.writes, 1);
      model.dispose();
      repository.writeGate!.complete();
      await first;
      expect(await second, isFalse);
      expect(notifications, 1);
      expect(repository.writes, 1);
    },
  );
  test(
    'batch plan merge waits for pending toggle and keeps existing IDs',
    () async {
      final repository = MemoryPreferencesRepository()
        ..writeGate = Completer<void>();
      final model = SettingsViewModel(repository: repository);
      addTearDown(model.dispose);
      final first = model.toggleUiSelection('result.tests', '0-1');
      final ids = ['0-2', '0-3'];
      final second = model.addUiSelection('result.tests', ids);
      ids.clear();
      await Future<void>.delayed(Duration.zero);
      repository.writeGate!.complete();
      expect(await first, isTrue);
      expect(await second, isTrue);
      expect(model.preferences.uiSelections['result.tests'], [
        '0-1',
        '0-2',
        '0-3',
      ]);
    },
  );
}
