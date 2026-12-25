import '../../../core/errors/result.dart';
import '../models/feature_model.dart';

/// The contract: what the state layer can ask for.
/// The state only knows this class, not the service or Hive.
///
/// Offline first: the screen only shows what is on the phone.
/// - Read: start with [getAll], then listen to [watchAll]. [loadPage] only
///   brings new data to the phone.
/// - Write: [add], [update] and [delete] change the phone, so they work
///   without internet. Then call [sync] to send them to the backend.
///
/// When the screen opens, or the user pulls to refresh, call [sync] and then
/// [loadPage].
abstract interface class FeatureRepository {
  /// How many models one page has. Keep it under the maximum of the backend.
  static const int pageSize = 20;

  /// The list on the phone now. Newest first.
  List<FeatureModel> getAll();

  /// The list on the phone again, after every change.
  Stream<List<FeatureModel>> watchAll();

  /// The model on the phone.
  FeatureModel? getById(String id);

  /// Brings one page from the backend to the phone.
  ///
  /// Gives back the `after` for the next page, or null after the last page.
  /// Do not use the last model on the screen for this. It can be a model that
  /// the backend does not know yet.
  Future<Result<FeatureModel?>> loadPage({FeatureModel? after});

  /// Brings one model from the backend to the phone.
  Future<Result<void>> loadById(String id);

  /// Makes the id and `createdAt`. Use the model it returns.
  Future<Result<FeatureModel>> add(FeatureModel model);

  Future<Result<void>> update(FeatureModel model);

  Future<Result<void>> delete(String id);

  /// Sends all waiting changes to the backend.
  ///
  /// `noInternet` is normal here: the changes wait for the next [sync].
  ///
  /// When the backend says no, we never delete what the user wrote. The model
  /// stays on the phone and waits. Show the error, so the user can edit the
  /// model or delete it. Only a delete is undone: the model comes back.
  Future<Result<void>> sync();

  /// Call this on logout, so the next user does not see this data.
  /// Call [sync] before it. Changes that were not sent are lost.
  Future<void> clear();
}
