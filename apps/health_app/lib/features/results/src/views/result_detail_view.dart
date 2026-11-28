import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../presentation/demo_catalog.dart';
import '../view_models/result_detail_state.dart';
import '../../../../presentation/context_chart_data.dart';
import '../../../charts/charts.dart';

class ResultDetailView extends StatelessWidget {
  const ResultDetailView({
    required this.catalog,
    required this.result,
    super.key,
  });
  final DemoCatalog catalog;
  final DemoResult result;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context),
        p = OrangePalette.of(context),
        state = ResultDetailState(catalog, result),
        data = state.chart,
        dates = result.points.map((p) => demoCalendarDate(p.date)).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ContextChart(
          data: data,
          optionKey: 'result.${result.id}',
          layers: true,
        ),
        const SizedBox(height: 12),
        MedicineContextView(courses: state.medications, dates: dates),
        const SizedBox(height: 8),
        Text(
          l.resultHistory,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        for (final point in result.points.reversed)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: p.line)),
            ),
            child: Wrap(
              spacing: 14,
              runSpacing: 4,
              children: [
                Text(point.date, style: const TextStyle(fontSize: 12)),
                Text(
                  '${point.raw} ${data.unit}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: point.status == 'high'
                        ? p.red
                        : point.status == 'low'
                        ? p.blue
                        : p.green,
                  ),
                ),
                Text(
                  catalog.labs[point.visit],
                  style: TextStyle(fontSize: 12, color: p.muted),
                ),
              ],
            ),
          ),
        const SizedBox(height: 8),
        Text(
          '${l.labReference}: ${result.reference}',
          style: TextStyle(fontSize: 12, color: p.secondary),
        ),
        const SizedBox(height: 12),
        Text(
          l.sourceDisclaimer,
          style: TextStyle(fontSize: 11, color: p.muted),
        ),
      ],
    );
  }
}
