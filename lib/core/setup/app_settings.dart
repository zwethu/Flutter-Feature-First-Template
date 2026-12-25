import 'package:flutter/material.dart';

import '../storage/local_storage.dart';

/// The theme and language that the user picked. Saved on the phone.
///
/// It only uses Flutter's own [ChangeNotifier], so it works with Riverpod,
/// Provider and Bloc.
class AppSettings extends ChangeNotifier {
  AppSettings(this._storage)
      : _themeMode =
            ThemeMode.values.asNameMap()[_storage.read<String>(_themeKey)] ??
                ThemeMode.system,
        _locale = _toLocale(_storage.read<String>(_languageKey));

  static const String _themeKey = 'theme';
  static const String _languageKey = 'language';

  final LocalStorage _storage;
  ThemeMode _themeMode;
  Locale? _locale;

  /// Light, dark, or the same as the phone.
  ThemeMode get themeMode => _themeMode;

  /// Null means: use the language of the phone.
  Locale? get locale => _locale;

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    await _storage.write(_themeKey, mode.name);
  }

  Future<void> setLocale(Locale? locale) async {
    _locale = locale;
    notifyListeners();
    if (locale == null) {
      await _storage.delete(_languageKey);
    } else {
      await _storage.write(_languageKey, locale.languageCode);
    }
  }

  static Locale? _toLocale(String? code) => code == null ? null : Locale(code);
}
