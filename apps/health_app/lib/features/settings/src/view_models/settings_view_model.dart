import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/app_preferences.dart';
import '../models/example_contacts.dart';
import '../models/preferences_repository.dart';

enum SettingsError { load, save }

final class SettingsViewModel extends ChangeNotifier {
  SettingsViewModel({required this._repository, this._exampleContactsStore});

  final PreferencesRepository _repository;
  final ExampleContactsStore? _exampleContactsStore;
  static const exampleChannelSelection = 'example.notificationChannels';
  ExampleContacts _exampleContacts = (
    name: 'Алексей',
    phone: '+7 (921) 000-00-00',
    email: '',
  );
  ExampleContacts get exampleContacts => _exampleContacts;
  SettingsError? _exampleContactsError;
  SettingsError? get exampleContactsError => _exampleContactsError;
  AppPreferences _preferences = const AppPreferences();
  AppPreferences get preferences => _preferences;
  int _pendingCount = 0;
  bool get isBusy => _pendingCount > 0;
  SettingsError? _error;
  SettingsError? get error => _error;
  bool _disposed = false;
  Future<void> _pending = Future.value();

  /// Applies each update to the latest successfully stored snapshot. Capturing
  /// a copy before an earlier write completes would lose independent choices.
  Future<bool> _queue(Future<bool> Function() operation) {
    if (_disposed) return Future.value(false);
    final completer = Completer<bool>();
    final wasBusy = isBusy;
    _pendingCount++;
    if (!wasBusy) _notify();
    _pending = _pending.then((_) async {
      try {
        completer.complete(_disposed ? false : await operation());
      } catch (_) {
        // The queue remains usable after a failed adapter operation.
        _error = SettingsError.save;
        completer.complete(false);
      } finally {
        _pendingCount--;
        _notify();
      }
    });
    return completer.future;
  }

  Future<void> get settled => _pending;

  Future<void> load() async {
    await _queue(() async {
      try {
        _preferences = await _repository.read();
        _error = null;
        return true;
      } catch (_) {
        _error = SettingsError.load;
        return false;
      }
    });
    if (_exampleContactsStore != null) await loadExampleContacts();
  }

  Future<bool> loadExampleContacts() => _queue(() async {
    try {
      _exampleContacts =
          await _exampleContactsStore?.read() ?? _exampleContacts;
      _exampleContactsError = null;
      return true;
    } catch (_) {
      _exampleContactsError = SettingsError.load;
      return false;
    }
  });

  Future<bool> updateExampleContacts({
    String? name,
    String? phone,
    String? email,
  }) {
    if (_disposed || _exampleContactsError == SettingsError.load) {
      return Future.value(false);
    }
    final contacts = _exampleContacts = (
      name: name ?? _exampleContacts.name,
      phone: phone ?? _exampleContacts.phone,
      email: email ?? _exampleContacts.email,
    );
    return _queue(() async {
      try {
        await _exampleContactsStore?.save(contacts);
        _exampleContactsError = null;
        return true;
      } catch (_) {
        _exampleContactsError = SettingsError.save;
        return false;
      }
    });
  }

  Future<void> setLanguage(AppLanguage language) async {
    await _save((current) => current.copyWith(language: language));
  }

  Future<void> setThemeMode(AppThemeMode mode) async {
    await _save((current) => current.copyWith(themeMode: mode));
  }

  Future<bool> saveChartVisibility(Map<String, bool> values) {
    final snapshot = Map<String, bool>.unmodifiable(values);
    return _save((current) => current.copyWith(chartVisibility: snapshot));
  }

  /// Stores identifiers, never medical source data, in device preferences.
  Future<bool> setUiSelection(String key, Iterable<String> ids) {
    if (key.trim().isEmpty) return Future.value(false);
    final snapshot = ids.where((id) => id.isNotEmpty).toSet().toList()..sort();
    return _save(
      (current) => current.copyWith(
        uiSelections: Map.unmodifiable({
          ...current.uiSelections,
          key: List<String>.unmodifiable(snapshot),
        }),
      ),
    );
  }

  /// Stores related ordered UI choices in a single preferences write.
  Future<bool> setOrderedUiSelections(Map<String, Iterable<String>> values) {
    final snapshot = {
      for (final entry in values.entries)
        entry.key: List<String>.unmodifiable(
          entry.value.where((id) => id.isNotEmpty).toSet(),
        ),
    };
    return _save(
      (current) => current.copyWith(
        uiSelections: Map.unmodifiable({...current.uiSelections, ...snapshot}),
      ),
    );
  }

  Future<bool> addUiSelection(String key, Iterable<String> ids) {
    final snapshot = ids.where((id) => id.isNotEmpty).toSet();
    if (key.trim().isEmpty) return Future.value(false);
    return _save((current) {
      final merged = {...?current.uiSelections[key], ...snapshot}.toList()
        ..sort();
      return current.copyWith(
        uiSelections: Map.unmodifiable({
          ...current.uiSelections,
          key: List<String>.unmodifiable(merged),
        }),
      );
    });
  }

  /// Resolves the toggle when its queued turn starts, so rapid commands for
  /// the same set compose against the latest successfully persisted choices.
  Future<bool> toggleUiSelection(String key, String id) {
    if (key.trim().isEmpty || id.isEmpty) return Future.value(false);
    return _save((current) {
      final selected = current.uiSelections[key]?.toSet() ?? <String>{};
      if (!selected.remove(id)) selected.add(id);
      final ids = selected.toList()..sort();
      return current.copyWith(
        uiSelections: Map.unmodifiable({
          ...current.uiSelections,
          key: List<String>.unmodifiable(ids),
        }),
      );
    });
  }

  Future<bool> completeIntroduction() => _save(
    (current) => current.introductionCompleted
        ? current
        : current.copyWith(introductionCompleted: true),
  );

  Future<bool> _save(AppPreferences Function(AppPreferences) update) =>
      _queue(() async {
        final next = update(_preferences);
        if (identical(next, _preferences)) return true;
        try {
          await _repository.write(next);
          _preferences = next;
          _error = null;
          return true;
        } catch (_) {
          _error = SettingsError.save;
          return false;
        }
      });

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
