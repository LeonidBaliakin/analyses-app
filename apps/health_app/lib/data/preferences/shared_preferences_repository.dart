import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../features/settings/settings.dart';

final class SharedPreferencesRepository implements PreferencesRepository {
  SharedPreferencesRepository(this._preferences);

  static const storageKey = 'analyses.preferences.v1';
  final SharedPreferencesAsync _preferences;

  @override
  Future<AppPreferences> read() async {
    final value = await _preferences.getString(storageKey);
    if (value == null) return const AppPreferences();
    final decoded = jsonDecode(value);
    if (decoded is! Map<String, dynamic> ||
        !AppLanguage.values.any((item) => item.name == decoded['language']) ||
        !AppThemeMode.values.any((item) => item.name == decoded['themeMode']) ||
        (decoded.containsKey('introductionCompleted') &&
            decoded['introductionCompleted'] is! bool) ||
        (decoded.containsKey('chartVisibility') &&
            (decoded['chartVisibility'] is! Map ||
                (decoded['chartVisibility'] as Map).values.any(
                  (v) => v is! bool,
                ))) ||
        (decoded.containsKey('uiSelections') &&
            (decoded['uiSelections'] is! Map ||
                (decoded['uiSelections'] as Map).values.any(
                  (v) => v is! List || v.any((id) => id is! String),
                )))) {
      throw const FormatException('Invalid preferences');
    }
    return AppPreferences(
      language: AppLanguage.values.byName(decoded['language'] as String),
      themeMode: AppThemeMode.values.byName(decoded['themeMode'] as String),
      introductionCompleted: decoded['introductionCompleted'] as bool? ?? false,
      uiSelections: Map.unmodifiable({
        for (final entry in (decoded['uiSelections'] as Map? ?? {}).entries)
          entry.key as String: List<String>.unmodifiable(
            (entry.value as List).cast<String>(),
          ),
      }),
      chartVisibility: Map.unmodifiable(
        Map<String, bool>.from(decoded['chartVisibility'] as Map? ?? {}),
      ),
    );
  }

  @override
  Future<void> write(AppPreferences preferences) => _preferences.setString(
    storageKey,
    jsonEncode({
      'language': preferences.language.name,
      'themeMode': preferences.themeMode.name,
      'introductionCompleted': preferences.introductionCompleted,
      'chartVisibility': preferences.chartVisibility,
      'uiSelections': preferences.uiSelections,
    }),
  );
}

final class PreferencesExampleContactsStore implements ExampleContactsStore {
  const PreferencesExampleContactsStore(this._preferences);

  static const storageKey = 'analyses.example.contacts.v1';
  final SharedPreferencesAsync _preferences;

  @override
  Future<ExampleContacts?> read() async {
    final value = await _preferences.getString(storageKey);
    if (value == null) return null;
    final data = jsonDecode(value) as Map<String, dynamic>;
    return (
      name: data['name'] as String,
      phone: data['phone'] as String,
      email: data['email'] as String,
    );
  }

  @override
  Future<void> save(ExampleContacts contacts) => _preferences.setString(
    storageKey,
    jsonEncode({
      'name': contacts.name,
      'phone': contacts.phone,
      'email': contacts.email,
    }),
  );
}

final class PreferencesSupportDraftStore implements SupportDraftStore {
  const PreferencesSupportDraftStore(this.preferences);
  final SharedPreferencesAsync preferences;

  @override
  Future<SupportDraft?> read(String key) async {
    final value = await preferences.getString(key);
    if (value == null) return null;
    final data = jsonDecode(value) as Map<String, dynamic>;
    return (
      topic: data['topic'] as String,
      message: data['message'] as String,
      contact: data['contact'] as String,
    );
  }

  @override
  Future<void> save(String key, SupportDraft draft) => preferences.setString(
    key,
    jsonEncode({
      'topic': draft.topic,
      'message': draft.message,
      'contact': draft.contact,
    }),
  );
}
