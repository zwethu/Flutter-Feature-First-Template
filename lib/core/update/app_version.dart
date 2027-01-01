/// A version like `1.2.3`. The build number after `+` is ignored.
class AppVersion {
  const AppVersion._(this._parts);

  final List<int> _parts;

  /// Null when [text] is empty or not a version.
  static AppVersion? tryParse(String text) {
    final numbers = text.trim().split(RegExp(r'[+-]')).first.split('.');
    final parts = <int>[];
    for (final number in numbers) {
      final part = int.tryParse(number);
      if (part == null) return null;
      parts.add(part);
    }
    return AppVersion._(parts);
  }

  bool isOlderThan(AppVersion other) {
    for (var i = 0; i < _parts.length || i < other._parts.length; i++) {
      final mine = i < _parts.length ? _parts[i] : 0;
      final theirs = i < other._parts.length ? other._parts[i] : 0;
      if (mine != theirs) return mine < theirs;
    }
    return false;
  }
}
