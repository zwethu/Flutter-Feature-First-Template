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

  // `bytes` keeps the box in memory, so the test needs no phone storage.
  setUp(() async {
    persistent = FeaturePersistentImpl(
      await Hive.openBox<FeatureModel>('test', bytes: Uint8List(0)),
    );
  });
  tearDown(Hive.close);

  test('getAll gives the newest first', () async {
    await persistent.saveAll([older, newer]);
    expect(persistent.getAll(), [newer, older]);
  });

  test('saveAll deletes the old models that are not in the new list', () async {
    await persistent.saveAll([older, newer]);
    await persistent.saveAll([newer]);
    expect(persistent.getAll(), [newer]);
  });

  test('save adds a model, or changes the one with the same id', () async {
    await persistent.save(older);
    await persistent.save(older.copyWith(title: 'New'));
    expect(persistent.getAll(), hasLength(1));
    expect(persistent.getById('a')?.title, 'New');
  });

  test('a model without an id is not saved', () async {
    await persistent.save(const FeatureModel(title: 'No id'));
    await persistent.saveAll(const [FeatureModel(title: 'No id')]);
    expect(persistent.getAll(), isEmpty);
  });

  test('delete and clear', () async {
    await persistent.saveAll([older, newer]);
    await persistent.delete('a');
    expect(persistent.getAll(), [newer]);
    await persistent.clear();
    expect(persistent.getAll(), isEmpty);
  });
}
