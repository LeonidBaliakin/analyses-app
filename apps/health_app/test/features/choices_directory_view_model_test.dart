import 'package:flutter_test/flutter_test.dart';
import 'package:health_app/features/directory/directory.dart';
import 'package:provider_directory/provider_directory.dart';

void main() {
  test('restores only available IDs and retains city-specific choices across restart', () async {
    final stored = <String, List<String>>{
      'directory.city': ['spb'],
      'directory.tests.spb': ['test.ferritin', 'invalid.test'],
      'directory.specialties.spb': ['specialty.surgery', 'invalid.specialty'],
    };
    final catalog = bundledDirectory();
    final model = DirectoryViewModel(
      catalog: catalog,
      initialSelections: stored,
      saveSelection: (key, ids) async {
        stored[key] = ids.toList();
        return true;
      },
    );
    addTearDown(model.dispose);
    expect(model.testIds, {'test.ferritin'});
    expect(model.specialtyIds, {'specialty.surgery'});
    model.selectCity(DirectoryCity.voronezh);
    expect(model.testIds, isEmpty);
    expect(model.specialtyIds, isEmpty);
    model.toggleTest('test.urinalysis');
    model.selectSpecialty('specialty.obstetrics-gynecology');
    model.selectCity(DirectoryCity.spb);
    expect(model.testIds, {'test.ferritin'});
    expect(model.specialtyIds, {'specialty.surgery'});
    await model.selectionsSettled;
    final restarted = DirectoryViewModel(
      catalog: catalog,
      initialSelections: stored,
    );
    addTearDown(restarted.dispose);
    expect(restarted.city, DirectoryCity.spb);
    expect(restarted.testIds, {'test.ferritin'});
    restarted.selectCity(DirectoryCity.voronezh);
    expect(restarted.testIds, {'test.urinalysis'});
    expect(restarted.specialtyIds, {'specialty.obstetrics-gynecology'});
  });

  test('refresh keeps current valid specialties and exposes retry of failed persistence', () async {
    var fail = true;
    final stored = <String, List<String>>{};
    final model = DirectoryViewModel(
      catalog: bundledDirectory(),
      refreshCatalog: () async => bundledDirectory(),
      saveSelection: (key, ids) async {
        if (fail) return false;
        stored[key] = ids.toList();
        return true;
      },
    );
    addTearDown(model.dispose);
    model.selectSpecialty('specialty.surgery');
    model.toggleTest('test.ferritin');
    await model.selectionsSettled;
    expect(model.selectionSaveFailed, isTrue);
    await model.refresh();
    expect(model.specialtyIds, {'specialty.surgery'});
    expect(model.testIds, {'test.ferritin'});
    fail = false;
    model.retrySelectionSave();
    await model.selectionsSettled;
    expect(model.selectionSaveFailed, isFalse);
    expect(stored['directory.tests.spb'], ['test.ferritin']);
    expect(stored['directory.specialties.spb'], ['specialty.surgery']);
  });

  test('mapping requests add available specialties without replacing prior selections', () {
    final model = DirectoryViewModel(catalog: bundledDirectory());
    addTearDown(model.dispose);
    model.selectSpecialty('specialty.surgery');
    model.addRequestedSpecialties({
      'specialty.hematology',
      'unknown',
    }, 'Unmapped source');
    expect(model.specialtyIds, {'specialty.surgery', 'specialty.hematology'});
    expect(model.specialtyId, isNull);
    expect(model.doctorQuery, isEmpty);
    model.addRequestedSpecialties({'unknown'}, 'Unmapped source');
    expect(model.doctorQuery, 'Unmapped source');
    expect(model.specialtyIds, {'specialty.surgery', 'specialty.hematology'});
  });
}
