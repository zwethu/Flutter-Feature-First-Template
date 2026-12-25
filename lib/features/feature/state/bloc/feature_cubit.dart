import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/result.dart';
import '../../models/feature_model.dart';
import '../../repositories/feature_repository.dart';
import '../feature_state.dart';

/// The state of the list screen, with Bloc.
///
/// A Cubit is the simple kind of Bloc: methods, no event classes.
class FeatureCubit extends Cubit<FeatureState> {
  FeatureCubit(this._repository)
      : super(FeatureState(models: _repository.getAll())) {
    _subscription = _repository
        .watchAll()
        .listen((models) => emit(state.withModels(models)));
  }

  final FeatureRepository _repository;
  late final StreamSubscription<List<FeatureModel>> _subscription;

  /// Sends the waiting changes, then loads the first page.
  /// Call it again when the user pulls to refresh.
  Future<void> load() async {
    if (state.isLoading) return;
    emit(state.copyWith(isLoading: true));
    await _sync();
    if (isClosed) return;
    final result = await _repository.loadPage();
    if (isClosed) return;
    emit(state.afterLoad(result));
  }

  Future<void> loadMore() async {
    if (!state.canLoadMore) return;
    emit(state.copyWith(isLoadingMore: true));
    final result = await _repository.loadPage(after: state.next);
    if (isClosed) return;
    emit(state.afterLoadMore(result));
  }

  // These three change the phone, so they are fast and work without internet.
  // The backend gets the change after that. We do not wait for it.

  Future<Result<FeatureModel>> add(FeatureModel model) async {
    final result = await _repository.add(model);
    if (result is Success) unawaited(_sync());
    return result;
  }

  Future<Result<void>> update(FeatureModel model) async {
    final result = await _repository.update(model);
    if (result is Success) unawaited(_sync());
    return result;
  }

  Future<Result<void>> delete(String id) async {
    final result = await _repository.delete(id);
    if (result is Success) unawaited(_sync());
    return result;
  }

  Future<void> _sync() async {
    final result = await _repository.sync();
    if (isClosed) return;
    emit(state.afterSync(result));
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
