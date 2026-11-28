import 'dart:convert';

import 'package:flutter/services.dart';

import '../../features/directory/directory.dart';

List<VisitChecklist>? _snapshot;

Future<List<VisitChecklist>> loadVisitChecklists() async {
  if (_snapshot != null) return _snapshot!;
  final j = jsonDecode(
    await rootBundle.loadString('assets/demo/specialty_checklists.json'),
  ) as Map<String, dynamic>;
  if (j['version'] != 1) {
    throw const FormatException('Unsupported reference snapshot');
  }
  return _snapshot = List.unmodifiable(
    (j['specialties'] as List).map(
      (e) => VisitChecklist.fromJson(Map<String, dynamic>.from(e as Map)),
    ),
  );
}
