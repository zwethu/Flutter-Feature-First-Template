import 'package:equatable/equatable.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/errors/result.dart';
import '../models/feature_model.dart';
import '../repositories/feature_repository.dart';

/// Everything the list screen needs to know.
///
/// Riverpod, Provider and Bloc all use this class. The rules are here, so the
/// three tools always work the same way.
class FeatureState extends Equatable {
  const FeatureState({
    this.models = const [],
    this.isLoading = false,
    this.isLoadingMore = false,
    this.hasMore = true,
    this.error,
  });

  final List<FeatureModel> models;

  /// The first page is loading. [models] can already have the saved list.
  final bool isLoading;

  /// The next page is loading.
  final bool isLoadingMore;

  /// False after the last page.
  final bool hasMore;

  /// The list could not load. [models] can still have the old list.
  final AppException? error;

  bool get canLoadMore => hasMore && !isLoading && !isLoadingMore;

  FeatureState afterLoad(Result<List<FeatureModel>> result) =>
      switch (result) {
        Success(:final data) => FeatureState(
            models: data,
            hasMore: data.length >= FeatureRepository.pageSize,
          ),
        Failure(:final error) => copyWith(isLoading: false, error: error),
      };

  /// [after] is the model we used to ask for this page.
  FeatureState afterLoadMore(
    Result<List<FeatureModel>> result, {
    required FeatureModel? after,
  }) {
    // The list changed while we waited, for example by a refresh. This page
    // does not fit at the end of the list any more.
    if (models.lastOrNull != after) return copyWith(isLoadingMore: false);

    return switch (result) {
      Success(:final data) => copyWith(
          models: [...models, ...data],
          isLoadingMore: false,
          hasMore: data.length >= FeatureRepository.pageSize,
        ),
      Failure(:final error) => copyWith(isLoadingMore: false, error: error),
    };
  }

  FeatureState afterAdd(FeatureModel added) =>
      copyWith(models: [added, ...models]);

  FeatureState afterUpdate(FeatureModel updated) => copyWith(
        models: [
          for (final model in models) model.id == updated.id ? updated : model,
        ],
      );

  FeatureState afterDelete(String id) => copyWith(
        models: [
          for (final model in models)
            if (model.id != id) model,
        ],
      );

  /// Makes a copy with some new values. The old [error] is always removed.
  FeatureState copyWith({
    List<FeatureModel>? models,
    bool? isLoading,
    bool? isLoadingMore,
    bool? hasMore,
    AppException? error,
  }) =>
      FeatureState(
        models: models ?? this.models,
        isLoading: isLoading ?? this.isLoading,
        isLoadingMore: isLoadingMore ?? this.isLoadingMore,
        hasMore: hasMore ?? this.hasMore,
        error: error,
      );

  @override
  List<Object?> get props => [models, isLoading, isLoadingMore, hasMore, error];
}
