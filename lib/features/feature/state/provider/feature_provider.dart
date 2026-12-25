import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../core/errors/result.dart';
import '../../../../core/network/internet_checker.dart';
import '../../models/feature_model.dart';
import '../../repositories/feature_repository.dart';
import '../feature_state.dart';

/// The state of the list screen, with Provider.
class FeatureProvider extends ChangeNotifier {
  FeatureProvider({
    required FeatureRepository repository,
    required InternetChecker internet,
  })  : _repository = repository,
        _internet = internet,
        _state = FeatureState(models: repository.getAll()) {
    _subscription = _repository
        .watchAll()
        .listen((models) => _setState(state.withModels(models)));
    _internetSubscription = _internet.onBack.listen((_) => load());
  }

  final FeatureRepository _repository;
  final InternetChecker _internet;
  late final StreamSubscription<List<FeatureModel>> _subscription;
  late final StreamSubscription<void> _internetSubscription;

  FeatureState _state;
  FeatureState get state => _state;

  bool _isDisposed = false;

  /// Sends the waiting changes, then loads the first page.
  /// Runs again by itself when the internet comes back.
  /// Call it again when the user pulls to refresh.
  Future<void> load() async {
    if (state.isLoading) return;
    _setState(state.copyWith(isLoading: true));
    await _sync();
    if (_isDisposed) return;
    final result = await _repository.loadPage();
    if (_isDisposed) return;
    _setState(state.afterLoad(result));
  }

  Future<void> loadMore() async {
    if (!state.canLoadMore) return;
    _setState(state.copyWith(isLoadingMore: true));
    final result = await _repository.loadPage(after: state.next);
    if (_isDisposed) return;
    _setState(state.afterLoadMore(result));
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
    if (_isDisposed) return;
    _setState(state.afterSync(result));
  }

  void _setState(FeatureState state) {
    _state = state;
    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    _subscription.cancel();
    _internetSubscription.cancel();
    super.dispose();
  }
}
