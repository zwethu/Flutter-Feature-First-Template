import 'dart:developer';

import '../../../core/errors/result.dart';
import '../models/feature_model.dart';
import '../persistent/feature_persistent.dart';
import '../services/feature_service.dart';
import 'feature_repository.dart';

/// Joins the backend and the phone. The backend always comes first: we change
/// the saved data only after the backend said yes.
class FeatureRepositoryImpl implements FeatureRepository {
  const FeatureRepositoryImpl({
    required FeatureService service,
    required FeaturePersistent persistent,
  })  : _service = service,
        _persistent = persistent;

  final FeatureService _service;
  final FeaturePersistent _persistent;

  @override
  List<FeatureModel> getSaved() => _persistent.getAll();

  @override
  FeatureModel? getSavedById(String id) => _persistent.getById(id);

  @override
  Future<Result<List<FeatureModel>>> getPage({FeatureModel? after}) =>
      Result.run(() async {
        final models = await _service.getPage(
          limit: FeatureRepository.pageSize,
          after: after,
        );
        // Only the first page. It is enough to open the screen fast.
        if (after == null) await _trySave(() => _persistent.saveAll(models));
        return models;
      });

  @override
  Future<Result<FeatureModel>> getById(String id) => Result.run(() async {
        final model = await _service.getById(id);
        await _trySave(() => _persistent.save(model));
        return model;
      });

  @override
  Future<Result<FeatureModel>> add(FeatureModel model) => Result.run(() async {
        final added = await _service.add(model);
        await _trySave(() => _persistent.save(added));
        return added;
      });

  @override
  Future<Result<FeatureModel>> update(FeatureModel model) =>
      Result.run(() async {
        final updated = await _service.update(model);
        await _trySave(() => _persistent.save(updated));
        return updated;
      });

  @override
  Future<Result<void>> delete(String id) => Result.run(() async {
        await _service.delete(id);
        await _trySave(() => _persistent.delete(id));
      });

  @override
  Future<void> clearSaved() => _persistent.clear();

  /// The backend already said yes here. If only the phone fails, for example
  /// because it is full, we must not show an error. The user would try again
  /// and add the same thing two times.
  static Future<void> _trySave(Future<void> Function() save) async {
    try {
      await save();
    } on Exception catch (error, stack) {
      log('Could not save on the phone', error: error, stackTrace: stack);
    }
  }
}
