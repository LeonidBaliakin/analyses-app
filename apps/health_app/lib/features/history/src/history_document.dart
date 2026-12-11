import 'dart:convert';

import 'package:design_system/design_system.dart';

import '../../../l10n/generated/app_localizations.dart';
import 'history_models.dart';
import 'history_view_model.dart';

/// Uses the same filtered rows, dates and events as the on-screen viewer.
String historyDocument(
  HistoryViewModel model,
  AppLocalizations l, {
  String profile = '',
}) {
  String esc(String value) => const HtmlEscape().convert(value);
  final visits = model.visits;
  final rows = model.rows
      .map(
        (row) =>
            '<tr><th>${esc(row.name)}<small>${esc(row.context)}</small></th>${visits.map((visit) => '<td>${model.visitPoints(row, visit).map((p) => '${esc(p.value)} ${esc(p.unit)}<small>${esc(p.source)} · ${esc(p.reference)}</small>${p.details.isEmpty ? '' : '<small>${esc(p.details)}</small>'}').join('<hr>')}</td>').join()}</tr>',
      )
      .join();
  return '''<!doctype html><html lang="${esc(l.localeName)}"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>${esc(l.analysisHistory)}</title><style>@page{size:landscape;margin:12mm}body{font:14px system-ui;color:${OrangePalette.cssHex(OrangePalette.light.ink)};margin:20px}table{border-collapse:collapse;width:100%}th,td{border:1px solid ${OrangePalette.cssHex(OrangePalette.light.line)};padding:8px;text-align:left;vertical-align:top}small{display:block;font-weight:normal}thead{display:table-header-group}tr{break-inside:avoid}button{padding:10px}@media print{button{display:none}body{margin:0}}h1{font-size:22px}</style><body><button onclick="window.print()">${esc(l.historyPrint)}</button><h1>${esc(l.analysisHistory)}</h1>${model.data.isDemo ? '<p>${esc(l.demoTitle)}</p>' : ''}<p>${esc(profile)}</p><p>${model.period.start} — ${model.period.end}</p><table><thead><tr><th>${esc(l.indicator)}</th>${visits.map((v) => '<th>${v.date}<small>${esc(historyVisitTime(v))} ${esc(v.source ?? '')}</small></th>').join()}</tr></thead><tbody>$rows</tbody></table>${model.showEvents ? '<h2>${esc(l.historyEvents)}</h2><ul>${model.events.map((e) => '<li>${e.start}${e.end == null ? '' : ' — ${e.end}'} · ${esc(e.name)} · ${esc(e.detail)}</li>').join()}</ul>' : ''}<footer>${esc(l.reportNoInterpretation)}</footer></body></html>''';
}

String historyText(
  HistoryViewModel model,
  AppLocalizations l, {
  String profile = '',
}) => [
  l.analysisHistory,
  if (model.data.isDemo) l.demoTitle,
  profile,
  '${model.period.start} — ${model.period.end}',
  for (final row in model.rows) ...[
    '${row.name} · ${row.context}',
    for (final point in model.visits.expand((v) => model.visitPoints(row, v)))
      '${point.date}: ${point.value} ${point.unit} · ${point.reference} · ${point.source} · ${point.details}',
  ],
  if (model.showEvents)
    for (final event in model.events)
      '${event.start}${event.end == null ? '' : ' — ${event.end}'}: ${event.name} · ${event.detail}',
  l.reportNoInterpretation,
].where((v) => v.isNotEmpty).join('\n');
