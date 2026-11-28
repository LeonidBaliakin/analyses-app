import 'package:material_ui/material_ui.dart';

/// Navigation and retained UI selections are wired by the app composition.
/// Result views do not import directory, storage or account internals.
class ResultActionsScope extends InheritedNotifier<Listenable> {
  const ResultActionsScope({
    required Listenable super.notifier,
    required this.inTests,
    required this.inDoctors,
    required this.toggleTest,
    required this.toggleDoctor,
    required this.findLabs,
    this.takeAgain,
    required this.findDoctors,
    required this.openVisit,
    required super.child,
    super.key,
  });
  final bool Function(String demoId) inTests, inDoctors;
  final ValueChanged<String> toggleTest, toggleDoctor;
  final VoidCallback findLabs;
  final Future<void> Function(List<String> ids)? takeAgain;
  final ValueChanged<List<String>> findDoctors;
  final Future<void> Function(BuildContext context, int visit) openVisit;
  static ResultActionsScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ResultActionsScope>();
}
