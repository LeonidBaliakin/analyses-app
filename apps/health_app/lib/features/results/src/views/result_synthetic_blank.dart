import 'package:material_ui/material_ui.dart';
import 'package:design_system/design_system.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../presentation/demo_catalog.dart';
import '../../../../presentation/reference_widgets.dart';

Future<void> showResultSyntheticBlank(
  BuildContext context,
  DemoCatalog catalog,
  int visit, {
  bool readOnly = false,
  Set<String>? allowedResultIds,
}) => showReferenceSheet(
  context,
  '${catalog.dates[visit]} · ${catalog.labs[visit]}',
  Column(
    key: const Key('result-blank-body'),
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        AppLocalizations.of(context).resultUIReferenceDemo,
        style: TextStyle(color: OrangePalette.of(context).muted, fontSize: 11),
      ),
      const SizedBox(height: 12),
      for (final result in catalog.results.where(
        (r) => allowedResultIds == null || allowedResultIds.contains(r.id),
      ))
        for (final point in result.points.where((p) => p.visit == visit))
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Wrap(
              spacing: 12,
              runSpacing: 4,
              children: [
                Text(result.name, style: const TextStyle(fontSize: 12)),
                Text(
                  '${point.raw} ${result.unit == '—' ? '' : result.unit}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(result.reference, style: const TextStyle(fontSize: 11)),
              ],
            ),
          ),
    ],
  ),
);
