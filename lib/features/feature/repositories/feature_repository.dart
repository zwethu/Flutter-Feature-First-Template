import '../../../core/errors/result.dart';
import '../models/feature_model.dart';

/// The contract: what the state layer can ask for.
/// The state only knows this class, not the service or Hive.
///
/// To open a list fast, the state shows [getSaved] first, then calls [getPage].
/// When [getPage] fails, the saved list can stay on the screen.
abstract interface class FeatureRepository {
  /// How many models one page has. When [getPage] gives fewer, it was the
  /// last page.
  static const int pageSize = 20;

  /// The first page, saved on the phone. It can be old or empty.
  List<FeatureModel> getSaved();

  /// The model saved on the phone. It can be old.
  FeatureModel? getSavedById(String id);

  /// One page from the backend, newest first.
  ///
  /// [after] is the last model on the screen. Null gives the first page, and
  /// also saves it on the phone.
  Future<Result<List<FeatureModel>>> getPage({FeatureModel? after});

  Future<Result<FeatureModel>> getById(String id);

  /// Use the model it returns. It has the id from the backend.
  Future<Result<FeatureModel>> add(FeatureModel model);

  Future<Result<FeatureModel>> update(FeatureModel model);

  Future<Result<void>> delete(String id);

  /// Call this on logout, so the next user does not see this data.
  Future<void> clearSaved();
}
