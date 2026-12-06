import 'package:design_system/design_system.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../../presentation/reference_widgets.dart';

// Fixed, synthetic laboratory offers from the HTML sample.
const _sampleLabs = [
  (
    name: 'Лаборатория «Невская»',
    address: 'ул. Марата, 12',
    km: .8,
    factor: 1.12,
    fee: 250,
  ),
  (
    name: 'МедЛаб Центр',
    address: 'Лиговский пр., 45',
    km: 1.6,
    factor: .92,
    fee: 200,
  ),
  (
    name: 'Анализ-Экспресс',
    address: 'Невский пр., 88',
    km: 1.1,
    factor: 1.0,
    fee: 150,
  ),
  (
    name: 'БиоТест',
    address: 'ул. Типанова, 21',
    km: 9.4,
    factor: .78,
    fee: 190,
  ),
  (
    name: 'ДиаЛаб на Петроградской',
    address: 'Большой пр. П.С., 30',
    km: 4.2,
    factor: .88,
    fee: 220,
  ),
  (
    name: 'Клиника на Литейном',
    address: 'Литейный пр., 51',
    km: 1.9,
    factor: 1.3,
    fee: 0,
  ),
];

class DemoLabOffers extends StatelessWidget {
  const DemoLabOffers({required this.tests, super.key});

  final List<String> tests;

  int _fixturePrice(String test) {
    if (test.startsWith('Общий анализ крови')) return 420;
    if (test.startsWith('Ферритин')) return 600;
    if (test.startsWith('Глюкоза')) return 250;
    if (test.startsWith('Витамин D')) return 1850;
    return 400;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = OrangePalette.of(context);
    final priceFormat = NumberFormat.decimalPattern(l.localeName);
    final distanceFormat = NumberFormat('0.0', l.localeName);
    if (tests.isEmpty) return Text(l.demoDirectory);
    final sampleAmount = tests.fold(
      0,
      (total, test) => total + _fixturePrice(test),
    );
    final offers = [
      for (final lab in _sampleLabs)
        (
          lab: lab,
          price: (sampleAmount * lab.factor / 10).round() * 10 + lab.fee,
        ),
    ];
    final closest = offers.reduce((a, b) => b.lab.km < a.lab.km ? b : a);
    final cheapest = offers.reduce((a, b) => b.price < a.price ? b : a);
    final byPrice = [...offers]..sort((a, b) => a.price.compareTo(b.price));
    final byDistance = [...offers]
      ..sort((a, b) => a.lab.km.compareTo(b.lab.km));
    final minPrice = byPrice.first.price, maxPrice = byPrice.last.price;
    final minKm = byDistance.first.lab.km, maxKm = byDistance.last.lab.km;
    double score(int price, double km) =>
        .6 * (price - minPrice) / (maxPrice - minPrice) +
        .4 * (km - minKm) / (maxKm - minKm);
    offers.sort(
      (a, b) => score(a.price, a.lab.km).compareTo(score(b.price, b.lab.km)),
    );
    final balanced = offers.first;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeading(l.nearbyLabs),
        Text(l.demoDirectory, style: TextStyle(color: p.secondary)),
        const SizedBox(height: 8),
        for (final offer in {balanced, cheapest, closest, ...offers})
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: PaperCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    offer.lab.name,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  Text(offer.lab.address),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      Text(
                        '${priceFormat.format(offer.price)} ₽',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      Text(
                        l.directoryKilometers(
                          distanceFormat.format(offer.lab.km),
                        ),
                        style: TextStyle(color: p.secondary),
                      ),
                      if (offer == balanced)
                        StatusPill(
                          label: l.directoryBalanced,
                          color: p.accent,
                          background: p.accentSoft,
                        ),
                      if (offer == cheapest)
                        StatusPill(
                          label: l.directoryCheapest,
                          color: p.accent,
                          background: p.accentSoft,
                        ),
                      if (offer == closest)
                        StatusPill(
                          label: l.nearest,
                          color: p.accent,
                          background: p.accentSoft,
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () => showReferenceSheet(
                        context,
                        l.directoryBookWebsite,
                        Text(l.directoryDemoBooking(offer.lab.name)),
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
    );
  }
}
