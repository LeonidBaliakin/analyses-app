import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../presentation/demo_catalog.dart';
import '../../../../presentation/result_actions.dart';
import '../view_models/result_explanation.dart';
import '../view_models/result_presentation.dart';

class ResultActionsView extends StatelessWidget {
  const ResultActionsView({
    required this.catalog,
    required this.result,
    super.key,
  });
  final DemoCatalog catalog;
  final DemoResult result;
  @override
  Widget build(BuildContext context) {
    final actions = ResultActionsScope.maybeOf(context),
        l = AppLocalizations.of(context),
        p = OrangePalette.of(context);
    final tests = actions?.inTests(result.id) ?? false,
        doctors = actions?.inDoctors(result.id) ?? false;
    final specialties = demoResultSpecialties(catalog, result.id);
    Widget action({
      required String title,
      required String subtitle,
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
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 11, color: p.secondary),
                ),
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
        action(
          title: doctors ? l.resultUIInDoctorSearch : l.resultUIInterpretedBy,
          subtitle: specialties
              .map((s) => resultSpecialtyLabel(l, s))
              .take(2)
              .join(', '),
          icon: Icons.medical_services_outlined,
          selected: doctors,
          onPressed: actions == null
              ? null
              : () => actions.toggleDoctor(result.id),
        ),
        if (tests || doctors)
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              if (tests)
                TextButton(
                  onPressed: actions?.findLabs,
                  child: Text(l.resultUIFindLabs),
                ),
              if (doctors)
                TextButton(
                  onPressed: actions == null
                      ? null
                      : () => actions.findDoctors(specialties),
                  child: Text(l.resultUIFindDoctors),
                ),
            ],
          ),
      ],
    );
  }
}
