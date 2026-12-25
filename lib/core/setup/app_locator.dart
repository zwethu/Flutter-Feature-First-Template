import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';

import '../../features/feature/models/feature_model.dart';
import '../../features/feature/persistent/feature_persistent.dart';
import '../../features/feature/persistent/feature_persistent_impl.dart';
import '../../features/feature/repositories/feature_repository.dart';
import '../../features/feature/repositories/feature_repository_impl.dart';
import '../../features/feature/services/feature_service.dart';
import '../../features/feature/services/feature_service_http_impl.dart';
import '../network/api_client.dart';
import '../network/internet_checker.dart';
import '../storage/local_storage.dart';
import 'app_config.dart';
import 'app_settings.dart';

/// Makes all singletons. "Lazy" means it is made when it is first used.
abstract final class AppLocator {
  static final GetIt _getIt = GetIt.instance;

  static T get<T extends Object>() => _getIt<T>();

  static Future<void> setup() async {
    await LocalStorage.init();

    // Hive models. Add one line for each model you save on the phone.
    Hive.registerAdapter(FeatureModelAdapter());

    // The first screen needs the theme, so we load the settings now.
    _getIt.registerSingleton<AppSettings>(
      AppSettings(await LocalStorage.open('settings')),
    );

    _getIt.registerLazySingleton<ApiClient>(
      () => ApiClient(baseUrl: AppConfig.baseUrl),
    );
    _getIt.registerLazySingleton<InternetChecker>(
      () => InternetChecker(Connectivity()),
    );

    // Your features. Add the services and repositories here too.
    _getIt.registerSingleton<FeaturePersistent>(
      FeaturePersistentImpl(
        box: await Hive.openBox<FeatureModel>(FeaturePersistentImpl.boxName),
        pendingBox:
            await Hive.openBox<String>(FeaturePersistentImpl.pendingBoxName),
      ),
    );
    _getIt.registerLazySingleton<FeatureService>(
      () => FeatureServiceHttpImpl(get<ApiClient>()),
    );
    _getIt.registerLazySingleton<FeatureRepository>(
      () => FeatureRepositoryImpl(
        service: get<FeatureService>(),
        persistent: get<FeaturePersistent>(),
      ),
    );
  }
}
