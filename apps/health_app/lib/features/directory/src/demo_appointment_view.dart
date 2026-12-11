import 'package:design_system/design_system.dart';
import 'package:flutter_svg/flutter_svg.dart';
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

  final List<String> specialties;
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
            '${offer.name} ${offer.specialty} ${offer.clinic}'
                .toLowerCase()
                .contains(q),
      ),
      today.toUtc().add(const Duration(hours: 3)),
      specialties: specialties,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PaperCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionHeading(
                specialties.isEmpty && q.isEmpty
                    ? l.directoryAllDoctorsNearby
                    : l.directoryDoctorResults(rows.length),
              ),
              const SizedBox(height: 10),
              if (rows.isEmpty) Text(l.directoryEmpty),
              for (final (i, row) in rows.indexed) ...[
                if (i > 0) const SizedBox(height: 10),
                if (i > 0 && row.marks.isEmpty && rows[i - 1].marks.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4, bottom: 6),
                    child: SectionHeading(l.directoryOtherDoctors),
                  ),
                _AppointmentCard(row: row, onReference: onReference),
              ],
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          l.directoryExampleDoctorNote,
          style: TextStyle(color: p.secondary, fontSize: 12),
        ),
      ],
    );
  }
}

class _AppointmentCard extends StatelessWidget {
  const _AppointmentCard({required this.row, required this.onReference});

  final DemoAppointmentRow row;
  final ValueChanged<String>? onReference;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = OrangePalette.of(context);
    final doctor = row.appointment;
    final money = NumberFormat.decimalPattern(l.localeName);
    final distance = NumberFormat('0.#', l.localeName);
    final details = TextStyle(color: p.secondary, fontSize: 12);
    final labels = [
      for (final mark in row.marks)
        switch (mark) {
          DemoAppointmentMark.balanced => (
            l.directoryBalanced,
            OrangePalette.orange,
            OrangePalette.orangeGradient,
          ),
          DemoAppointmentMark.cheapest => (
            l.directoryCheapest,
            p.green,
            OrangePalette.labCheapGradient,
          ),
          DemoAppointmentMark.nearest => (
            l.nearest,
            p.blue,
            OrangePalette.labNearGradient,
          ),
          DemoAppointmentMark.soonest => (
            l.directorySoonest,
            OrangePalette.appointmentFastBorder,
            null,
          ),
        },
    ];
    final priceDetails = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${money.format(doctor.price)} ₽',
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
        Text(l.directoryInitialAppointment, style: details),
      ],
    );
    final appointmentDetails = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l.demoLabDistance(distance.format(doctor.distance)),
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
        Text(
          l.directoryAppointment(
            row.waiting == null ? l.directoryCheckWebsite : doctor.slot,
          ),
          style: details,
        ),
      ],
    );
    return PaperCard(
      borderColor: labels.firstOrNull?.$2,
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SpecialtyIcon(specialty: doctor.specialty),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      doctor.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: doctor.specialty,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          TextSpan(text: ' · ${doctor.experience}'),
                        ],
                      ),
                      style: details,
                    ),
                    if (onReference != null)
                      TextButton(
                        onPressed: () => onReference!(doctor.specialty),
                        style: TextButton.styleFrom(
                          minimumSize: const Size(0, 24),
                          padding: EdgeInsets.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          l.directoryResearchReference,
                          style: const TextStyle(
                            fontSize: 12,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    Text('${doctor.clinic}, ${doctor.address}', style: details),
                    if (labels.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          for (final (label, background, gradient) in labels)
                            StatusPill(
                              label: label,
                              color: OrangePalette.onBrand,
                              gradient: gradient,
                              background: gradient == null
                                  ? OrangePalette.appointmentFast
                                  : background,
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          LayoutBuilder(
            builder: (context, constraints) {
              final scale = MediaQuery.textScalerOf(context).scale(12) / 12;
              if (constraints.maxWidth >= 270 * scale) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: priceDetails),
                    const SizedBox(width: 12),
                    Expanded(child: appointmentDetails),
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  priceDetails,
                  const SizedBox(height: 4),
                  appointmentDetails,
                ],
              );
            },
          ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: () => showReferenceSheet(
              context,
              l.directoryBookWebsite,
              Text(l.directoryDemoBooking(doctor.clinic)),
              plainHeader: true,
            ),
            child: Text(l.directoryBookWebsite),
          ),
        ],
      ),
    );
  }
}

class _SpecialtyIcon extends StatelessWidget {
  const _SpecialtyIcon({required this.specialty});

  final String specialty;

  @override
  Widget build(BuildContext context) {
    final asset = switch (specialty) {
      'эндокринолог' => 'hormones',
      'кардиолог' => 'lipids',
      'гематолог' => 'blood',
      'гастроэнтеролог' => 'gut',
      'нефролог' => 'kidney',
      'аллерголог-иммунолог' => 'allergy',
      'онколог' => 'onco',
      'уролог' => 'urology',
      'гинеколог' => 'gynecology',
      'ревматолог' => 'rheumatology',
      'инфекционист' => 'infect',
      _ => 'stethoscope',
    };
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        gradient: OrangePalette.specialtyGradient,
      ),
      alignment: Alignment.center,
      child: SvgPicture.asset('assets/icons/$asset.svg', width: 27, height: 27),
    );
  }
}
