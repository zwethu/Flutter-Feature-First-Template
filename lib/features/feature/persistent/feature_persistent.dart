import '../models/feature_model.dart';

/// A change the backend does not know yet.
enum PendingChange { save, delete }

/// The contract: what the persistent layer can do.
/// The repository only knows this class, not Hive.
///
/// It keeps two things: the models, and the list of changes that wait to be
/// sent. A waiting change always wins over data from the backend.
abstract interface class FeaturePersistent {
  /// The list now. Newest first.
  List<FeatureModel> getAll();

  /// The list again, after every change.
  Stream<List<FeatureModel>> watchAll();

  FeatureModel? getById(String id);

  // Changes from the user.

  /// Saves the model and marks it as waiting. It must have an id.
  Future<void> saveChange(FeatureModel model);

  /// Deletes the model and marks the delete as waiting.
  Future<void> deleteChange(String id);

  // Data from the backend.

  /// Saves models from the backend. Skips models with a waiting change.
  /// [replace] also deletes all other models that have no waiting change.
  Future<void> saveFromBackend(
    List<FeatureModel> models, {
    required bool replace,
  });

  /// Deletes the model and its waiting change.
  Future<void> remove(String id);

  // The waiting list.

  /// The ids of all models with a waiting change.
  List<String> getPendingIds();

  /// Null when nothing waits.
  PendingChange? getPending(String id);

  /// Call this when the backend has the change.
  Future<void> removePending(String id);

  /// Call this on logout, so the next user does not see this data.
  /// Changes that were not sent are lost.
  Future<void> clear();
}
