import 'package:hive_ce_flutter/hive_ce_flutter.dart';

/// Saves small data on the phone with Hive. One [LocalStorage] is one box.
///
/// Do not save passwords or login tokens here. The data is not encrypted.
class LocalStorage {
  const LocalStorage(this._box);

  final Box<dynamic> _box;

  /// Call once, before [open].
  static Future<void> init() => Hive.initFlutter();

  static Future<LocalStorage> open(String name) async =>
      LocalStorage(await Hive.openBox<dynamic>(name));

  /// Returns null when there is no value, or when it has another type.
  T? read<T>(String key) {
    final value = _box.get(key);
    return value is T ? value : null;
  }

  Future<void> write(String key, Object value) => _box.put(key, value);

  Future<void> delete(String key) => _box.delete(key);

  Future<void> clear() => _box.clear();
}
