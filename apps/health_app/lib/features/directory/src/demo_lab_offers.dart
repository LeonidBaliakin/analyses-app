import 'dart:math' as math;

import 'package:design_system/design_system.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../../presentation/reference_widgets.dart';

enum _ResultTime { sameDay, oneDay, oneToTwoDays, twoDays }

typedef _SampleLab = ({
  String name,
  String address,
  double km,
  double factor,
  int drawFee,
  String? hours,
  _ResultTime resultTime,
});

// Fixed, synthetic offers from the HTML example.
const _sampleLabs = <_SampleLab>[
  (
    name: 'Лаборатория «Невская»',
    address: 'ул. Марата, 12',
    km: .8,
    factor: 1.12,
    drawFee: 250,
    hours: '7:30–20:00',
    resultTime: _ResultTime.oneDay,
  ),
  (
    name: 'МедЛаб Центр',
    address: 'Лиговский пр., 45',
    km: 1.6,
    factor: .92,
    drawFee: 200,
    hours: '7:00–19:00',
    resultTime: _ResultTime.oneToTwoDays,
  ),
  (
    name: 'Анализ-Экспресс',
    address: 'Невский пр., 88',
    km: 1.1,
    factor: 1.0,
    drawFee: 150,
    hours: null,
    resultTime: _ResultTime.sameDay,
  ),
  (
    name: 'БиоТест',
    address: 'ул. Типанова, 21',
    km: 9.4,
    factor: .78,
    drawFee: 190,
    hours: '8:00–18:00',
    resultTime: _ResultTime.twoDays,
  ),
  (
    name: 'ДиаЛаб на Петроградской',
    address: 'Большой пр. П.С., 30',
    km: 4.2,
    factor: .88,
    drawFee: 220,
    hours: '7:30–19:30',
    resultTime: _ResultTime.oneDay,
  ),
  (
    name: 'Клиника на Литейном',
    address: 'Литейный пр., 51',
    km: 1.9,
    factor: 1.3,
    drawFee: 0,
    hours: '8:00–21:00',
    resultTime: _ResultTime.oneDay,
  ),
];

const _cbc = 'test.cbc-differential-no-esr';
// The HTML example quotes the blood count group as one item.
const _bloodCountItems = {
  _cbc,
  'test.scandinavia.cbc-expanded',
  'test.esr-capillary-photometry',
  'test.esr-source-method',
};

const _samplePrices = {
  _cbc: 420,
  'test.ferritin': 600,
  'test.sova.glucose': 250,
  'test.vitamin-d-25-oh': 1850,
  'test.urinalysis': 325,
  'test.hba1c': 675,
  'test.tsh': 525,
  'test.free-t4': 525,
  'test.crp': 475,
};

class _LabOffer {
  _LabOffer(this.lab, int basePrice)
    : testsPrice = (basePrice * lab.factor / 10).round() * 10;

  final _SampleLab lab;
  final int testsPrice;
  int get total => testsPrice + lab.drawFee;
  int get travelMinutes => lab.km < 1.5
      ? math.max(3, (lab.km * 12).round())
      : (10 + lab.km * 4).round();
}

class DemoLabOffers extends StatelessWidget {
  const DemoLabOffers({required this.testIds, super.key});

  final Set<String> testIds;

  @override
  Widget build(BuildContext context) {
    if (testIds.isEmpty) return const SizedBox.shrink();

    final l = AppLocalizations.of(context), p = OrangePalette.of(context);
    final order = {
      for (final id in testIds) _bloodCountItems.contains(id) ? _cbc : id,
    };
    final basePrice = order.fold(
      0,
      (total, id) => total + (_samplePrices[id] ?? 400),
    );
    final offers = [for (final lab in _sampleLabs) _LabOffer(lab, basePrice)];
    final cheapest = offers.reduce((a, b) => b.total < a.total ? b : a);
    final closest = offers.reduce((a, b) => b.lab.km < a.lab.km ? b : a);
    final maxPrice = offers.map((offer) => offer.total).reduce(math.max);
    final maxDistance = offers.map((offer) => offer.lab.km).reduce(math.max);
    final priceRange = math.max(1, maxPrice - cheapest.total);
    final distanceRange = maxDistance - closest.lab.km;
    double score(_LabOffer offer) =>
        .6 * (offer.total - cheapest.total) / priceRange +
        .4 * (offer.lab.km - closest.lab.km) / distanceRange;

    final ranked = offers.indexed.toList()
      ..sort((a, b) {
        final comparison = score(a.$2).compareTo(score(b.$2));
        return comparison == 0 ? a.$1.compareTo(b.$1) : comparison;
      });
    final balanced = ranked.first.$2;
    final promoted = {balanced, cheapest, closest};
    Widget card(_LabOffer offer) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: _DemoLabOfferCard(
        offer: offer,
        balanced: offer == balanced,
        cheapest: offer == cheapest,
        closest: offer == closest,
      ),
    );

