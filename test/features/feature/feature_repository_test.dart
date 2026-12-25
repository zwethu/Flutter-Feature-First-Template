import 'dart:typed_data';

import 'package:flutter_feature_first_template/core/errors/app_exception.dart';
import 'package:flutter_feature_first_template/core/errors/result.dart';
import 'package:flutter_feature_first_template/features/feature/models/feature_model.dart';
import 'package:flutter_feature_first_template/features/feature/persistent/feature_persistent.dart';
import 'package:flutter_feature_first_template/features/feature/persistent/feature_persistent_impl.dart';
import 'package:flutter_feature_first_template/features/feature/repositories/feature_repository.dart';
import 'package:flutter_feature_first_template/features/feature/repositories/feature_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive_ce.dart';

import 'fake_feature_service.dart';

void main() {
  final model = FeatureModel(id: 'a', title: 'A', createdAt: DateTime(2025));
  late FeaturePersistent persistent;
  late FakeFeatureService service;
  late FeatureRepository repository;

  Matcher failsWith(AppErrorType type) => isA<Failure<Object?>>()
      .having((result) => result.error.type, 'type', type);

  // `bytes` keeps the box in memory, so the test needs no phone storage.
  setUp(() async {
    persistent = FeaturePersistentImpl(
      box: await Hive.openBox<FeatureModel>('test', bytes: Uint8List(0)),
      pendingBox: await Hive.openBox<String>('pending', bytes: Uint8List(0)),
    );
    service = FakeFeatureService();
    repository =
        FeatureRepositoryImpl(service: service, persistent: persistent);
  });
  tearDown(Hive.close);

  /// The backend has [model], and the phone has it too.
  Future<void> startWithModel() async {
    service.models['a'] = model;
    await repository.loadPage();
  }

  Future<FeatureModel> add(String title) async {
    final result = await repository.add(FeatureModel(title: title));
    return (result as Success<FeatureModel>).data;
  }

  group('with internet', () {
    test('loadPage saves the list on the phone', () async {
      await startWithModel();
      expect(repository.getAll(), [model]);
    });

    test('loadPage gives the next page, then null', () async {
      for (var day = 1; day <= 25; day++) {
        service.models['$day'] =
            FeatureModel(id: '$day', createdAt: DateTime(2025, 1, day));
      }
      final first = await repository.loadPage();
      final next = (first as Success<FeatureModel?>).data;
      expect(repository.getAll(), hasLength(FeatureRepository.pageSize));

      final second = await repository.loadPage(after: next);
      expect((second as Success<FeatureModel?>).data, isNull);
      expect(repository.getAll(), hasLength(25));
    });

    test('add, update and delete go to the backend', () async {
      final added = await add('New');
      await repository.sync();
      expect(service.models, {added.id: added});

      await repository.update(added.copyWith(title: 'Changed'));
      await repository.sync();
      expect(service.models[added.id]?.title, 'Changed');

      await repository.delete(added.id!);
      await repository.sync();
      expect(service.models, isEmpty);
      expect(persistent.getPendingIds(), isEmpty);
    });

    test('a model deleted on another phone goes away', () async {
      await startWithModel();
      service.models.clear();
      await repository.loadPage();
      expect(repository.getAll(), isEmpty);
    });

    test('backend says no to an update: it stays, and can be fixed', () async {
      await startWithModel();
      await repository.update(model.copyWith(title: 'Bad'));
      service.saveError = AppErrorType.badInput;
      expect(await repository.sync(), failsWith(AppErrorType.badInput));
      expect(repository.getById('a')?.title, 'Bad');
      expect(persistent.getPendingIds(), ['a']);

      service.saveError = null;
      await repository.update(model.copyWith(title: 'Good'));
      expect(await repository.sync(), isA<Success<void>>());
      expect(service.models['a']?.title, 'Good');
      expect(persistent.getPendingIds(), isEmpty);
    });

    for (final type in [
      AppErrorType.badInput,
      AppErrorType.noPermission,
      AppErrorType.notFound,
    ]) {
      test('backend says ${type.name} to a new model: it stays', () async {
        final added = await add('New');
        service.saveError = type;
        expect(await repository.sync(), failsWith(type));
        await repository.loadPage();
        expect(repository.getAll(), [added]);
        expect(persistent.getPendingIds(), [added.id]);
      });
    }

    test('the user can delete a model that the backend does not take',
        () async {
      final added = await add('Bad');
      service.saveError = AppErrorType.badInput;
      await repository.sync();
      await repository.delete(added.id!);
      expect(await repository.sync(), isA<Success<void>>());
      expect(repository.getAll(), isEmpty);
      expect(persistent.getPendingIds(), isEmpty);
    });

    test('backend says no to a delete: the model comes back', () async {
      await startWithModel();
      await repository.delete('a');
      service.deleteError = AppErrorType.noPermission;
      expect(await repository.sync(), failsWith(AppErrorType.noPermission));
      expect(repository.getAll(), [model]);
      expect(persistent.getPendingIds(), isEmpty);
    });

    test('a delete made while we send is not lost', () async {
      await startWithModel();
      await repository.update(model.copyWith(title: 'Changed'));
      service.onSave = () async {
        service.onSave = null;
        await repository.delete('a');
      };
      await repository.sync();
      await repository.sync();
      expect(service.models, isEmpty);
      expect(repository.getAll(), isEmpty);
    });

    test('server problem: the change waits', () async {
      final added = await add('New');
      service.saveError = AppErrorType.server;
      expect(await repository.sync(), failsWith(AppErrorType.server));
      expect(repository.getAll(), [added]);
      expect(persistent.getPendingIds(), [added.id]);
    });

    test('a change made while we send is not lost', () async {
      await startWithModel();
      await repository.update(model.copyWith(title: 'Second'));
      service.onSave = () async {
        service.onSave = null;
        await repository.update(model.copyWith(title: 'Third'));
      };
      await repository.sync();
      expect(repository.getById('a')?.title, 'Third');
      expect(persistent.getPendingIds(), ['a']);

      await repository.sync();
      expect(service.models['a']?.title, 'Third');
      expect(persistent.getPendingIds(), isEmpty);
    });
  });

  group('without internet', () {
    test('the saved list stays', () async {
      await startWithModel();
      service.error = AppErrorType.noInternet;
      expect(await repository.loadPage(), failsWith(AppErrorType.noInternet));
      expect(repository.getAll(), [model]);
    });

    test('add, update and delete work on the phone and wait', () async {
      final other = FeatureModel(id: 'b', createdAt: DateTime(2024));
      service.models['b'] = other;
      await startWithModel();
      service.error = AppErrorType.noInternet;

      final added = await add('New');
      await repository.update(model.copyWith(title: 'Changed'));
      await repository.delete('b');
      expect(await repository.sync(), failsWith(AppErrorType.noInternet));

      expect(repository.getAll().map((m) => m.title), ['New', 'Changed']);
      expect(persistent.getPendingIds().toSet(), {added.id, 'a', 'b'});
      expect(service.models, {'a': model, 'b': other});
    });
  });

  group('the internet comes back', () {
    test('all waiting changes are sent', () async {
      await startWithModel();
      service.error = AppErrorType.noInternet;
      final added = await add('New');
      await repository.delete('a');
      await repository.sync();

      service.error = null;
      expect(await repository.sync(), isA<Success<void>>());
      expect(service.models, {added.id: added});
      expect(persistent.getPendingIds(), isEmpty);
    });

    test('many changes of one model are sent one time', () async {
      service.error = AppErrorType.noInternet;
      final added = await add('One');
      await repository.update(added.copyWith(title: 'Two'));
      await repository.update(added.copyWith(title: 'Three'));

      service.error = null;
      await repository.sync();
      expect(service.saveCount, 1);
      expect(service.models[added.id]?.title, 'Three');
    });

    test('a model added and deleted offline never reaches the backend',
        () async {
      service.error = AppErrorType.noInternet;
      final added = await add('New');
      await repository.delete(added.id!);

      service.error = null;
      await repository.sync();
      expect(service.saveCount, 0);
      expect(persistent.getPendingIds(), isEmpty);
    });

    test('new data does not replace a waiting change', () async {
      await startWithModel();
      await repository.update(model.copyWith(title: 'Mine'));
      service.models['a'] = model.copyWith(title: 'Theirs');
      await repository.loadPage();
      expect(repository.getById('a')?.title, 'Mine');
    });
  });

  test('clear deletes the data and the waiting changes', () async {
    await add('New');
    await repository.clear();
    expect(repository.getAll(), isEmpty);
    expect(persistent.getPendingIds(), isEmpty);
  });
}
