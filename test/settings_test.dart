import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_feature_first_template/core/setup/app_settings.dart';
import 'package:flutter_feature_first_template/core/storage/local_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';

void main() {
  late LocalStorage storage;

  // `bytes` keeps the box in memory, so the test needs no phone storage.
  setUp(() async {
    storage = LocalStorage(await Hive.openBox('test', bytes: Uint8List(0)));
  });
  tearDown(Hive.close);

  test('starts with the theme and language of the phone', () {
    final settings = AppSettings(storage);
    expect(settings.themeMode, ThemeMode.system);
    expect(settings.locale, isNull);
  });

  test('remembers the theme and language after a restart', () async {
    final settings = AppSettings(storage);
    await settings.setThemeMode(ThemeMode.dark);
    await settings.setLocale(const Locale('en'));

    final restarted = AppSettings(storage);
    expect(restarted.themeMode, ThemeMode.dark);
    expect(restarted.locale, const Locale('en'));
  });

  test('can go back to the language of the phone', () async {
    final settings = AppSettings(storage);
    await settings.setLocale(const Locale('en'));
    await settings.setLocale(null);
    expect(AppSettings(storage).locale, isNull);
  });

  test('a broken saved value does not crash the app', () async {
    await storage.write('theme', 123);
    expect(AppSettings(storage).themeMode, ThemeMode.system);
  });
}
