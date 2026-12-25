import 'dart:io';

import 'package:flutter_feature_first_template/features/feature/models/feature_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive_ce.dart';

void main() {
  final model = FeatureModel(
    id: '1',
    title: 'Hello',
    createdAt: DateTime.utc(2026, 12, 25),
  );

  test('toJson and fromJson give the same model back', () {
    expect(FeatureModel.fromJson(model.toJson()), model);
  });

  test('missing data gives null, not a crash', () {
    expect(FeatureModel.fromJson(const {}), const FeatureModel());
  });

  test('an id that is a number becomes text', () {
    expect(FeatureModel.fromJson(const {'id': 1}).id, '1');
  });

  test('copyWith changes only what you give it', () {
    final copy = model.copyWith(title: 'New');
    expect(copy.title, 'New');
    expect(copy.id, model.id);
    expect(copy.createdAt, model.createdAt);
    expect(copy, isNot(model));
  });

  test('toString shows the fields', () {
    expect(model.toString(), contains('title: Hello'));
  });

  test('Hive gives the same model back after a restart', () async {
    final folder = await Directory.systemTemp.createTemp('hive_test');
    Hive
      ..init(folder.path)
      ..registerAdapter(FeatureModelAdapter());
    addTearDown(() async {
      await Hive.close();
      await folder.delete(recursive: true);
    });

    var box = await Hive.openBox<FeatureModel>('features');
    await box.put('full', model);
    await box.put('empty', const FeatureModel());
    await box.close();

    // Opens the file again, like a new start of the app.
    box = await Hive.openBox<FeatureModel>('features');
    final full = box.get('full')!;
    expect(full.id, model.id);
    expect(full.title, model.title);
    expect(full.createdAt!.isAtSameMomentAs(model.createdAt!), isTrue);
    expect(box.get('empty'), const FeatureModel());
  });
}
