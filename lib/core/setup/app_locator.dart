import 'package:get_it/get_it.dart';

import '../network/api_client.dart';
import '../storage/local_storage.dart';
import 'app_config.dart';
import 'app_settings.dart';

/// Makes all singletons. "Lazy" means it is made when it is first used.
abstract final class AppLocator {
  static final GetIt _getIt = GetIt.instance;

  static T get<T extends Object>() => _getIt<T>();

  static Future<void> setup() async {
    await LocalStorage.init();

    // The first screen needs the theme, so we load the settings now.
    _getIt.registerSingleton<AppSettings>(
      AppSettings(await LocalStorage.open('settings')),
    );

    _getIt.registerLazySingleton<ApiClient>(
      () => ApiClient(baseUrl: AppConfig.baseUrl),
    );

    // Add the services and repositories of your features here.
  }
}
