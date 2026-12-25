import 'dart:typed_data';

import 'package:flutter_feature_first_template/core/errors/app_exception.dart';
import 'package:flutter_feature_first_template/core/errors/result.dart';
import 'package:flutter_feature_first_template/features/feature/models/feature_model.dart';
import 'package:flutter_feature_first_template/features/feature/persistent/feature_persistent.dart';
import 'package:flutter_feature_first_template/features/feature/persistent/feature_persistent_impl.dart';
import 'package:flutter_feature_first_template/features/feature/repositories/feature_repository.dart';
import 'package:flutter_feature_first_template/features/feature/repositories/feature_repository_impl.dart';
import 'package:flutter_feature_first_template/features/feature/services/feature_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive_ce.dart';

void main() {
  final model = FeatureModel(id: 'a', title: 'A', createdAt: DateTime(2025));
  late FeaturePersistent persistent;
  late _FakeService service;
  late FeatureRepository repository;

  Matcher failsWith(AppErrorType type) => isA<Failure<Object?>>()
      .having((result) => result.error.type, 'type', type);

  // `bytes` keeps the box in memory, so the test needs no phone storage.
  setUp(() async {
    persistent = FeaturePersistentImpl(
      box: await Hive.openBox<FeatureModel>('test', bytes: Uint8List(0)),
      pendingBox: await Hive.openBox<String>('pending', bytes: Uint8List(0)),
    );
    service = _FakeService();
    repository =
        FeatureRepositoryImpl(service: service, persistent: persistent);
  });
  tearDown(Hive.close);

  test('add works offline, and sync sends it later', () async {
    service.error = AppErrorType.noInternet;
    final result = await repository.add(const FeatureModel(title: 'New'));
    final added = (result as Success<FeatureModel>).data;
    expect(repository.getAll(), [added]);
    expect(await repository.sync(), failsWith(AppErrorType.noInternet));
    expect(persistent.getPendingIds(), [added.id]);

    service.error = null;
    expect(await repository.sync(), isA<Success<void>>());
    expect(service.models, {added.id: added});
    expect(persistent.getPendingIds(), isEmpty);
  });

  test('sync sends a delete', () async {
    service.models['a'] = model;
    await repository.loadPage();
    await repository.delete('a');
    await repository.sync();
    expect(service.models, isEmpty);
    expect(persistent.getPendingIds(), isEmpty);
  });

  test('when the backend says no, its data comes back', () async {
    service.models['a'] = model;
    await repository.loadPage();
    await repository.update(model.copyWith(title: 'Bad'));
    service.saveError = AppErrorType.badInput;
    expect(await repository.sync(), failsWith(AppErrorType.badInput));
    expect(repository.getById('a'), model);
    expect(persistent.getPendingIds(), isEmpty);
  });

  test('loadPage gives null after the last page', () async {
    service.models['a'] = model;
    final result = await repository.loadPage();
    expect((result as Success<FeatureModel?>).data, isNull);
    expect(repository.getAll(), [model]);
  });
}

/// A small backend in memory.
class _FakeService implements FeatureService {
  final Map<String, FeatureModel> models = {};

  /// Every call fails with it.
  AppErrorType? error;

  /// Only [save] fails with it.
  AppErrorType? saveError;

  void _check([AppErrorType? other]) {
    final type = error ?? other;
    if (type != null) throw AppException(type);
  }

  @override
  Future<List<FeatureModel>> getPage({
    required int limit,
    FeatureModel? after,
  }) async {
    _check();
    return models.values.take(limit).toList();
  }

  @override
  Future<FeatureModel> getById(String id) async {
    _check();
    return models[id] ?? (throw const AppException(AppErrorType.notFound));
  }

  @override
  Future<void> save(FeatureModel model) async {
    _check(saveError);
    models[model.id!] = model;
  }

  @override
  Future<void> delete(String id) async {
    _check();
    models.remove(id);
  }
}
