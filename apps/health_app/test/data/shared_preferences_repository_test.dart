import 'package:flutter_test/flutter_test.dart';
import 'package:health_app/data/preferences/location_repository.dart';
import 'package:health_app/data/preferences/shared_preferences_repository.dart';
import 'package:health_app/features/settings/settings.dart';
import 'package:health_app/platform/device_access.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakePreferences implements SharedPreferencesAsync {
  final values = <String, String>{};

  @override
  Future<String?> getString(String key) async => values[key];

  @override
  Future<void> setString(String key, String value) async {
    values[key] = value;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('example account writes compose and reopen without copying contacts to preferences', () async {
    final storage = FakePreferences();
    SettingsViewModel open() => SettingsViewModel(
      repository: SharedPreferencesRepository(storage),
      exampleContactsStore: PreferencesExampleContactsStore(storage),
    );
    final settings = open();
    addTearDown(settings.dispose);
    await settings.load();
    expect(settings.exampleContacts.name, 'Алексей');
    await Future.wait([
      settings.updateExampleContacts(name: 'Тестовый контакт'),
      settings.updateExampleContacts(email: 'demo@example.test'),
      settings.updateExampleContacts(phone: ''),
      settings.toggleUiSelection(
        SettingsViewModel.exampleChannelSelection,
        'max',
      ),
      settings.toggleUiSelection(
        SettingsViewModel.exampleChannelSelection,
        'push',
      ),
    ]);
    final reopened = open();
    addTearDown(reopened.dispose);
    await reopened.load();
    expect(reopened.exampleContacts, (
      name: 'Тестовый контакт',
      phone: '',
      email: 'demo@example.test',
    ));
    expect(reopened.preferences.uiSelections, {
      SettingsViewModel.exampleChannelSelection: ['max', 'push'],
    });
    expect(
      storage.values[SharedPreferencesRepository.storageKey],
      isNot(contains('demo@example.test')),
    );
  });

  test(
    'the example address persists separately from the live address',
    () async {
      final storage = FakePreferences();
      final live = SharedPreferencesLocationRepository(storage);
      final example = SharedPreferencesLocationRepository.example(storage);
      await live.write(const DeviceLocation(address: 'Synthetic live address'));
      expect(await example.read(), isNull);
      await example.write(
        const DeviceLocation(address: 'Synthetic demo address'),
      );

      expect((await live.read())?.address, 'Synthetic live address');
      final reopened = SharedPreferencesLocationRepository.example(storage);
      expect((await reopened.read())?.address, 'Synthetic demo address');
    },
  );

  test('round trips both choices through one persistent value', () async {
    final storage = FakePreferences();
    await SharedPreferencesRepository(storage).write(
      const AppPreferences(
        language: AppLanguage.ru,
        themeMode: AppThemeMode.dark,
        introductionCompleted: true,
        chartVisibility: {'layer.med': false, 'profile.weight': true},
        uiSelections: {
          'summary.systems': <String>[],
          'result.tests': ['0-1'],
          'directory.city': ['voronezh'],
        },
      ),
    );
    final result = await SharedPreferencesRepository(storage).read();
    expect(result.language, AppLanguage.ru);
    expect(result.themeMode, AppThemeMode.dark);
    expect(result.introductionCompleted, isTrue);
    expect(result.chartVisibility, {
      'layer.med': false,
      'profile.weight': true,
    });
    expect(result.uiSelections, {
      'summary.systems': <String>[],
      'result.tests': ['0-1'],
      'directory.city': ['voronezh'],
    });
    expect(
      () => result.uiSelections['result.tests']!.add('new'),
      throwsUnsupportedError,
    );
    expect(storage.values.keys, [SharedPreferencesRepository.storageKey]);
  });

  test('missing preferences follow the system', () async {
    final result = await SharedPreferencesRepository(FakePreferences()).read();
    expect(result.language, AppLanguage.system);
    expect(result.themeMode, AppThemeMode.system);
    expect(result.introductionCompleted, isFalse);
    expect(result.chartVisibility, isEmpty);
    expect(result.uiSelections, isEmpty);
  });

  test('existing appearance preferences start the introduction once', () async {
    final storage = FakePreferences();
    storage.values[SharedPreferencesRepository.storageKey] =
        '{"language":"ru","themeMode":"dark"}';
    final result = await SharedPreferencesRepository(storage).read();
    expect(result.language, AppLanguage.ru);
    expect(result.themeMode, AppThemeMode.dark);
    expect(result.introductionCompleted, isFalse);
  });

  test(
    'malformed or unsupported stored values report a recoverable error',
    () async {
      final storage = FakePreferences();
      final repository = SharedPreferencesRepository(storage);
      for (final value in [
        '{"language":"ru","themeMode":"dark","chartVisibility":{"layer.med":"false"}}',
        '{"language":"ru","themeMode":"dark","uiSelections":{"summary.systems":[1]}}',
        '{"language":"ru","themeMode":"dark","uiSelections":{"summary.systems":true}}',
        '{"language":"ru","themeMode":"dark","uiSelections":[]}',
        '{',
        '[]',
        '{}',
        '{"language":"fr","themeMode":"dark"}',
        '{"language":"ru","themeMode":null}',
        '{"language":"ru","themeMode":"dark","introductionCompleted":"true"}',
      ]) {
        storage.values[SharedPreferencesRepository.storageKey] = value;
        await expectLater(repository.read(), throwsFormatException);
      }
    },
  );
}
