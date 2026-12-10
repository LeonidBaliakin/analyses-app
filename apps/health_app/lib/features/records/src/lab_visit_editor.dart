import 'package:design_system/design_system.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medical_domain/medical_domain.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../../presentation/calendar_input.dart';
import '../../../presentation/category_presentation.dart';
import '../../../presentation/reference_widgets.dart';
import 'records_view_model.dart';
import 'record_editor.dart' show recordsErrorText, valueKindTitle;
import 'result_coding_fields.dart';
import 'result_coding_view_model.dart';

Future<bool> showLabVisitEditor(
  BuildContext context,
  RecordsViewModel model, {
  bool fromExample = false,
}) async {
  final editor = GlobalKey<_LabVisitEditorState>();
  var saved = false;
  await showReferenceSheet(
    context,
    AppLocalizations.of(context).labVisitEntryTitle,
    _LabVisitEditor(
      key: editor,
      model: model,
      fromExample: fromExample,
      onSaved: () => saved = true,
    ),
    beforeClose: () async => await editor.currentState?.canClose() ?? true,
    maxWidth: 640,
    fullscreen: MediaQuery.sizeOf(context).width <= 760,
    plainHeader: true,
    contentPadding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
  );
  return saved;
}

enum _ReferenceType { text, both, lower, upper }

class _ResultInput {
  _ResultInput(RecordsViewModel model)
    : id = model.newId(),
      coding = ResultCodingViewModel(model.terminology);

  final String id;
  final ResultCodingViewModel coding;
  final name = TextEditingController();
  final value = TextEditingController();
  final unit = TextEditingController();
  final reference = TextEditingController();
  final lower = TextEditingController();
  final upper = TextEditingController();
  final method = TextEditingController();
  final specimen = TextEditingController();
  AnalysisCategory category = AnalysisCategory.blood;
  ResultValueKind kind = ResultValueKind.numeric;
  _ReferenceType referenceType = _ReferenceType.both;
  bool get emptyBounds =>
      lower.text.trim().isEmpty && upper.text.trim().isEmpty;

  void updateSource(String laboratory) => coding.updateSource(
    name: name.text,
    unit: unit.text,
    laboratory: laboratory,
    specimen: specimen.text,
    method: method.text,
  );

  String get referenceText => switch (referenceType) {
    _ReferenceType.text => reference.text,
    _ReferenceType.both => emptyBounds ? '' : '${lower.text} – ${upper.text}',
    _ReferenceType.lower => '≥ ${lower.text}',
    _ReferenceType.upper => '≤ ${upper.text}',
  };

  void dispose() {
    coding.dispose();
    for (final controller in [
      name,
      value,
      unit,
      reference,
      lower,
      upper,
      method,
      specimen,
    ]) {
      controller.dispose();
    }
  }
}

class _LabVisitEditor extends StatefulWidget {
  const _LabVisitEditor({
    required this.model,
    required this.fromExample,
    required this.onSaved,
    super.key,
  });
  final RecordsViewModel model;
  final bool fromExample;
  final VoidCallback onSaved;

  @override
  State<_LabVisitEditor> createState() => _LabVisitEditorState();
}

