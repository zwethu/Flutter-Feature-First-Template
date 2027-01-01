import 'app_version.dart';

enum UpdateStatus {
  none,

  /// A newer version is in the store. The user can skip it.
  optional,

  /// This version is too old. The user must update.
  required;

  static UpdateStatus from({
    required String current,
    required String minimum,
    required String latest,
  }) {
    final mine = AppVersion.tryParse(current);
    if (mine == null) return none;

    final oldest = AppVersion.tryParse(minimum);
    if (oldest != null && mine.isOlderThan(oldest)) return required;

    final newest = AppVersion.tryParse(latest);
    if (newest != null && mine.isOlderThan(newest)) return optional;

    return none;
  }
}
