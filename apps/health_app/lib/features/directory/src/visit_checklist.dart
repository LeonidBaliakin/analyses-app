import 'package:material_ui/material_ui.dart';
import 'package:design_system/design_system.dart';
import 'package:medical_domain/medical_domain.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../../presentation/reference_widgets.dart';

final class VisitChecklistItem {
  VisitChecklistItem.fromJson(Map<String, dynamic> j)
    : ru = j['ru'] as String,
      en = j['en'] as String,
      pattern = j['pattern'] as String?,
      testIds = Set.unmodifiable((j['testIds'] as List).cast<String>());
  final String ru, en;
  final String? pattern;
  final Set<String> testIds;
  String label(String language) => language == 'ru' ? ru : en;
}

final class VisitChecklist {
  VisitChecklist.fromJson(Map<String, dynamic> j)
    : id = j['id'] as String,
      ru = j['ru'] as String,
      en = j['en'] as String,
      noteRu = j['noteRu'] as String,
      noteEn = j['noteEn'] as String,
      items = List.unmodifiable(
        (j['items'] as List).map(
          (e) =>
              VisitChecklistItem.fromJson(Map<String, dynamic>.from(e as Map)),
        ),
      );
  final String id, ru, en, noteRu, noteEn;
  final List<VisitChecklistItem> items;
  String label(String language) => language == 'ru' ? ru : en;
}

final class ChecklistEvidence {
  const ChecklistEvidence({
    required this.name,
    required this.date,
    this.indicatorId = '',
    this.isDemo = false,
    this.outsideRange = false,
  });
  final String name, indicatorId;
  final CalendarDate date;
  final bool isDemo, outsideRange;
}

enum ChecklistStatus { present, old, missing }

final class VisitChecklistRow {
  const VisitChecklistRow(this.item, this.status, this.date, this.outsideRange);
  final VisitChecklistItem item;
  final ChecklistStatus status;
  final CalendarDate? date;
  final bool outsideRange;
}

/// Read-only document discovery, not result equivalence or a prescription.
/// Prototype regex/183-day labels apply solely to the synthetic demonstration.
final class VisitChecklistViewModel extends ChangeNotifier {
  VisitChecklistViewModel({
    required this.load,
    required this.specialtyId,
    required this.sourceSpecialty,
    required this.evidence,
    required this.today,
  });
  final Future<List<VisitChecklist>> Function() load;
  final String specialtyId, sourceSpecialty;
  final List<ChecklistEvidence> evidence;
  final CalendarDate today;
  VisitChecklist? checklist;
  bool loading = false, failed = false, _disposed = false;
  Future<void> refresh() async {
    if (loading) return;
    loading = true;
    failed = false;
    notifyListeners();
    try {
      final all = await load();
      checklist = all
          .where(
            (c) =>
                c.id == specialtyId ||
                c.ru == sourceSpecialty.toLowerCase().trim(),
          )
          .firstOrNull;
    } catch (_) {
      failed = true;
    } finally {
      loading = false;
      if (!_disposed) notifyListeners();
    }
  }

