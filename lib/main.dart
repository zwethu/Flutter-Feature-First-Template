import 'dart:async';

import 'package:flutter/material.dart';

import 'core/constants/app_theme.dart';
import 'core/errors/app_error_handler.dart';
import 'core/l10n/app_localizations.dart';
import 'core/notifications/app_notifications.dart';
import 'core/notifications/local_notifications.dart';
import 'core/notifications/push_notifications.dart';
import 'core/routing/app_router.dart';
import 'core/routing/app_routes.dart';
import 'core/setup/app_config.dart';
import 'core/setup/app_firebase.dart';
import 'core/setup/app_locator.dart';
import 'core/setup/app_settings.dart';
import 'core/update/update_checker.dart';
import 'core/update/update_gate.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  AppErrorHandler.setup(report: AppFirebase.reportCrash);
  await AppFirebase.setup();
  await AppLocator.setup();
  runApp(
    App(
      settings: AppLocator.get<AppSettings>(),
      updateChecker:
          AppConfig.useFirebase ? AppLocator.get<UpdateChecker>() : null,
    ),
  );

  // After runApp, so a slow start does not keep the screen empty.
  unawaited(
    AppNotifications.setup(
      local: AppLocator.get<LocalNotifications>(),
      push: AppConfig.useFirebase ? AppLocator.get<PushNotifications>() : null,
      openPage: (route) => route == AppRoutes.start
          ? AppRouter.router.go(route)
          : unawaited(AppRouter.router.push(route)),
    ),
  );
}

class App extends StatelessWidget {
  const App({required this.settings, this.updateChecker, super.key});

  final AppSettings settings;

  /// Null when Firebase is off. Then there is no update check.
  final UpdateChecker? updateChecker;

  @override
  Widget build(BuildContext context) {
    // Builds again when the user changes the theme or language.
    return ListenableBuilder(
      listenable: settings,
      builder: (context, child) => MaterialApp.router(
        title: 'Flutter Feature First Template',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: settings.themeMode,
        locale: settings.locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: AppRouter.router,
        builder: (context, child) => switch (updateChecker) {
          final UpdateChecker checker =>
            UpdateGate(checker: checker, child: child!),
          null => child!,
        },
      ),
    );
  }
}
