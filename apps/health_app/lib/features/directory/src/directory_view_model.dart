import 'package:flutter/foundation.dart';
import 'package:provider_directory/provider_directory.dart';

import '../../../platform/device_access.dart';
import 'demo_appointments.dart';

final class DirectoryViewModel extends ChangeNotifier {
  DirectoryViewModel({
    required this._catalog,
    this._openUrl,
    this.loadCachedCatalog,
    this.refreshCatalog,
    this._exampleLocationRepository,
    this._sampleDoctorSpecialties = false,
    Map<String, List<String>> initialSelections = const {},
    this._saveSelection,
  }) {
    restoreSelections(initialSelections);
  }
  ProviderCatalog _catalog;
  ProviderCatalog get catalog => _catalog;
  final Future<bool> Function(Uri)? _openUrl;
  final Future<ProviderCatalog?> Function()? loadCachedCatalog, refreshCatalog;
  final LocationRepository? _exampleLocationRepository;
  final bool _sampleDoctorSpecialties;
  List<DirectoryTestOption> get _specialtyOptions => _sampleDoctorSpecialties
      ? demoAppointmentSpecialties
      : catalog.specialtyOptions(city);
  String? _exampleAddress;
  bool _savingExampleAddress = false;
  String? get exampleAddress => _exampleAddress;
  bool isRefreshing = false, refreshFailed = false;
  Future<bool> Function(String key, Iterable<String> ids)? _saveSelection;
  final Map<String, List<String>> _rememberedSelections = {};
  Future<void> _selectionPending = Future.value();
  int _selectionGeneration = 0;
  bool selectionSaveFailed = false;
  Future<void> get selectionsSettled => _selectionPending;

  Future<void> restoreExampleAddress() async {
    try {
      final location = await _exampleLocationRepository?.read();
      if (_disposed || _exampleAddress != null || location == null) return;
      _exampleAddress = location.address;
      notifyListeners();
    } on Exception {
      // The example can still open with its bundled address.
    }
  }

  Future<bool> setExampleAddress(String value) async {
    final address = value.trim();
    if (_disposed || _savingExampleAddress || address.isEmpty) return false;
    if (address == _exampleAddress) return true;
    _savingExampleAddress = true;
    try {
      await _exampleLocationRepository?.write(DeviceLocation(address: address));
    } on Exception {
      return false;
    } finally {
      _savingExampleAddress = false;
    }
    if (_disposed) return false;
    _exampleAddress = address;
    notifyListeners();
    return true;
  }

  static String testsSelectionKey(DirectoryCity city) =>
      'directory.tests.${city.name}';
  static String specialtiesSelectionKey(DirectoryCity city) =>
      'directory.specialties.${city.name}';

  /// Composition may inject preferences into an already provided catalog VM.
  void bindSelectionPersistence(
    Future<bool> Function(String key, Iterable<String> ids)? save, {
    Map<String, List<String>>? initialSelections,
  }) {
    _saveSelection = save;
    if (initialSelections != null) restoreSelections(initialSelections);
  }

  void restoreSelections(Map<String, List<String>> values) {
    if (!values.keys.any((key) => key.startsWith('directory.'))) return;
    _rememberedSelections
      ..clear()
      ..addAll({
        for (final entry in values.entries) entry.key: List.of(entry.value),
      });
    final savedCity = values['directory.city']?.firstOrNull;
    if (savedCity != null) {
      city =
          DirectoryCity.values.where((c) => c.name == savedCity).firstOrNull ??
          city;
    }
    _restoreCitySelection();
    _checkNetwork();
    if (!_disposed) notifyListeners();
  }

  void _restoreCitySelection() {
    _testIds
      ..clear()
      ..addAll(_rememberedSelections[testsSelectionKey(city)] ?? []);
    _specialtyIds
      ..clear()
      ..addAll(_rememberedSelections[specialtiesSelectionKey(city)] ?? []);
    _validateSelection();
  }

  void _validateSelection() {
    final tests = catalog.testOptions(city).map((o) => o.id).toSet();
    final specialties = _specialtyOptions.map((o) => o.id).toSet();
    _testIds.removeWhere((id) => !tests.contains(id));
    _specialtyIds.removeWhere((id) => !specialties.contains(id));
    specialtyId = _specialtyIds.length == 1 ? _specialtyIds.single : null;
  }