class _LabVisitEditorState extends State<_LabVisitEditor> {
  final _form = GlobalKey<FormState>();
  final _date = TextEditingController();
  final _time = TextEditingController();
  final _source = TextEditingController();
  late final _visitId = widget.model.newId();
  late final _rows = [_ResultInput(widget.model)];
  final _removed = <_ResultInput>[];
  List<RecordMutation>? _pending;
  bool _busy = false, _failed = false, _dirty = false;
  bool? _russianDate;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final russian = Localizations.localeOf(context).languageCode == 'ru';
    if (_russianDate == russian) return;
    final date = _russianDate == null
        ? widget.model.today
        : _parsedDate(_date.text);
    _russianDate = russian;
    if (date != null) _date.text = _dateLabel(date);
  }

  CalendarDate? _parsedDate(String input) {
    final raw = input.trim();
    try {
      if (raw.contains('.')) {
        final value = DateFormat('dd.MM.yyyy', 'ru').parseStrict(raw);
        return CalendarDate(value.year, value.month, value.day);
      }
      return CalendarDate.parse(raw);
    } on FormatException {
      return null;
    } on ArgumentError {
      return null;
    }
  }

  String _dateLabel(CalendarDate date) => _russianDate == true
      ? DateFormat(
          'dd.MM.yyyy',
          'ru',
        ).format(DateTime(date.year, date.month, date.day))
      : date.toString();

  Future<void> _pickDate() async {
    final initial = _parsedDate(_date.text) ?? widget.model.today;
    final date = await pickCalendarDate(context, initial.toString());
    if (date != null) _setPicked(_date, _dateLabel(CalendarDate.parse(date)));
  }

  @override
  void dispose() {
    for (final controller in [_date, _time, _source]) {
      controller.dispose();
    }
    for (final row in [..._rows, ..._removed]) {
      row.dispose();
    }
    super.dispose();
  }

  void _changed() {
    _pending = null;
    _dirty = true;
    if (_failed) setState(() => _failed = false);
  }

  Future<bool> canClose() async {
    if (_busy) return false;
    if (!_dirty) return true;
    final l = AppLocalizations.of(context);
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(l.localDiscard),
            content: Text(l.localDiscardText),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(l.localKeepEditing),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(l.localClose),
              ),
            ],
          ),
        ) ??
        false;
  }

  int? _minute(String value) {
    final match = RegExp(r'^([01]\d|2[0-3]):([0-5]\d)$').firstMatch(value);
    return match == null
        ? null
        : int.parse(match.group(1)!) * 60 + int.parse(match.group(2)!);
  }

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    final l = AppLocalizations.of(context), model = widget.model;
    setState(() => _busy = true);
    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l.labVisitConfirmTitle),
          content: Text(l.labVisitConfirmBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l.localKeepEditing),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(l.labVisitConfirmSave),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
      _pending ??= [
        for (final row in _rows)
          RecordMutation(
            operationId: model.newId(),
            expectedRevision: 0,
            record: LabResult(
              id: row.id,
              profileId: RecordsViewModel.profileId,
              visitId: _visitId,
              visitMinuteOfDay: _minute(_time.text),
              date: _parsedDate(_date.text)!,
              laboratory: _source.text,
              name: row.name.text,
              category: row.category,
              value: SourceValue(row.value.text, row.kind),
              unit: row.unit.text,
              reference: row.referenceText,
              method: row.method.text,
              specimen: row.specimen.text,
              coding: row.coding.coding,
            ),
          ),
      ];
      final saved = await model.saveWithLocalOwner(
        _pending!,
        operationId: _visitId,
        defaultProfileName: l.labVisitDefaultProfile,
      );
      if (!mounted) return;
      if (saved) {
        widget.onSaved();
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l.labVisitSaved)));
        Navigator.pop(context);
      } else {
        setState(() => _failed = true);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String? _sourceValue(String? raw, ResultValueKind kind) {
    try {
      SourceValue(raw!, kind).validate();
      return null;
    } on InvalidRecord {
      return AppLocalizations.of(context).localValueInvalid;
    }
  }

  Widget _input(
    TextEditingController controller,
    String label, {
    Key? key,
    String? Function(String?)? validator,
    VoidCallback? updateSource,
    Widget? suffixIcon,
    TextInputType? keyboardType,
    String? hint,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: TextFormField(
      key: key,
      controller: controller,
      enabled: !_busy,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        suffixIcon: suffixIcon,
        floatingLabelBehavior: FloatingLabelBehavior.always,
      ),
      validator: validator,
      keyboardType: keyboardType,
      onChanged: (_) {
        _changed();
        updateSource?.call();
      },
    ),
  );

  Widget _pair(Widget first, Widget second) => LayoutBuilder(
    builder: (context, constraints) {
      final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
      final width = constraints.maxWidth;
      final fieldWidth = width >= 290 * scale ? (width - 10) / 2 : width;
      return Wrap(
        spacing: 10,
        children: [
          SizedBox(width: fieldWidth, child: first),
          SizedBox(width: fieldWidth, child: second),
        ],
      );
    },
  );

  Widget? _suggestions(
    TextEditingController field,
    Iterable<String> values,
    VoidCallback updateSource,
  ) {
    final options =
        values.where((value) => value.trim().isNotEmpty).toSet().toList()
          ..sort();
    if (options.isEmpty) return null;
    return PopupMenuButton<String>(
      icon: const Icon(Icons.arrow_drop_down),
      onSelected: (value) {
        field.text = value;
        _changed();
        updateSource();
      },
      itemBuilder: (_) => [
        for (final value in options)
          PopupMenuItem(value: value, child: Text(value)),
      ],
    );
  }

  void _setPicked(TextEditingController field, String? text) {
    if (!mounted || text == null) return;
    field.text = text;
    _changed();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final previous = widget.model
        .ofKind(RecordKind.result)
        .map((entry) => entry.record as LabResult)
        .toList();
    void updateSource() {
      for (final row in _rows) {
        row.updateSource(_source.text);
      }
    }

    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.fromExample)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(l.labVisitFromExample),
            ),
          PaperCard(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _input(
                  _source,
                  l.labVisitSourceLabel,
                  hint: l.labVisitSource,
                  key: const Key('record-laboratory'),
                  validator: (text) =>
                      text!.trim().isEmpty ? l.localRequired : null,
                  updateSource: updateSource,
                  suffixIcon: _suggestions(
                    _source,
                    previous.map((r) => r.laboratory),
                    updateSource,
                  ),
                ),
                _pair(
                  _input(
                    _date,
                    l.labVisitDate,
                    hint: _russianDate == true
                        ? l.labVisitRussianDateHint
                        : l.localDateHint,
                    key: const Key('record-date'),
                    validator: (text) => _parsedDate(text ?? '') == null
                        ? l.localDateInvalid
                        : null,
                    suffixIcon: IconButton(
                      tooltip: l.chooseDate,
                      onPressed: _busy ? null : _pickDate,
                      icon: const Icon(Icons.calendar_today_outlined),
                    ),
                  ),
                  _input(
                    _time,
                    l.labVisitTime,
                    key: const Key('visit-time'),
                    validator: (text) => text!.isEmpty || _minute(text) != null
                        ? null
                        : l.labVisitTimeInvalid,
                    suffixIcon: IconButton(
                      tooltip: l.chooseTime,
                      onPressed: _busy
                          ? null
                          : () async => _setPicked(
                              _time,
                              await pickLocalTime(context, _time.text),
                            ),
                      icon: const Icon(Icons.schedule),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SectionHeading(l.labVisitIndicators),
          const SizedBox(height: 8),
          for (final (index, row) in _rows.indexed)
            _result(row, index, previous),
          OutlinedButton.icon(
            onPressed: _busy
                ? null
                : () => setState(() {
                    _rows.add(_ResultInput(widget.model));
                    _changed();
                  }),
            icon: const Icon(Icons.add),
            label: Text(l.labVisitAddIndicator),
          ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: _busy ? null : _submit,
            child: Text(l.labVisitSave),
          ),
          if (_failed)
            Semantics(
              liveRegion: true,
              child: Text(
                recordsErrorText(l, widget.model.error ?? RecordsError.save),
              ),
            ),
        ],
      ),
    );
  }

  Widget _result(_ResultInput row, int index, List<LabResult> previous) {
    final l = AppLocalizations.of(context);
    Key key(String name) =>
        Key(index == 0 ? 'record-$name' : 'visit-${row.id}-$name');
    void update() => row.updateSource(_source.text);
    String? number(String? text) => _sourceValue(text, ResultValueKind.numeric);
    Widget lower() => _input(
      row.lower,
      l.labVisitLower,
      key: key('lower'),
      validator: (text) =>
          row.referenceType == _ReferenceType.both && row.emptyBounds
          ? null
          : number(text),
    );
    Widget upper() => _input(
      row.upper,
      l.labVisitUpper,
      key: key('upper'),
      validator: (text) {
        if (row.referenceType == _ReferenceType.both && row.emptyBounds) {
          return null;
        }
        final invalid = number(text);
        if (invalid != null ||
            row.referenceType != _ReferenceType.both ||
            number(row.lower.text) != null) {
          return invalid;
        }
        return LabReferenceRange.parse(row.referenceText) == null
            ? l.labVisitReferenceOrder
            : null;
      },
    );
    return Padding(
      key: ValueKey(row.id),
      padding: const EdgeInsets.only(bottom: 10),
      child: PaperCard(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _input(
                    row.name,
                    l.labVisitIndicator,
                    hint: l.labVisitIndicatorHint,
                    key: key('name'),
                    validator: (text) =>
                        text!.trim().isEmpty ? l.localRequired : null,
                    updateSource: update,
                    suffixIcon: _suggestions(
                      row.name,
                      previous.map((r) => r.name),
                      update,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                IconButton.outlined(
                  tooltip: l.labVisitRemoveIndicator,
                  onPressed: _busy
                      ? null
                      : () => setState(() {
                          _rows.remove(row);
                          _removed.add(row);
                          if (_rows.isEmpty) {
                            _rows.add(_ResultInput(widget.model));
                          }
                          _changed();
                        }),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            _pair(
              _input(
                row.value,
                l.labVisitValue,
                key: key('value'),
                validator: (text) => _sourceValue(text, row.kind),
              ),
              _input(
                row.unit,
                l.labVisitUnit,
                hint: l.labVisitUnitHint,
                key: key('unit'),
                updateSource: update,
              ),
            ),
            AppSelect<_ReferenceType>(
              label: l.labVisitReferenceType,
              inlineLabel: true,
              value: row.referenceType,
              options: [
                AppSelectOption(
                  value: _ReferenceType.text,
                  label: l.labVisitReferenceText,
                ),
                AppSelectOption(
                  value: _ReferenceType.both,
                  label: l.labVisitReferenceBoth,
                ),
                AppSelectOption(
                  value: _ReferenceType.lower,
                  label: l.labVisitReferenceLower,
                ),
                AppSelectOption(
                  value: _ReferenceType.upper,
                  label: l.labVisitReferenceUpper,
                ),
              ],
              onChanged: _busy
                  ? null
                  : (type) => setState(() {
                      row.referenceType = type;
                      _changed();
                    }),
            ),
            const SizedBox(height: 10),
            if (row.referenceType == _ReferenceType.text)
              _input(row.reference, l.localReference, key: key('reference')),
            if (row.referenceType == _ReferenceType.both)
              _pair(lower(), upper())
            else if (row.referenceType == _ReferenceType.lower)
              lower()
            else if (row.referenceType == _ReferenceType.upper)
              upper(),
            QuietFold(
              title: Text(l.labVisitAdvanced),
              children: [
                AppSelect<ResultValueKind>(
                  label: l.localValueKind,
                  value: row.kind,
                  options: [
                    for (final kind in ResultValueKind.values)
                      AppSelectOption(
                        value: kind,
                        label: valueKindTitle(l, kind),
                      ),
                  ],
                  onChanged: _busy
                      ? null
                      : (kind) => setState(() {
                          row.kind = kind;
                          _changed();
                        }),
                ),
                const SizedBox(height: 10),
                AppSelect<AnalysisCategory>(
                  label: l.localCategory,
                  value: row.category,
                  options: [
                    for (final c in AnalysisCategory.values)
                      AppSelectOption(
                        value: c,
                        label: categoryPresentation(context, c).title,
                      ),
                  ],
                  onChanged: _busy
                      ? null
                      : (category) => setState(() {
                          row.category = category;
                          _changed();
                        }),
                ),
                const SizedBox(height: 10),
                _input(row.method, l.localMethod, updateSource: update),
                _input(row.specimen, l.localSpecimen, updateSource: update),
                AbsorbPointer(
                  absorbing: _busy,
                  child: ResultCodingFields(
                    model: row.coding,
                    onChanged: _changed,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
