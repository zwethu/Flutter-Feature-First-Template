import '../models/feature_model.dart';

/// The contract: what the persistent layer can do.
/// The repository only knows this class, not Hive.
///
/// Optional: delete this folder if the feature does not save data.
abstract interface class FeaturePersistent {
  /// Newest first.
  List<FeatureModel> getAll();

  FeatureModel? getById(String id);

  /// Saves one model. A model without an id is not saved.
  Future<void> save(FeatureModel model);

  /// Saves the new list, and deletes the old models that are not in it.
  Future<void> saveAll(List<FeatureModel> models);

  Future<void> delete(String id);

  /// Call this on logout, so the next user does not see this data.
  Future<void> clear();
}
