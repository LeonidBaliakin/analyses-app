import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:medical_domain/medical_domain.dart';

import '../../../l10n/generated/app_localizations.dart';
import 'access_models.dart';
import 'sharing_view_model.dart';

class DemoAccessList extends StatelessWidget {
  const DemoAccessList({
    required this.model,
    required this.incoming,
    this.onOpen,
    super.key,
  });
  final SharingViewModel model;
  final bool incoming;
  final ValueChanged<DemoAccessEntry>? onOpen;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: model,
    builder: (context, _) {
      final l = AppLocalizations.of(context), p = OrangePalette.of(context);
      String date(CalendarDate value) =>
          DateFormat(l.localeName == 'ru' ? 'dd.MM.yy' : 'MM/dd/yy')
              .format(DateTime.utc(value.year, value.month, value.day));
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l.accessDemoNotice,
            style: TextStyle(fontSize: 12, color: p.muted),
          ),
          for (final e in model.entries(incoming: incoming))
            Container(
              key: ValueKey('access-${e.id}'),
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: p.line)),
              ),
              child: LayoutBuilder(
                builder: (context, c) {
                  final name = e.name.isNotEmpty
                      ? e.name
                      : e.relation == 'mother'
                      ? l.accessMother
                      : l.accessVisitLink;
                  final status = switch (e.status) {
                    AccessStatus.open => l.accessOpen,
                    AccessStatus.expired => l.accessExpired,
                    AccessStatus.closed => l.accessClosed,
                    AccessStatus.requested => l.accessRequested,
                  };
                  final color = e.status == AccessStatus.open
                      ? p.green
                      : e.status == AccessStatus.closed
                      ? p.red
                      : p.muted;
                  final metadata = Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        e.incoming
                            ? (e.relation == 'mother'
                                  ? l.accessMother
                                  : l.accessPatient)
                            : e.permanent
                            ? l.accessPermanent
                            : l.accessOneDay,
                        style: TextStyle(fontSize: 12, color: p.secondary),
                      ),
                      Text(
                        l.accessOpenedDate(date(e.opened)),
                        style: TextStyle(fontSize: 11, color: p.muted),
                      ),
                      if (e.closed != null)
                        Text(
                          l.accessClosedDate(date(e.closed!)),
                          style: TextStyle(fontSize: 11, color: p.muted),
                        ),
                      if (e.lastViewed.isNotEmpty)
                        Text(
                          l.accessViewedDate(e.lastViewed),
                          style: TextStyle(fontSize: 11, color: p.muted),
                        ),
                      if (e.incoming && e.status == AccessStatus.open)
                        Text(
                          l.accessAnalysisDate(e.lastAnalysis),
                          style: TextStyle(fontSize: 11, color: p.muted),
                        ),
                      if (e.incoming && e.status != AccessStatus.open)
                        Text(
                          l.accessDataHidden,
                          style: TextStyle(fontSize: 11, color: p.muted),
                        ),
                    ],
                  );
                  final actions = Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      StatusPill(
                        label: status,
                        color: color,
                        background: e.status == AccessStatus.open
                            ? p.greenSoft
                            : p.paper,
                      ),
                      if (!e.incoming && e.status == AccessStatus.open)
                        OutlinedButton(
                          onPressed: () => model.closeAccess(e.id),
                          child: Text(l.accessCloseAction),
                        ),
                      if (!e.incoming &&
                          e.status == AccessStatus.closed &&
                          e.permanent)
                        OutlinedButton(
                          onPressed: () => model.reopenAccess(e.id),
                          child: Text(l.accessReopenAction),
                        ),
                      if (e.incoming && e.status == AccessStatus.open)
                        FilledButton(
                          onPressed: onOpen == null ? null : () => onOpen!(e),
                          child: Text(l.accessViewAction),
                        ),
                      if (e.incoming && e.status == AccessStatus.closed)
                        OutlinedButton(
                          onPressed: () => model.requestAccess(e.id),
                          child: Text(l.accessRequestAction),
                        ),
                      if (e.incoming && e.status == AccessStatus.requested)
                        OutlinedButton(
                          onPressed: null,
                          child: Text(l.accessWaiting),
                        ),
                    ],
                  );
                  return c.maxWidth < 640 ||
                          MediaQuery.textScalerOf(context).scale(13) > 20
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            metadata,
                            const SizedBox(height: 8),
                            actions,
                          ],
                        )
                      : Row(
                          children: [
                            Expanded(child: metadata),
                            const SizedBox(width: 12),
                            Flexible(child: actions),
                          ],
                        );
                },
              ),
            ),
        ],
      );
    },
  );
}
