import 'package:flutter_test/flutter_test.dart';
import 'package:health_app/features/documents/src/view_models/visit_list_view_model.dart';

import 'upload_context_view_model_test.dart';

void main() {
  test('custom reason persists, filters by exact raw reason, and clearing survives recreation', () async {
    final repository = MemoryContexts();
    final visits = List.generate(9, (_) => <String>[]);
    final a = VisitListViewModel(visits, repository: repository);
    await a.load();
    expect(await a.addReason('Sanatorium «Sosny», March'), isTrue);
    await a.setReason(0, 'Sanatorium «Sosny», March');
    a.selectFilter('Sanatorium «Sosny», March');
    expect(a.visible, [0]);
    await a.settled;
    a.dispose();
    final b = VisitListViewModel(visits, repository: repository);
    await b.load();
    expect(b.reasons[0], 'Sanatorium «Sosny», March');
    expect(b.customReasons, ['Sanatorium «Sosny», March']);
    await b.setReason(0, '');
    b.dispose();
    final c = VisitListViewModel(visits, repository: repository);
    await c.load();
    expect(c.reasons[0], '');
    c.dispose();
  });
}
