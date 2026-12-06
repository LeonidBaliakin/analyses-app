import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../presentation/demo_catalog.dart';
import '../../../../presentation/result_actions.dart';

class ResultActionsView extends StatelessWidget {
  const ResultActionsView({required this.result, super.key});
  final DemoResult result;
  @override
  Widget build(BuildContext context) {
    final actions = ResultActionsScope.maybeOf(context),
        l = AppLocalizations.of(context),
        p = OrangePalette.of(context);
    final tests = actions?.inTests(result.id) ?? false,
        doctors = actions?.inDoctors(result.id) ?? false;
    Widget action({
      required String title,
      String? subtitle,
      required IconData icon,
      required bool selected,
      required VoidCallback? onPressed,
    }) => OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        backgroundColor: selected ? p.accentSoft : p.paper,
        padding: const EdgeInsets.all(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(selected ? Icons.check : icon, color: p.accent, size: 23),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 11, color: p.secondary),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        action(
          title: tests ? l.resultUIInTests : l.resultUIAddToTests,
          subtitle: tests ? l.resultUISelectedHint : l.resultUITestsHint,
          icon: Icons.science_outlined,
          selected: tests,
          onPressed: actions == null
              ? null
              : () => actions.toggleTest(result.id),
        ),
        const SizedBox(height: 8),
        Semantics(
          selected: doctors,
          child: action(
            title: doctors ? l.resultQuestionSaved : l.resultQuestion,
            icon: Icons.question_answer_outlined,
            selected: doctors,
            onPressed: actions == null
                ? null
                : () => actions.toggleDoctor(result.id),
          ),
        ),
        if (tests)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              onPressed: actions?.findLabs,
              child: Text(l.resultUIFindLabs),
            ),
          ),
      ],
    );
  }
}