  void _persistSelection() {
    _rememberedSelections['directory.city'] = [city.name];
    _rememberedSelections[testsSelectionKey(city)] = _testIds.toList()..sort();
    _rememberedSelections[specialtiesSelectionKey(
      city,
    )] = _specialtyIds.toList()
      ..sort();
    selectionSaveFailed = false;
    final save = _saveSelection;
    if (save == null) return;
    final generation = ++_selectionGeneration;
    final snapshot = {
      'directory.city': List<String>.unmodifiable([city.name]),
      testsSelectionKey(city): List<String>.unmodifiable(_testIds),
      specialtiesSelectionKey(city): List<String>.unmodifiable(_specialtyIds),
    };
    _selectionPending = _selectionPending.then((_) async {
      var success = true;
      for (final entry in snapshot.entries) {
        try {
          if (!await save(entry.key, entry.value)) success = false;
        } catch (_) {
          success = false;
        }
      }
      if (generation == _selectionGeneration) selectionSaveFailed = !success;
      if (!_disposed) notifyListeners();
    });
  }

  void retrySelectionSave() {
    _persistSelection();
    notifyListeners();
  }

  Future<void> refresh() async {
    if (_disposed || isRefreshing) return;
    isRefreshing = true;
    refreshFailed = false;
    notifyListeners();
    void apply(ProviderCatalog? value) {
      if (value == null || _disposed) return;
      _catalog = value;
      _checkNetwork();
      final before = '${_testIds.join(',')}|${_specialtyIds.join(',')}';
      _validateSelection();
      if (before != '${_testIds.join(',')}|${_specialtyIds.join(',')}') {
        _persistSelection();
      }
      _checkCoverage();
      notifyListeners();
    }

    try {
      apply(await loadCachedCatalog?.call());
    } on Exception {
      /* bundled fallback */
    }
    if (!_disposed) {
      try {
        apply(await refreshCatalog?.call());
      } on Exception {
        refreshFailed = true;
      }
    }
    if (_disposed) return;
    isRefreshing = false;
    notifyListeners();
  }

  DirectoryCity city = DirectoryCity.spb;
  String labQuery = '', doctorQuery = '';
  String? specialtyId;
  final Set<String> _specialtyIds = {};
  Set<String> get specialtyIds => Set.unmodifiable(_specialtyIds);
  String? networkId;
  final Set<String> _testIds = {};
  Set<String> get testIds => Set.unmodifiable(_testIds);
  GeoPoint? origin;
  String? originLabel;
  bool outsideCoverage = false;
  bool linkFailed = false;

  List<DirectoryHit> hits({required bool doctors}) => outsideCoverage
      ? []
      : catalog
            .search(
              city: city,
              origin: origin,
              doctorsOnly: doctors,
              query: doctors ? doctorQuery : labQuery,
              testIds: doctors ? const {} : _testIds,
              specialtyId: null,
            )
            .where(
              (hit) =>
                  (networkId == null || hit.branch.network == networkId) &&
                  (!doctors ||
                      _specialtyIds.isEmpty ||
                      (hit.doctor != null &&
                          catalog
                              .doctorSpecialtyIds(hit.doctor!)
                              .any(_specialtyIds.contains))),
            )
            .toList();

  List<String> get availableNetworks =>
      (catalog.branches
          .where((b) => b.city == city)
          .map((b) => b.network)
          .toSet()
          .toList()
        ..sort((a, b) => networkLabel(a).compareTo(networkLabel(b))));

  String networkLabel(String id) => switch (id) {
    'invitro' => 'ИНВИТРО',
    'helix' => 'Хеликс',
    'smclinic' => 'СМ-Клиника',
    'scandinavia' => 'Скандинавия',
    'sova' => 'СОВА',
    'medexpert' => 'МедЭксперт',
    'csp' => 'ЦСП',
    _ => id,
  };

  void selectNetwork(String? id) {
    if (id != null && !availableNetworks.contains(id)) return;
    networkId = id;
    notifyListeners();
  }

  void _checkNetwork() {
    if (networkId != null && !availableNetworks.contains(networkId)) {
      networkId = null;
    }
  }

  List<DirectoryTestOption> availableTests(String language) =>
      (catalog.testOptions(city).toList()..sort(
        (a, b) => a.label
            .inLanguage(language)
            .compareTo(b.label.inLanguage(language)),
      ));

  void selectCity(DirectoryCity value) {
    if (city == value) return;
    city = value;
    _checkNetwork();
    _restoreCitySelection();
    _persistSelection();
    notifyListeners();
  }

