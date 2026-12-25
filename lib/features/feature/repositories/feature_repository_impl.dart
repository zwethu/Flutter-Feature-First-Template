import 'dart:math';

import '../../../core/errors/app_exception.dart';
import '../../../core/errors/result.dart';
import '../models/feature_model.dart';
import '../persistent/feature_persistent.dart';
import '../services/feature_service.dart';
import 'feature_repository.dart';

/// Joins the backend and the phone.
///
/// When two phones change the same model, the last one that sends it wins.
class FeatureRepositoryImpl implements FeatureRepository {
  FeatureRepositoryImpl({
    required FeatureService service,
    required FeaturePersistent persistent,
  })  : _service = service,
        _persistent = persistent;

  /// The backend said no, and it will say no again. Trying later is useless.
  static const Set<AppErrorType> _rejected = {
    AppErrorType.badInput,
    AppErrorType.noPermission,
    AppErrorType.notFound,
  };

  final FeatureService _service;
  final FeaturePersistent _persistent;

  /// The backend call that runs now. See [_oneAtATime].
  Future<void> _running = Future.value();

  @override
  List<FeatureModel> getAll() => _persistent.getAll();

  @override
  Stream<List<FeatureModel>> watchAll() => _persistent.watchAll();

  @override
  FeatureModel? getById(String id) => _persistent.getById(id);

  @override
  Future<Result<FeatureModel?>> loadPage({FeatureModel? after}) => _run(
        () async {
          final models = await _service.getPage(
            limit: FeatureRepository.pageSize,
            after: after,
          );
          // The first page starts the list again. This is how models that
          // were deleted on another phone go away.
          await _persistent.saveFromBackend(models, replace: after == null);
          return models.length < FeatureRepository.pageSize
              ? null
              : models.last;
        },
      );

  @override
  Future<Result<void>> loadById(String id) => _run(() async {
        try {
          final model = await _service.getById(id);
          await _persistent.saveFromBackend([model], replace: false);
        } on AppException catch (error) {
          // Deleted on another phone. But a model that still waits to be sent
          // is also not found, and we keep that one.
          if (error.type == AppErrorType.notFound &&
              _persistent.getPending(id) == null) {
            await _persistent.remove(id);
          }
          rethrow;
        }
      });

  @override
  Future<Result<FeatureModel>> add(FeatureModel model) => Result.run(() async {
        final added = model.copyWith(id: _newId(), createdAt: DateTime.now());
        await _persistent.saveChange(added);
        return added;
      });

  @override
  Future<Result<void>> update(FeatureModel model) => Result.run(() async {
        if (model.id == null) throw const AppException(AppErrorType.badInput);
        await _persistent.saveChange(model);
      });

  @override
  Future<Result<void>> delete(String id) =>
      Result.run(() => _persistent.deleteChange(id));

  @override
  Future<Result<void>> sync() => _run(() async {
        AppException? firstError;
        for (final id in _persistent.getPendingIds()) {
          try {
            await _send(id);
          } on AppException catch (error) {
            // Without internet, the others fail too.
            if (error.type == AppErrorType.noInternet) rethrow;
            firstError ??= error;
          }
        }
        if (firstError != null) throw firstError;
      });

  @override
  Future<void> clear() => _oneAtATime(_persistent.clear);

  Future<void> _send(String id) async {
    switch (_persistent.getPending(id)) {
      case PendingChange.save:
        final model = _persistent.getById(id);
        // The phone is still saving it. The next sync sends it.
        if (model == null) return;
        await _service.save(model);
        // The user can change or delete it while we send. Then the new change
        // must wait for the next sync.
        if (_persistent.getPending(id) == PendingChange.save &&
            _persistent.getById(id) == model) {
          await _persistent.removePending(id);
        }
      case PendingChange.delete:
        try {
          await _service.delete(id);
          await _persistent.remove(id);
        } on AppException catch (error) {
          if (_rejected.contains(error.type)) await _undoDelete(id);
          rethrow;
        }
      case null:
        return;
    }
  }

  /// The backend does not allow the delete, so the model comes back.
  Future<void> _undoDelete(String id) async {
    try {
      final model = await _service.getById(id);
      await _persistent.removePending(id);
      await _persistent.saveFromBackend([model], replace: false);
    } on AppException catch (error) {
      if (!_rejected.contains(error.type)) rethrow;
      await _persistent.remove(id);
    }
  }

  Future<Result<T>> _run<T>(Future<T> Function() call) =>
      Result.run(() => _oneAtATime(call));

  /// Backend calls wait for each other. If not, an old answer of [loadPage]
  /// could come after a [sync] and put old data over the new data.
  Future<T> _oneAtATime<T>(Future<T> Function() call) {
    final result = _running.then((_) => call());
    _running = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }

  /// 32 random letters and numbers. Two phones never make the same id.
  static String _newId() {
    final random = Random.secure();
    return [
      for (var i = 0; i < 16; i++)
        random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ].join();
  }
}
