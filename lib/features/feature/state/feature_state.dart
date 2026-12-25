import 'package:equatable/equatable.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/errors/result.dart';
import '../models/feature_model.dart';

/// Everything the list screen needs to know.
///
/// Riverpod, Provider and Bloc all use this class. The rules are here, so the
/// three tools always work the same way.
class FeatureState extends Equatable {
  const FeatureState({
    this.models = const [],
    this.isLoading = false,
    this.isLoadingMore = false,
    this.next,
    this.hasMore = true,
    this.error,
    this.syncError,
  });

  /// The list on the phone. It only changes when the phone changes.
  final List<FeatureModel> models;

  /// The first page is loading. [models] can already have the saved list.
  final bool isLoading;

  /// The next page is loading.
  final bool isLoadingMore;

  /// The `after` for the next page.
  final FeatureModel? next;

  /// False after the last page.
  final bool hasMore;

  /// The list could not load. [models] can still have the old list.
  final AppException? error;

  /// The backend did not take a change of the user.
  final AppException? syncError;

  bool get canLoadMore => hasMore && !isLoading && !isLoadingMore;

  FeatureState withModels(List<FeatureModel> models) =>
      copyWith(models: models, error: error, syncError: syncError);

  FeatureState afterLoad(Result<FeatureModel?> result) =>
      _afterPage(result, isLoading: false, isLoadingMore: isLoadingMore);

  FeatureState afterLoadMore(Result<FeatureModel?> result) =>
      _afterPage(result, isLoading: isLoading, isLoadingMore: false);

  FeatureState _afterPage(
    Result<FeatureModel?> result, {
    required bool isLoading,
    required bool isLoadingMore,
  }) =>
      switch (result) {
        Success(data: final next) => FeatureState(
            models: models,
            isLoading: isLoading,
            isLoadingMore: isLoadingMore,
            next: next,
            hasMore: next != null,
            syncError: syncError,
          ),
        Failure(:final error) => copyWith(
            isLoading: isLoading,
            isLoadingMore: isLoadingMore,
            error: error,
            syncError: syncError,
          ),
      };

  /// No internet is not an error here. The change waits for the next sync.
  FeatureState afterSync(Result<void> result) => copyWith(
        error: error,
        syncError: switch (result) {
          Failure(error: final syncError)
              when syncError.type != AppErrorType.noInternet =>
            syncError,
          _ => null,
        },
      );

  /// Makes a copy with some new values. The old [error] and [syncError] are
  /// always removed.
  FeatureState copyWith({
    List<FeatureModel>? models,
    bool? isLoading,
    bool? isLoadingMore,
    AppException? error,
    AppException? syncError,
  }) =>
      FeatureState(
        models: models ?? this.models,
        isLoading: isLoading ?? this.isLoading,
        isLoadingMore: isLoadingMore ?? this.isLoadingMore,
        next: next,
        hasMore: hasMore,
        error: error,
        syncError: syncError,
      );

  @override
  List<Object?> get props =>
      [models, isLoading, isLoadingMore, next, hasMore, error, syncError];
}
