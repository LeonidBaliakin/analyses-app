import 'package:medical_domain/medical_domain.dart';

import '../../../../presentation/demo_catalog.dart';
import '../../../../presentation/context_chart_data.dart';
import '../../../charts/charts.dart';

/// Prepared read-only state. Date membership is delegated to the domain course.
final class ResultDetailState {
  ResultDetailState(DemoCatalog catalog, DemoResult result)
    : chart = demoContextChart(catalog, result: result) {
    final courses = [
      for (final (i, r) in (catalog.events['med'] as List).indexed)
        MedicationCourse(
          id: 'med-$i',
          profileId: 'synthetic-preview',
          name: r['n'] as String,
          start: demoCalendarDate(r['f'] as String),
          end: (r['t'] as String? ?? '').isEmpty
              ? null
              : demoCalendarDate(r['t'] as String),
          prescribedBy: r['who'] as String? ?? '',
          reason: r['why'] as String? ?? '',
          regimen: r['m'] == 'Постоянно'
              ? MedicationRegimen.ongoing
              : MedicationRegimen.course,
        ),
    ];
    medications = List.unmodifiable(courses);
  }
  final ContextChartData chart;
  late final List<MedicationCourse> medications;
}
