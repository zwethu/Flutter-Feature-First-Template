import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/result.dart';
import '../../models/feature_model.dart';
import '../../repositories/feature_repository.dart';
import '../feature_state.dart';

/// The state of the list screen, with Riverpod.
class FeatureNotifier extends Notifier<FeatureState> {
  FeatureNotifier(this._repository);

  /// `AppRouter` gives the real one, because only `AppRouter` and `main.dart`
  /// call `AppLocator.get`:
  /// ```dart
  /// ProviderScope(
  ///   overrides: [
  ///     FeatureNotifier.provider.overrideWith(
  ///       () => FeatureNotifier(AppLocator.get<FeatureRepository>()),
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

  @override
  FeatureState build() => FeatureState(models: _repository.getSaved());

  /// Call it again when the user pulls to refresh.
  Future<void> load() async {
    if (state.isLoading) return;
    state = state.copyWith(isLoading: true);
    final result = await _repository.getPage();
    if (!ref.mounted) return;
    state = state.afterLoad(result);
  }

  Future<void> loadMore() async {
    if (!state.canLoadMore) return;
    final after = state.models.lastOrNull;
    state = state.copyWith(isLoadingMore: true);
    final result = await _repository.getPage(after: after);
    if (!ref.mounted) return;
    state = state.afterLoadMore(result, after: after);
  }

  // These three give the result back, so the screen can show a message.

  Future<Result<FeatureModel>> add(FeatureModel model) async {
    final result = await _repository.add(model);
    if (result case Success(:final data) when ref.mounted) {
      state = state.afterAdd(data);
    }
    return result;
  }

  Future<Result<FeatureModel>> update(FeatureModel model) async {
    final result = await _repository.update(model);
    if (result case Success(:final data) when ref.mounted) {
      state = state.afterUpdate(data);
    }
    return result;
  }

  Future<Result<void>> delete(String id) async {
    final result = await _repository.delete(id);
    if (result case Success() when ref.mounted) {
      state = state.afterDelete(id);
    }
    return result;
  }
}
