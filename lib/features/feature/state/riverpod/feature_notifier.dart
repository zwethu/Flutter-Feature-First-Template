import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/result.dart';
import '../../../../core/network/internet_checker.dart';
import '../../models/feature_model.dart';
import '../../repositories/feature_repository.dart';
import '../feature_state.dart';

/// The state of the list screen, with Riverpod.
class FeatureNotifier extends Notifier<FeatureState> {
  FeatureNotifier({
    required FeatureRepository repository,
    required InternetChecker internet,
  })  : _repository = repository,
        _internet = internet;

  /// `AppRouter` gives the real one, because only `AppRouter` and `main.dart`
  /// call `AppLocator.get`:
  /// ```dart
  /// ProviderScope(
  ///   overrides: [
  ///     FeatureNotifier.provider.overrideWith(
  ///       () => FeatureNotifier(
  ///         repository: AppLocator.get<FeatureRepository>(),
  ///         internet: AppLocator.get<InternetChecker>(),
  ///       ),
  ///     ),
  ///   ],
  ///   child: const FeatureScreen(),
  /// )
  /// ```
  static final provider =
      NotifierProvider.autoDispose<FeatureNotifier, FeatureState>(
    () => throw UnimplementedError('Override this in AppRouter'),
    dependencies: const [],
  );

  final FeatureRepository _repository;
  final InternetChecker _internet;

  @override
  FeatureState build() {
    final subscription = _repository.watchAll().listen(
          (models) => state = state.withModels(models),
        );
    ref.onDispose(subscription.cancel);
    final internetSubscription = _internet.onBack.listen((_) => load());
    ref.onDispose(internetSubscription.cancel);
    return FeatureState(models: _repository.getAll());
  }

  /// Sends the waiting changes, then loads the first page.
  /// Runs again by itself when the internet comes back.
  /// Call it again when the user pulls to refresh.
  Future<void> load() async {
    if (state.isLoading) return;
    state = state.copyWith(isLoading: true);
    await _sync();
    if (!ref.mounted) return;
    final result = await _repository.loadPage();
    if (!ref.mounted) return;
    state = state.afterLoad(result);
  }

  Future<void> loadMore() async {
    if (!state.canLoadMore) return;
    state = state.copyWith(isLoadingMore: true);
    final result = await _repository.loadPage(after: state.next);
    if (!ref.mounted) return;
    state = state.afterLoadMore(result);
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
    if (!ref.mounted) return;
    state = state.afterSync(result);
  }
}
