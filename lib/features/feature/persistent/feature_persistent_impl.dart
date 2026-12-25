import 'dart:async';

import 'package:hive_ce/hive_ce.dart';

import '../models/feature_model.dart';
import 'feature_persistent.dart';

/// Saves the models and the waiting changes on the phone with Hive.
///
/// The order of the writes is important. The app can stop between two writes,
/// and then no change of the user may get lost.
class FeaturePersistentImpl implements FeaturePersistent {
  FeaturePersistentImpl({
    required Box<FeatureModel> box,
    required Box<String> pendingBox,
  })  : _box = box,
        _pendingBox = pendingBox;

  /// Every feature needs its own box names.
  static const String boxName = 'feature_box';
  static const String pendingBoxName = 'feature_pending_box';

  final Box<FeatureModel> _box;

  /// Key: the id of the model. Value: the name of the [PendingChange].
  final Box<String> _pendingBox;

  final StreamController<void> _changed = StreamController.broadcast();

  @override
  Stream<List<FeatureModel>> watchAll() =>
      _changed.stream.map((_) => getAll());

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
  Future<void> saveChange(FeatureModel model) async {
    final id = model.id;
    if (id == null) throw ArgumentError('The model needs an id');
    await _pendingBox.put(id, PendingChange.save.name);
    await _box.put(id, model);
    await _markAgain(id, PendingChange.save);
    _changed.add(null);
  }

  @override
  Future<void> deleteChange(String id) async {
    await _pendingBox.put(id, PendingChange.delete.name);
    await _box.delete(id);
    await _markAgain(id, PendingChange.delete);
    _changed.add(null);
  }

  /// A sync can finish between our two writes and remove the mark. Then the
  /// change would never be sent. To send it two times is safe.
  Future<void> _markAgain(String id, PendingChange change) async {
    if (_pendingBox.get(id) == change.name) return;
    await _pendingBox.put(id, change.name);
  }

  @override
  Future<void> saveFromBackend(
    List<FeatureModel> models, {
    required bool replace,
  }) async {
    final byId = {
      for (final model in models)
        if (model.id case final String id)
          if (!_pendingBox.containsKey(id)) id: model,
    };
    await _box.putAll(byId);
    if (replace) {
      await _box.deleteAll(
        _box.keys
            .where(
              (id) => !byId.containsKey(id) && !_pendingBox.containsKey(id),
            )
            .toList(),
      );
    }
    _changed.add(null);
  }

  @override
  Future<void> remove(String id) async {
    await _box.delete(id);
    await _pendingBox.delete(id);
    _changed.add(null);
  }

  @override
  List<String> getPendingIds() => _pendingBox.keys.cast<String>().toList();

  @override
  PendingChange? getPending(String id) {
    final name = _pendingBox.get(id);
    return name == null ? null : PendingChange.values.byName(name);
  }

  @override
  Future<void> removePending(String id) => _pendingBox.delete(id);

  @override
  Future<void> clear() async {
    await _pendingBox.clear();
    await _box.clear();
    _changed.add(null);
  }
}