  List<DirectoryTestOption> availableSpecialties(String language) =>
      (_specialtyOptions.toList()..sort(
        (a, b) => a.label
            .inLanguage(language)
            .compareTo(b.label.inLanguage(language)),
      ));
  void selectSpecialty(String? id) {
    if (id != null && !_specialtyOptions.any((o) => o.id == id)) {
      return;
    }
    specialtyId = id;
    _specialtyIds
      ..clear()
      ..addAll(id == null ? <String>[] : [id]);
    _persistSelection();
    notifyListeners();
  }

  void addRequestedSpecialties(Set<String> ids, String fallbackQuery) {
    final valid = _specialtyOptions.map((s) => s.id).toSet();
    final accepted = ids.intersection(valid);
    _specialtyIds.addAll(accepted);
    specialtyId = _specialtyIds.length == 1 ? _specialtyIds.single : null;
    doctorQuery = accepted.isEmpty ? fallbackQuery : '';
    _persistSelection();
    notifyListeners();
  }

  void toggleSpecialty(String id) {
    if (!_specialtyOptions.any((o) => o.id == id)) return;
    if (!_specialtyIds.remove(id)) _specialtyIds.add(id);
    specialtyId = _specialtyIds.length == 1 ? _specialtyIds.single : null;
    _persistSelection();
    notifyListeners();
  }

  List<DirectoryTestOption> suggestTests(
    String language,
  ) => availableTests(language)
      .where(
        (o) => directorySearchText(
          '${o.label.inLanguage(language)} ${catalog.terminology.searchText(o.id)}',
        ).contains(directorySearchText(labQuery)),
      )
      .toList();
  void selectBasicTests() {
    const wanted = [
      'Общий анализ крови',
      'АЛТ',
      'АСТ',
      'Билирубин общий',
      'Креатинин',
      'Общий анализ мочи',
      'Глюкоза',
      'Витамин D',
    ];
    for (final option in availableTests('ru')) {
      if (wanted.any((n) => option.label.inLanguage('ru').startsWith(n))) {
        _testIds.add(option.id);
      }
    }
    _persistSelection();
    notifyListeners();
  }

  void setQuery(String value, {required bool doctors}) {
    if (doctors) {
      doctorQuery = value;
    } else {
      labQuery = value;
    }
    notifyListeners();
  }

  void addRequestedTests(Set<String> ids, String fallbackQuery) {
    final valid = catalog.testOptions(city).map((t) => t.id).toSet();
    final accepted = ids.intersection(valid);
    _testIds.addAll(accepted);
    labQuery = accepted.isEmpty ? fallbackQuery : '';
    _persistSelection();
    notifyListeners();
  }

  void toggleTest(String id) {
    if (!catalog.testOptions(city).any((t) => t.id == id)) return;
    if (!_testIds.remove(id)) _testIds.add(id);
    _persistSelection();
    notifyListeners();
  }

  /// Location selection is owned by DeviceAccess. Every confirmed change
  /// replaces the previous point, including an address with no coordinates.
  void setOrigin(String? label, GeoPoint? point) {
    if (originLabel == label &&
        origin?.latitude == point?.latitude &&
        origin?.longitude == point?.longitude) {
      return;
    }
    originLabel = label;
    origin = point;
    _checkCoverage();
    notifyListeners();
  }

  void _checkCoverage() {
    final point = origin;
    outsideCoverage = false;
    if (point != null) {
      ProviderBranch? closest;
      var distance = double.infinity;
      for (final branch in catalog.branches) {
        if (branch.point == null) continue;
        final candidate = point.distanceTo(branch.point!);
        if (candidate < distance) {
          closest = branch;
          distance = candidate;
        }
      }
      // Coverage is a pilot search radius, not an inferred postal address.
      outsideCoverage = distance > 100000;
      if (closest != null && !outsideCoverage && city != closest.city) {
        city = closest.city;
        _checkNetwork();
        _restoreCitySelection();
        _persistSelection();
      }
    }
  }

  Future<void> open(Uri uri) async {
    if (uri.scheme != 'https' && uri.scheme != 'tel') return;
    var opened = false;
    try {
      opened = await _openUrl?.call(uri) ?? false;
    } on Exception {
      /* UI fallback below. */
    }
    if (_disposed) return;
    linkFailed = !opened;
    notifyListeners();
  }

  bool _disposed = false;
  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
