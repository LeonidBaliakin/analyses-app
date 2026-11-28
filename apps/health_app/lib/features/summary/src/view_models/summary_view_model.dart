import 'package:flutter/foundation.dart';

enum SummaryPreset { all, withData, outsideRange, none }

final class SummaryViewModel extends ChangeNotifier {
  SummaryViewModel({
    Iterable<int> systemIds = const [
      0,
      1,
      2,
      3,
      4,
      5,
      6,
      7,
      8,
      9,
      10,
      11,
      12,
      13,
      14,
      15,
    ],
    Iterable<int>? initialVisible,
    this.saveSelection,
  }) : _all = Set.of(systemIds) {
    _visible = initialVisible == null
        ? Set.of(_all)
        : initialVisible.toSet().intersection(_all);
  }
  final Set<int> _all;
  final Future<bool> Function(Set<int>)? saveSelection;
  bool selecting = false;
  final Set<int> printSystems = {};
  bool selectionSaveFailed = false;
  Future<void> _pending = Future.value();
  int _generation = 0;
  bool _disposed = false;
  Future<void> get selectionsSettled => _pending;

  void togglePrinting() {
    selecting = !selecting;
    notifyListeners();
  }

  void togglePrintSystem(int id) {
    if (!_all.contains(id)) return;
    if (!printSystems.remove(id)) printSystems.add(id);
    notifyListeners();
  }

  String _query = '';
  String get query => _query;
  late Set<int> _visible;
  Set<int> get visible => Set.unmodifiable(_visible);
  void search(String value) {
    _query = value.trim().toLowerCase();
    notifyListeners();
  }

  void selectPreset(
    SummaryPreset preset, {
    required Set<int> withData,
    required Set<int> outsideRange,
  }) => selectSystems(switch (preset) {
    SummaryPreset.all => _all,
    SummaryPreset.withData => withData,
    SummaryPreset.outsideRange => outsideRange,
    SummaryPreset.none => {},
  });

  void selectSystems(Set<int> ids) {
    _visible = ids.intersection(_all);
    _persist();
    notifyListeners();
  }

  /// Compact group chips follow the prototype: any selected => clear group.
  void toggleSection(List<int> ids) {
    final current = ids.toSet().intersection(_all);
    if (current.any(_visible.contains)) {
      _visible.removeAll(current);
    } else {
      _visible.addAll(current);
    }
    _persist();
    notifyListeners();
  }

  /// The picker header selects the whole group unless every member is selected.
  void toggleWholeSection(List<int> ids) {
    final current = ids.toSet().intersection(_all);
    if (current.every(_visible.contains)) {
      _visible.removeAll(current);
    } else {
      _visible.addAll(current);
    }
    _persist();
    notifyListeners();
  }

  void retrySelectionSave() {
    _persist();
    notifyListeners();
  }

  void _persist() {
    selectionSaveFailed = false;
    final save = saveSelection;
    if (save == null) return;
    final snapshot = Set<int>.unmodifiable(_visible),
        generation = ++_generation;
    _pending = _pending.then((_) async {
      var success = false;
      try {
        success = await save(snapshot);
      } catch (_) {
        /* explicit UI retry */
      }
      if (generation == _generation) selectionSaveFailed = !success;
      if (!_disposed) notifyListeners();
    });
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
