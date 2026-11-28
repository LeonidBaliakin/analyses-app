import 'package:material_ui/material_ui.dart';

/// Prepared discovery entries. A plan is not a mapped catalog procedure or a
/// prescription; the composition supplies its label and explicit actions.
final class PlannedResult {
  const PlannedResult({
    required this.id,
    required this.label,
    required this.onRemove,
    this.onFind,
  });
  final String id, label;
  final VoidCallback onRemove;
  final VoidCallback? onFind;
}

class PlannedResultsScope extends InheritedNotifier<Listenable> {
  const PlannedResultsScope({
    required Listenable super.notifier,
    required this.items,
    required super.child,
    super.key,
  });
  final List<PlannedResult> Function(BuildContext context, bool doctors) items;
  static PlannedResultsScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PlannedResultsScope>();
}
