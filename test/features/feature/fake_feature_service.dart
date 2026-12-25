import 'package:flutter_feature_first_template/core/errors/app_exception.dart';
import 'package:flutter_feature_first_template/features/feature/models/feature_model.dart';
import 'package:flutter_feature_first_template/features/feature/services/feature_service.dart';

/// A small backend in memory.
class FakeFeatureService implements FeatureService {
  final Map<String, FeatureModel> models = {};

  /// Every call fails with it.
  AppErrorType? error;

  /// Only [save] fails with it.
  AppErrorType? saveError;

  /// Only [delete] fails with it.
  AppErrorType? deleteError;

  /// Runs while [save] is not finished yet.
  Future<void> Function()? onSave;

  int saveCount = 0;

  void _check([AppErrorType? other]) {
    final type = error ?? other;
    if (type != null) throw AppException(type);
  }

  @override
  Future<List<FeatureModel>> getPage({
    required int limit,
    FeatureModel? after,
  }) async {
    _check();
    final newestFirst = models.values.toList()
      ..sort((a, b) => b.createdAt!.compareTo(a.createdAt!));
    final start = after == null
        ? 0
        : newestFirst.indexWhere((model) => model.id == after.id) + 1;
    return newestFirst.skip(start).take(limit).toList();
  }

  @override
  Future<FeatureModel> getById(String id) async {
    _check();
    return models[id] ?? (throw const AppException(AppErrorType.notFound));
  }

  @override
  Future<void> save(FeatureModel model) async {
    _check(saveError);
    saveCount++;
    models[model.id!] = model;
    await onSave?.call();
  }

  @override
  Future<void> delete(String id) async {
    _check(deleteError);
    models.remove(id);
  }
}
