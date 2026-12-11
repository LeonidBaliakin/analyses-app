import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';

enum HomeGuideStep {
  configure,
  addWidget,
  openMetrics,
  pickMetric,
  format,
  visibility,
  save,
  expand,
  order,
  move,
  firstAnalysis;

  bool get inConfiguration => index >= addWidget.index && index <= save.index;
  int get number => this == firstAnalysis ? 1 : index + 1;
  int get total => this == firstAnalysis ? 1 : firstAnalysis.index;
  HomeGuideStep? get previous => number > 1 ? values[index - 1] : null;
  HomeGuideStep? get next => number < total ? values[index + 1] : null;

  String instruction(AppLocalizations l) => switch (this) {
    configure => l.homeGuideConfigure,
    addWidget => l.homeGuideSpecialWidget,
    openMetrics => l.homeGuideOpenMetrics,
    pickMetric => l.homeGuidePickMetric,
    format => l.homeGuideFormat,
    visibility => l.homeGuideVisibility,
    save => l.homeGuideSave,
    expand => l.homeGuideExpand,
    order => l.homeGuideOrder,
    move => l.homeGuideMove,
    firstAnalysis => l.homeGuideEmpty,
  };
}

class HomeGuideTarget extends StatelessWidget {
  const HomeGuideTarget({
    required this.highlight,
    required this.child,
    super.key,
  });
  final bool highlight;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!highlight) return child;
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        border: Border.all(color: OrangePalette.tourHighlight, width: 2),
        borderRadius: BorderRadius.circular(10),
      ),
      child: child,
    );
  }
}

class HomeGuideCard extends StatelessWidget {
  const HomeGuideCard({
    required this.step,
    required this.onStep,
    required this.onClose,
    this.action,
    super.key,
  });
  final HomeGuideStep step;
  final ValueChanged<HomeGuideStep> onStep;
  final VoidCallback onClose;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return PaperCard(
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            liveRegion: true,
            child: Text(
              l.introductionStep(step.number, step.total),
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          Text(step.instruction(l)),
          Wrap(
            spacing: 6,
            children: [
              ?action,
              if (step.previous case final previous?)
                TextButton(
                  onPressed: () => onStep(previous),
                  child: Text(l.introductionBack),
                ),
              if (step.next case final next?)
                TextButton(
                  onPressed: () => onStep(next),
                  child: Text(l.introductionNext),
                ),
              TextButton(onPressed: onClose, child: Text(l.close)),
            ],
          ),
        ],
      ),
    );
  }
}
