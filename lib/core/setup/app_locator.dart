import 'package:connectivity_plus/connectivity_plus.dart';
// Firebase has its own `AuthProvider`, so we take only what we need.
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuth;
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';

import '../../features/auth/repositories/auth_repository.dart';
import '../../features/auth/repositories/auth_repository_impl.dart';
import '../../features/auth/services/auth_service.dart';
import '../../features/auth/services/auth_service_firebase_impl.dart';
import '../../features/auth/state/provider/auth_provider.dart';
import '../../features/feature/models/feature_model.dart';
import '../../features/feature/persistent/feature_persistent.dart';
import '../../features/feature/persistent/feature_persistent_impl.dart';
import '../../features/feature/repositories/feature_repository.dart';
import '../../features/feature/repositories/feature_repository_impl.dart';
import '../../features/feature/services/feature_service.dart';
import '../../features/feature/services/feature_service_http_impl.dart';
import '../network/api_client.dart';
import '../network/internet_checker.dart';
import '../notifications/local_notifications.dart';
import '../notifications/local_notifications_impl.dart';
import '../notifications/push_notifications.dart';
import '../notifications/push_notifications_impl.dart';
import '../storage/local_storage.dart';
import '../update/update_checker.dart';
import '../update/update_checker_impl.dart';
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

    _getIt.registerLazySingleton<LocalNotifications>(
      () => LocalNotificationsImpl(FlutterLocalNotificationsPlugin()),
    );

    // Only with a Firebase project: login, push and version update.
    if (AppConfig.useFirebase) {
      _getIt.registerLazySingleton<PushNotifications>(
        () => PushNotificationsImpl(
          messaging: FirebaseMessaging.instance,
          local: get<LocalNotifications>(),
        ),
      );
      _getIt.registerLazySingleton<UpdateChecker>(
        () => UpdateCheckerImpl(FirebaseRemoteConfig.instance),
      );
      _getIt.registerLazySingleton<AuthService>(
        () => AuthServiceFirebaseImpl(FirebaseAuth.instance),
      );
      _getIt.registerLazySingleton<AuthRepository>(
        () => AuthRepositoryImpl(
          service: get<AuthService>(),
          clearUserData: _clearUserData,
        ),
      );
      _getIt.registerLazySingleton<AuthProvider>(
        () => AuthProvider(repository: get<AuthRepository>()),
      );
    }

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

  /// Runs on logout. Add one line for each feature that saves user data.
  static Future<void> _clearUserData() async {
    await get<FeaturePersistent>().clear();
    await get<LocalNotifications>().cancelAll();
    await get<PushNotifications>().deleteToken();
  }
}
