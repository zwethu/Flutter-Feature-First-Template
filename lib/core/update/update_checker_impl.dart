import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import 'update_checker.dart';
import 'update_status.dart';

/// Reads the versions from Firebase Remote Config. Android and iOS only.
class UpdateCheckerImpl implements UpdateChecker {
  UpdateCheckerImpl(this._config);

  final FirebaseRemoteConfig _config;

  Uri? _storeUrl;

  @override
  Future<UpdateStatus> check() async {
    final urlKey = switch (defaultTargetPlatform) {
      TargetPlatform.android => 'android_store_url',
      TargetPlatform.iOS => 'ios_store_url',
      _ => null,
    };
    if (kIsWeb || urlKey == null) return UpdateStatus.none;

    try {
      await _config.setConfigSettings(
        RemoteConfigSettings(
          fetchTimeout: const Duration(seconds: 10),
          // Firebase limits how often we can ask, so release builds wait.
          minimumFetchInterval:
              kDebugMode ? Duration.zero : const Duration(hours: 1),
        ),
      );
      await _config.fetchAndActivate();

      // Without a store link the user could not update, so we do not ask.
      final url = _config.getString(urlKey);
      if (url.isEmpty) return UpdateStatus.none;
      _storeUrl = Uri.tryParse(url);
      if (_storeUrl == null) return UpdateStatus.none;

      final info = await PackageInfo.fromPlatform();
      return UpdateStatus.from(
        current: info.version,
        minimum: _config.getString('min_version'),
        latest: _config.getString('latest_version'),
      );
    } catch (error) {
      debugPrint('Update check failed: $error');
      return UpdateStatus.none;
    }
  }

  @override
  Future<void> openStore() async {
    final url = _storeUrl;
    if (url == null) return;
    await launchUrl(url, mode: LaunchMode.externalApplication);
  }
}
