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
      : super(FeatureState(models: _repository.getSaved()));

  final FeatureRepository _repository;

  /// Call it again when the user pulls to refresh.
  Future<void> load() async {
    if (state.isLoading) return;
    emit(state.copyWith(isLoading: true));
    final result = await _repository.getPage();
    if (isClosed) return;
    emit(state.afterLoad(result));
  }

  Future<void> loadMore() async {
    if (!state.canLoadMore) return;
    final after = state.models.lastOrNull;
    emit(state.copyWith(isLoadingMore: true));
    final result = await _repository.getPage(after: after);
    if (isClosed) return;
    emit(state.afterLoadMore(result, after: after));
  }

  // These three give the result back, so the screen can show a message.

  Future<Result<FeatureModel>> add(FeatureModel model) async {
    final result = await _repository.add(model);
    if (result case Success(:final data) when !isClosed) {
      emit(state.afterAdd(data));
    }
    return result;
  }

  Future<Result<FeatureModel>> update(FeatureModel model) async {
    final result = await _repository.update(model);
    if (result case Success(:final data) when !isClosed) {
      emit(state.afterUpdate(data));
    }
    return result;
  }

  Future<Result<void>> delete(String id) async {
    final result = await _repository.delete(id);
    if (result case Success() when !isClosed) {
      emit(state.afterDelete(id));
    }
    return result;
  }
}
