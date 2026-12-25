import 'package:flutter/material.dart';

import 'core/constants/app_theme.dart';
import 'core/errors/app_error_handler.dart';
import 'core/l10n/app_localizations.dart';
import 'core/routing/app_router.dart';
import 'core/setup/app_firebase.dart';
import 'core/setup/app_locator.dart';
import 'core/setup/app_settings.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  AppErrorHandler.setup(report: AppFirebase.reportCrash);
  await AppFirebase.setup();
  await AppLocator.setup();
  runApp(const App());
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = AppLocator.get<AppSettings>();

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
      ),
    );
  }
}
