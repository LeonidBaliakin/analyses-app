import 'package:design_system/design_system.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../../presentation/reference_widgets.dart';
import 'demo_appointments.dart';

class DemoAppointmentView extends StatelessWidget {
  const DemoAppointmentView({
    required this.specialties,
    required this.query,
    required this.today,
    this.onReference,
    super.key,
  });
  final Set<String> specialties;
  final String query;
  final DateTime today;
  final ValueChanged<String>? onReference;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = OrangePalette.of(context);
    final q = query.trim().toLowerCase();
    final rows = demoAppointmentOrder(
      demoAppointments.where(
        (offer) =>
            (specialties.isEmpty || specialties.contains(offer.specialty)) &&
            '${offer.name} ${offer.specialty}'.toLowerCase().contains(q),
      ),
      today.toUtc().add(const Duration(hours: 3)),
    );
    final money = NumberFormat.decimalPattern(l.localeName);
    final distance = NumberFormat('0.0', l.localeName);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeading(l.directoryResults(rows.length)),
        Text(l.demoTitle, style: TextStyle(color: p.secondary)),
        const SizedBox(height: 8),
        if (rows.isEmpty) Text(l.directoryEmpty),
        for (final (i, row) in rows.indexed) ...[
          if (i > 0 && row.marks.isEmpty && rows[i - 1].marks.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 10, bottom: 6),
              child: SectionHeading(l.directoryOtherDoctors),
            ),
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: PaperCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    row.appointment.name,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  Text(
                    '${row.appointment.specialty} · ${row.appointment.experience}',
                  ),
                  Text('${row.appointment.clinic}, ${row.appointment.address}'),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      for (final mark in DemoAppointmentMark.values.where(
                        row.marks.contains,
                      ))
                        StatusPill(
                          label: switch (mark) {
                            DemoAppointmentMark.balanced => l.directoryBalanced,
                            DemoAppointmentMark.cheapest => l.directoryCheapest,
                            DemoAppointmentMark.soonest => l.directorySoonest,
                          },
                          color: p.accent,
                          background: p.accentSoft,
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      Text(
                        '${money.format(row.appointment.price)} ₽',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      Text(
                        l.directoryKilometers(
                          distance.format(row.appointment.distance),
                        ),
                        style: TextStyle(color: p.secondary),
                      ),
                    ],
                  ),
                  Text(
                    l.directoryAppointment(
                      row.waiting == null
                          ? l.directoryCheckWebsite
                          : row.appointment.slot,
                    ),
                  ),
                  if (onReference != null)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        onPressed: () =>
                            onReference!(row.appointment.specialty),
                        child: Text(l.visitChecklistButton),
                      ),
                    ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () => showReferenceSheet(
                        context,
                        l.directoryBookWebsite,
                        Text(l.directoryDemoBooking(row.appointment.clinic)),
                        plainHeader: true,
                      ),
                      child: Text(l.directoryBookWebsite),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
