import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../presentation/demo_catalog.dart';
import '../view_models/result_presentation.dart';

class ResultReferenceScale extends StatelessWidget {
  const ResultReferenceScale({required this.result, super.key});
  final DemoResult result;
  @override
  Widget build(BuildContext context) {
    final scale = DemoReferenceScale(result),
        p = OrangePalette.of(context),
        l = AppLocalizations.of(context);
    if (!scale.valid) {
      return Text(
        result.reference,
        style: TextStyle(fontSize: 11, color: p.muted),
      );
    }
    final color = result.status == 'high'
        ? p.red
        : result.status == 'low'
        ? p.blue
        : p.green;
    return Semantics(
      label:
          '${l.resultUIValue}: ${result.current!.raw}; ${l.labReference}: ${result.reference}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 4),
          LayoutBuilder(
            builder: (context, c) => SizedBox(
              height: 20,
              child: Stack(
                children: [
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 5,
                    height: 10,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: p.paper,
                        border: Border.all(color: p.line),
                        borderRadius: BorderRadius.circular(9),
                      ),
                    ),
                  ),
                  Positioned(
                    left: c.maxWidth * scale.lower,
                    top: 5,
                    width: c.maxWidth * (scale.upper - scale.lower),
                    height: 10,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: p.greenSoft,
                        borderRadius: BorderRadius.circular(9),
                      ),
                    ),
                  ),
                  Positioned(
                    left: (c.maxWidth * scale.fraction - 5).clamp(
                      0,
                      (c.maxWidth - 10).clamp(0, double.infinity),
                    ),
                    top: 3,
                    width: 10,
                    height: 14,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: p.card,
                        border: Border.all(color: color, width: 2),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Text(
            result.reference,
            style: TextStyle(fontSize: 10, color: p.secondary),
          ),
        ],
      ),
    );
  }
}
