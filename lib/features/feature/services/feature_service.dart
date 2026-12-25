import '../models/feature_model.dart';

/// The contract: what the backend can do.
/// The repository only knows this class, not Firebase or HTTP.
///
/// Every method throws an `AppException` when it fails.
abstract interface class FeatureService {
  /// One page of the list, newest first. An empty list is not an error.
  ///
  /// [after] is the last model we already have. Null gives the first page.
  Future<List<FeatureModel>> getPage({
    required int limit,
    FeatureModel? after,
  });

  /// Throws `notFound` when there is no model with this id.
  Future<FeatureModel> getById(String id);

  /// The backend makes the id and `createdAt`. Use the model it returns.
  Future<FeatureModel> add(FeatureModel model);

  /// Throws `badInput` when the model has no id, and `notFound` when the
  /// backend does not have it.
  Future<FeatureModel> update(FeatureModel model);

  /// No error when it is already deleted.
  Future<void> delete(String id);
}