  List<VisitChecklistRow> get rows => [
    for (final item in checklist?.items ?? <VisitChecklistItem>[]) _row(item),
  ];
  VisitChecklistRow _row(VisitChecklistItem item) {
    const explicit = {
      'Глюкоза': 'indicator.glucose.plasma',
      'Креатинин': 'indicator.creatinine.serum',
    };
    final matched =
        evidence
            .where(
              (e) => e.isDemo
                  ? item.pattern != null &&
                        RegExp(
                          item.pattern!,
                          caseSensitive: false,
                        ).hasMatch(e.name)
                  : explicit[item.ru] != null
                  ? e.indicatorId == explicit[item.ru]
                  : e.name == item.ru || e.name == item.en,
            )
            .toList()
          ..sort((a, b) => b.date.compareTo(a.date));
    if (matched.isEmpty) {
      return VisitChecklistRow(item, ChecklistStatus.missing, null, false);
    }
    final latest = matched.first;
    final old =
        latest.isDemo &&
        DateTime.utc(today.year, today.month, today.day)
                .difference(
                  DateTime.utc(
                    latest.date.year,
                    latest.date.month,
                    latest.date.day,
                  ),
                )
                .inDays >
            183;
    return VisitChecklistRow(
      item,
      old ? ChecklistStatus.old : ChecklistStatus.present,
      latest.date,
      matched.any((e) => e.isDemo && e.outsideRange),
    );
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

Future<void> showVisitChecklist(
  BuildContext context, {
  required VisitChecklistViewModel model,
  VoidCallback? onShare,
  void Function(Set<String>, String)? onFindTests,
}) async {
  final l = AppLocalizations.of(context);
  model.refresh();
  try {
    await showReferenceSheet(
      context,
      l.visitChecklistTitle(
        l.localeName == 'ru'
            ? model.sourceSpecialty.toLowerCase()
            : model.sourceSpecialty,
      ),
      ListenableBuilder(
        listenable: model,
        builder: (context, _) {
          final l = AppLocalizations.of(context),
              p = OrangePalette.of(context),
              rows = model.rows;
          final missing = rows
              .where((r) => r.status != ChecklistStatus.present)
              .toList();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l.visitChecklistNotice,
                style: TextStyle(fontSize: 12, color: p.muted),
              ),
              if (model.evidence.any((e) => !e.isDemo))
                Text(
                  l.visitChecklistRealNotice,
                  style: TextStyle(fontSize: 12, color: p.muted),
                ),
              if (model.loading) const LinearProgressIndicator(),
              if (model.failed)
                TextButton(onPressed: model.refresh, child: Text(l.retry)),
              if (!model.loading && !model.failed && model.checklist == null)
                Text(l.visitChecklistUnavailable),
              if (model.checklist case final checklist?) ...[
                if ((l.localeName == 'ru' ? checklist.noteRu : checklist.noteEn)
                    .isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      l.localeName == 'ru'
                          ? checklist.noteRu
                          : checklist.noteEn,
                      style: TextStyle(fontSize: 12, color: p.secondary),
                    ),
                  ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    StatusPill(
                      label: l.visitChecklistPresent(
                        rows.length - missing.length,
                      ),
                      color: p.green,
                      background: p.greenSoft,
                    ),
                    StatusPill(
                      label: l.visitChecklistMissing(missing.length),
                      color: p.muted,
                      background: p.paper,
                    ),
                  ],
                ),
                for (final (i, row) in rows.indexed)
                  Container(
                    key: ValueKey('checklist-row-$i'),
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    decoration: BoxDecoration(
                      border: Border(bottom: BorderSide(color: p.line)),
                    ),
                    child: LayoutBuilder(
                      builder: (context, c) {
                        final status = Text(
                          row.status == ChecklistStatus.missing
                              ? l.visitChecklistNoData
                              : row.status == ChecklistStatus.old
                              ? l.visitChecklistOld('${row.date}')
                              : l.visitChecklistHasData('${row.date}'),
                          style: TextStyle(
                            fontSize: 11,
                            color: row.status == ChecklistStatus.present
                                ? p.green
                                : p.muted,
                          ),
                        );
                        final name = Text(
                          '${row.item.label(l.localeName)}${row.outsideRange ? ' · ${l.outOfRange}' : ''}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        );
                        return c.maxWidth < 300 ||
                                MediaQuery.textScalerOf(context).scale(13) > 20
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  name,
                                  const SizedBox(height: 4),
                                  status,
                                ],
                              )
                            : Row(
                                children: [
                                  Expanded(child: name),
                                  const SizedBox(width: 8),
                                  SizedBox(width: 105, child: status),
                                ],
                              );
                      },
                    ),
                  ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton(
                      onPressed: onShare == null
                          ? null
                          : () {
                              Navigator.of(context).pop();
                              onShare();
                            },
                      child: Text(l.visitChecklistShare),
                    ),
                    if (missing.isNotEmpty)
                      FilledButton(
                        onPressed: onFindTests == null
                            ? null
                            : () {
                                final ids = missing
                                    .expand((r) => r.item.testIds)
                                    .toSet();
                                Navigator.of(context).pop();
                                onFindTests(ids, missing.first.item.ru);
                              },
                        child: Text(l.visitChecklistFind),
                      ),
                  ],
                ),
              ],
            ],
          );
        },
      ),
    );
  } finally {
    model.dispose();
  }
}
