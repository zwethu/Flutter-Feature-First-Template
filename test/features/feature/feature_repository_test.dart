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
  final older = FeatureModel(id: 'a', title: 'A', createdAt: DateTime(2025));
  final newer = FeatureModel(id: 'b', title: 'B', createdAt: DateTime(2026));
  late FeaturePersistent persistent;

  FeatureRepository make({AppErrorType? error, FeaturePersistent? phone}) =>
      FeatureRepositoryImpl(
        service: _FakeService([newer, older], error),
        persistent: phone ?? persistent,
      );

  // `bytes` keeps the box in memory, so the test needs no phone storage.
  setUp(() async {
    persistent = FeaturePersistentImpl(
      await Hive.openBox<FeatureModel>('test', bytes: Uint8List(0)),
    );
  });
  tearDown(Hive.close);

  test('the first page is saved', () async {
    final repository = make();
    expect(repository.getSaved(), isEmpty);
    final result = await repository.getPage();
    expect((result as Success<List<FeatureModel>>).data, [newer, older]);
    expect(repository.getSaved(), [newer, older]);
    expect(repository.getSavedById('a'), older);
  });

  test('the next page starts after the last model, and is not saved', () async {
    final repository = make();
    final result = await repository.getPage(after: newer);
    expect((result as Success<List<FeatureModel>>).data, [older]);
    expect(repository.getSaved(), isEmpty);
  });

  test('add, update and delete also change the saved data', () async {
    final repository = make();
    await repository.getPage();

    final result = await repository.add(const FeatureModel(title: 'C'));
    final added = (result as Success<FeatureModel>).data;
    expect(repository.getSavedById(added.id!), added);

    await repository.update(older.copyWith(title: 'New'));
    expect(repository.getSavedById('a')?.title, 'New');

    await repository.delete('a');
    expect(repository.getSavedById('a'), isNull);
  });

  test('when the backend fails, the saved data does not change', () async {
    await persistent.saveAll([older]);
    final repository = make(error: AppErrorType.noInternet);

    final results = <Result<Object?>>[
      await repository.getPage(),
      await repository.getById('a'),
      await repository.add(newer),
      await repository.update(older.copyWith(title: 'New')),
      await repository.delete('a'),
    ];
    for (final result in results) {
      expect(
        result,
        isA<Failure<Object?>>()
            .having((r) => r.error.type, 'type', AppErrorType.noInternet),
      );
    }
    expect(repository.getSaved(), [older]);
  });

  test('when only the phone fails, the result is still Success', () async {
    final repository = make(phone: _FullPhone());
    expect(await repository.getPage(), isA<Success<List<FeatureModel>>>());
    expect(await repository.add(newer), isA<Success<FeatureModel>>());
    expect(await repository.delete('a'), isA<Success<void>>());
  });

  test('clearSaved deletes the saved data', () async {
    final repository = make();
    await repository.getPage();
    await repository.clearSaved();
    expect(repository.getSaved(), isEmpty);
  });
}

/// A small backend in memory. When [error] is not null, every call fails.
class _FakeService implements FeatureService {
  _FakeService(this.models, this.error);

  final List<FeatureModel> models;
  final AppErrorType? error;

  void _check() {
    final type = error;
    if (type != null) throw AppException(type);
  }

  @override
  Future<List<FeatureModel>> getPage({
    required int limit,
    FeatureModel? after,
  }) async {
    _check();
    final start = after == null ? 0 : models.indexOf(after) + 1;
    return models.skip(start).take(limit).toList();
  }

  @override
  Future<FeatureModel> getById(String id) async {
    _check();
    return models.firstWhere((model) => model.id == id);
  }

  @override
  Future<FeatureModel> add(FeatureModel model) async {
    _check();
    return model.copyWith(id: 'new');
  }

  @override
  Future<FeatureModel> update(FeatureModel model) async {
    _check();
    return model;
  }

  @override
  Future<void> delete(String id) async => _check();
}

/// A phone that can not save anything.
class _FullPhone extends Fake implements FeaturePersistent {
  @override
  Future<void> save(FeatureModel model) async => throw Exception('Full');

  @override
  Future<void> saveAll(List<FeatureModel> models) async =>
      throw Exception('Full');

  @override
  Future<void> delete(String id) async => throw Exception('Full');
}
