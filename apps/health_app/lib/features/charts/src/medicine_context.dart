import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medical_domain/medical_domain.dart';

import '../../../l10n/generated/app_localizations.dart';

/// Context uses the domain membership rule; display never infers a prescription.
final class MedicineContextState {
  MedicineContextState(
    List<MedicationCourse> courses,
    List<CalendarDate> dates,
  ) {
    final ordered = dates.toSet().toList()..sort((a, b) => a.compareTo(b));
    prior = ordered.isEmpty
        ? []
        : courses
              .where(
                (c) =>
                    c.start.compareTo(ordered.first) < 0 &&
                    c.activeOn(ordered.first),
              )
              .toList();
    onDates = {
      for (final d in ordered) d: courses.where((c) => c.activeOn(d)).toList(),
    };
  }
  late final List<MedicationCourse> prior;
  late final Map<CalendarDate, List<MedicationCourse>> onDates;
}

class MedicineContextView extends StatelessWidget {
  MedicineContextView({
    required List<MedicationCourse> courses,
    required List<CalendarDate> dates,
    super.key,
  }) : state = MedicineContextState(courses, dates);
  final MedicineContextState state;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context), p = OrangePalette.of(context);
    String course(MedicationCourse c) => [
      c.name,
      c.dosage,
      '${l.profileFrom}: ${c.start}',
      c.schedule,
      c.prescribedBy,
      c.reason,
    ].where((s) => s.isNotEmpty).join(' · ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (state.prior.isNotEmpty)
          PaperCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.chartPriorCourses,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                for (final c in state.prior)
                  Text(course(c), style: const TextStyle(fontSize: 12)),
              ],
            ),
          ),
        QuietFold(
          title: Text(l.chartMedicinesOnDates),
          children: [
            for (final entry in state.onDates.entries.toList().reversed)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${entry.key}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      entry.value.isEmpty
                          ? l.chartNoMedicines
                          : entry.value.map(course).join('\n'),
                      style: TextStyle(fontSize: 12, color: p.secondary),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}
