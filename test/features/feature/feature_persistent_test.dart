import 'dart:typed_data';

import 'package:flutter_feature_first_template/features/feature/models/feature_model.dart';
import 'package:flutter_feature_first_template/features/feature/persistent/feature_persistent.dart';
import 'package:flutter_feature_first_template/features/feature/persistent/feature_persistent_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive_ce.dart';

void main() {
  final older = FeatureModel(id: 'a', title: 'A', createdAt: DateTime(2025));
  final newer = FeatureModel(id: 'b', title: 'B', createdAt: DateTime(2026));
  late FeaturePersistent persistent;

  List<FeatureModel> all() => persistent.getAll();

  // `bytes` keeps the box in memory, so the test needs no phone storage.
  setUp(() async {
    persistent = FeaturePersistentImpl(
      box: await Hive.openBox<FeatureModel>('test', bytes: Uint8List(0)),
      pendingBox: await Hive.openBox<String>('pending', bytes: Uint8List(0)),
    );
  });
  tearDown(Hive.close);

  test('replace deletes old models, but keeps waiting changes', () async {
    await persistent.saveFromBackend([older], replace: true);
    await persistent.saveChange(const FeatureModel(id: 'c'));
    await persistent.saveFromBackend([newer], replace: true);
    expect(all().map((model) => model.id), ['b', 'c']);
  });

  test('the backend does not change a model with a waiting change', () async {
    await persistent.saveChange(older.copyWith(title: 'Mine'));
    await persistent.deleteChange('b');
    await persistent.saveFromBackend([newer, older], replace: true);
    expect(all().single.title, 'Mine');
    expect(persistent.getPending('a'), PendingChange.save);
    expect(persistent.getPending('b'), PendingChange.delete);
  });

  test('clear deletes everything', () async {
    await persistent.saveChange(older);
    await persistent.clear();
    expect(all(), isEmpty);
    expect(persistent.getPendingIds(), isEmpty);
  });
}
