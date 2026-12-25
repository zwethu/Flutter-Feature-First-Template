import '../../../core/errors/app_exception.dart';
import '../../../core/network/api_client.dart';
import '../models/feature_model.dart';
import 'feature_service.dart';

/// Talks to a REST API. [ApiClient] turns HTTP errors into [AppException].
///
/// Change [_path] and the JSON shape to match your own backend.
class FeatureServiceHttpImpl implements FeatureService {
  const FeatureServiceHttpImpl(this._api);

  static const String _path = '/features';

  final ApiClient _api;

  /// The backend must send the newest first.
  ///
  /// We send the id and the date of the last model. With the date, the backend
  /// finds the next page even when that model was deleted.
  @override
  Future<List<FeatureModel>> getPage({
    required int limit,
    FeatureModel? after,
  }) async {
    final data = await _api.get(
      _path,
      query: {
        'limit': limit,
        if (after != null) ...{
          'after': after.id,
          'afterCreatedAt': after.toJson()['createdAt'],
        },
      },
    );
    if (data is! List) throw _wrongShape(data);
    return [for (final item in data) _toModel(item)];
  }

  @override
  Future<FeatureModel> getById(String id) async =>
      _toModel(await _api.get(_pathOf(id)));

  /// The backend must add the model when it does not have this id yet.
  @override
  Future<void> save(FeatureModel model) async {
    final id = model.id;
    if (id == null) throw const AppException(AppErrorType.badInput);
    await _api.put(_pathOf(id), body: model.toJson());
  }

  @override
  Future<void> delete(String id) async {
    try {
      await _api.delete(_pathOf(id));
    } on AppException catch (error) {
      // Already deleted, so the user has what they want.
      if (error.type != AppErrorType.notFound) rethrow;
    }
  }

  // An id can have a "/" or a space in it.
  static String _pathOf(String id) => '$_path/${Uri.encodeComponent(id)}';

  static FeatureModel _toModel(Object? data) {
    if (data is! Map<String, dynamic>) throw _wrongShape(data);
    return FeatureModel.fromJson(data);
  }

  /// Without this check, a wrong answer from the backend crashes the app:
  /// a failed `as` is an Error, and `Result.run` catches only Exceptions.
  static AppException _wrongShape(Object? data) => AppException(
        AppErrorType.server,
        'Wrong JSON shape: ${data.runtimeType}',
      );
}
