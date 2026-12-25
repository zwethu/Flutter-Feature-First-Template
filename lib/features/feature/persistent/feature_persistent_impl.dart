import 'package:hive_ce/hive_ce.dart';

import '../models/feature_model.dart';
import 'feature_persistent.dart';

/// Saves the models on the phone with Hive.
class FeaturePersistentImpl implements FeaturePersistent {
  const FeaturePersistentImpl(this._box);

  /// Every feature needs its own box name.
  static const String boxName = 'feature_box';

  final Box<FeatureModel> _box;

  // Hive does not keep the order of the list, so we sort it.
  @override
  List<FeatureModel> getAll() {
    final oldest = DateTime.fromMillisecondsSinceEpoch(0);
    return _box.values.toList()
      ..sort(
        (a, b) => (b.createdAt ?? oldest).compareTo(a.createdAt ?? oldest),
      );
  }

  @override
  FeatureModel? getById(String id) => _box.get(id);

  @override
  Future<void> save(FeatureModel model) async {
    final id = model.id;
    if (id == null) return;
    await _box.put(id, model);
  }

  @override
  Future<void> saveAll(List<FeatureModel> models) async {
    final byId = {
      for (final model in models)
        if (model.id case final String id) id: model,
    };
    // Save first, delete after. If the app stops here, no data is lost.
    await _box.putAll(byId);
    await _box.deleteAll(
      _box.keys.where((key) => !byId.containsKey(key)).toList(),
    );
  }

  @override
  Future<void> delete(String id) => _box.delete(id);

  @override
  Future<void> clear() => _box.clear();
}
