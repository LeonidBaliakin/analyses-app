import 'package:material_ui/material_ui.dart';

/// UI preferences only; the injected adapter owns persistence.
final class ChartOptions extends ChangeNotifier {
  ChartOptions({Map<String, bool> initial = const {}, this.save})
    : _values = {...initial};
  Map<String, bool> _values;
  final Future<bool> Function(Map<String, bool>)? save;
  Future<void> _pending = Future.value();
  bool failed = false, _disposed = false;
  int _generation = 0;
  bool visible(String key, {bool fallback = true}) => _values[key] ?? fallback;
  void set(String key, bool value) {
    _values = {..._values, key: value};
    failed = false;
    notifyListeners();
    final snapshot = Map<String, bool>.unmodifiable(_values);
    final generation = ++_generation;
    _pending = _pending.then((_) async {
      var success = true;
      try {
        success = save == null || await save!(snapshot);
      } catch (_) {
        success = false;
      }
      if (generation == _generation) failed = !success;
      if (!_disposed) notifyListeners();
    });
  }

  Future<void> get settled => _pending;
  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

class ChartOptionsScope extends InheritedNotifier<ChartOptions> {
  const ChartOptionsScope({
    required ChartOptions model,
    required super.child,
    super.key,
  }) : super(notifier: model);
  static ChartOptions? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ChartOptionsScope>()?.notifier;
}