    return PaperCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeading(l.nearbyLabs),
          const SizedBox(height: 12),
          for (final offer in promoted) card(offer),
          Padding(
            padding: const EdgeInsets.only(top: 6, bottom: 8),
            child: Text(
              l.demoOtherLabs.toUpperCase(),
              style: TextStyle(
                color: p.muted,
                fontWeight: FontWeight.w800,
                fontSize: 12,
              ),
            ),
          ),
          for (final (_, offer) in ranked)
            if (!promoted.contains(offer)) card(offer),
          Text(
            l.demoLabOffersNote,
            style: TextStyle(color: p.secondary, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _DemoLabOfferCard extends StatelessWidget {
  const _DemoLabOfferCard({
    required this.offer,
    required this.balanced,
    required this.cheapest,
    required this.closest,
  });

  final _LabOffer offer;
  final bool balanced, cheapest, closest;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context), p = OrangePalette.of(context);
    final lab = offer.lab;
    final price = NumberFormat.decimalPattern(l.localeName);
    final distance = NumberFormat('0.#', l.localeName).format(lab.km);
    final result = switch (lab.resultTime) {
      _ResultTime.sameDay => l.demoLabSameDay,
      _ResultTime.oneDay => l.demoLabOneDay,
      _ResultTime.oneToTwoDays => l.demoLabOneToTwoDays,
      _ResultTime.twoDays => l.demoLabTwoDays,
    };
    final marks = [
      if (balanced)
        (
          l.directoryBalanced,
          OrangePalette.orange,
          OrangePalette.orangeGradient,
        ),
      if (cheapest)
        (
          l.directoryCheapest,
          OrangePalette.labCheapBorder,
          OrangePalette.labCheapGradient,
        ),
      if (closest)
        (l.nearest, OrangePalette.labNearBorder, OrangePalette.labNearGradient),
    ];
    final detail = TextStyle(color: p.secondary, fontSize: 12);
    final priceDetails = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${price.format(offer.total)} ₽',
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
        Text(
          l.demoLabPriceBreakdown(
            price.format(offer.testsPrice),
            price.format(lab.drawFee),
          ),
          style: detail,
        ),
      ],
    );
    final travelDetails = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l.demoLabDistance(distance),
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
        Text(l.demoLabTravelTime(offer.travelMinutes), style: detail),
      ],
    );

    return PaperCard(
      borderColor: marks.firstOrNull?.$2,
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            lab.name,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5),
          ),
          Text(
            '${lab.address} · ${lab.hours ?? l.demoLabAroundClock} · '
            '${l.demoLabResultTime(result)}',
            style: detail,
          ),
          if (marks.isNotEmpty) ...[
            const SizedBox(height: 4),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                for (final (label, border, gradient) in marks)
                  StatusPill(
                    label: label,
                    color: OrangePalette.onBrand,
                    background: border,
                    gradient: gradient,
                  ),
              ],
            ),
          ],
          const SizedBox(height: 9),
          LayoutBuilder(
            builder: (context, constraints) {
              final scale = MediaQuery.textScalerOf(context).scale(12) / 12;
              if (constraints.maxWidth >= 270 * scale) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(child: priceDetails),
                    const SizedBox(width: 12),
                    Expanded(child: travelDetails),
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 6,
                children: [priceDetails, travelDetails],
              );
            },
          ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: () => showReferenceSheet(
              context,
              l.directoryBookWebsite,
              Text(l.directoryDemoBooking(lab.name)),
              plainHeader: true,
            ),
            child: Text(l.directoryBookWebsite, textAlign: TextAlign.center),
          ),
        ],
      ),
    );
  }
}
