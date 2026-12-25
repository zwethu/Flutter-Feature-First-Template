import 'package:flutter/foundation.dart';

import '../../../../core/errors/result.dart';
import '../../models/feature_model.dart';
import '../../repositories/feature_repository.dart';
import '../feature_state.dart';

/// The state of the list screen, with Provider.
class FeatureProvider extends ChangeNotifier {
  FeatureProvider(this._repository)
      : _state = FeatureState(models: _repository.getSaved());

  final FeatureRepository _repository;

  FeatureState _state;
  FeatureState get state => _state;

  bool _isDisposed = false;

  /// Call it again when the user pulls to refresh.
  Future<void> load() async {
    if (state.isLoading) return;
    _setState(state.copyWith(isLoading: true));
    final result = await _repository.getPage();
    if (_isDisposed) return;
    _setState(state.afterLoad(result));
  }

  Future<void> loadMore() async {
    if (!state.canLoadMore) return;
    final after = state.models.lastOrNull;
    _setState(state.copyWith(isLoadingMore: true));
    final result = await _repository.getPage(after: after);
    if (_isDisposed) return;
    _setState(state.afterLoadMore(result, after: after));
  }

  // These three give the result back, so the screen can show a message.

  Future<Result<FeatureModel>> add(FeatureModel model) async {
    final result = await _repository.add(model);
    if (result case Success(:final data) when !_isDisposed) {
      _setState(state.afterAdd(data));
    }
    return result;
  }

  Future<Result<FeatureModel>> update(FeatureModel model) async {
    final result = await _repository.update(model);
    if (result case Success(:final data) when !_isDisposed) {
      _setState(state.afterUpdate(data));
    }
    return result;
  }

  Future<Result<void>> delete(String id) async {
    final result = await _repository.delete(id);
    if (result case Success() when !_isDisposed) {
      _setState(state.afterDelete(id));
    }
    return result;
  }

  void _setState(FeatureState state) {
    _state = state;
    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
