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

  /// Adds the model, or replaces the one with the same id.
  ///
  /// The app makes the id. If the internet stops in the middle, we can send
  /// the same model again and the backend still has it only one time.
  Future<void> save(FeatureModel model);

  /// No error when it is already deleted.
  Future<void> delete(String id);
}
