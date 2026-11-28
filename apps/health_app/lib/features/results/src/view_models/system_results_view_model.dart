import 'package:flutter/foundation.dart';

import '../../../../presentation/demo_catalog.dart';

/// Expand/collapse belongs to the UI and survives layout changes.
final class SystemResultsViewModel extends ChangeNotifier {
  SystemResultsViewModel(DemoSystem system)
    : _expanded = {if (system.results.isNotEmpty) system.results.first.id};
  final Set<String> _expanded;
  bool renewing = false, renewFailed = false, _disposed = false;
  Future<void> renew(Future<void> Function() action) async {
    if (renewing || _disposed) {
      return;
    }
    renewing = true;
    renewFailed = false;
    notifyListeners();
    try {
      await action();
    } catch (_) {
      renewFailed = true;
    } finally {
      renewing = false;
      if (!_disposed) {
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  bool expanded(String id) => _expanded.contains(id);
  void toggle(String id) {
    if (!_expanded.remove(id)) {
      _expanded.add(id);
    }
    notifyListeners();
  }
}
