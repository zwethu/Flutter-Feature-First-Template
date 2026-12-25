import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../constants/app_colors.dart';
import '../constants/app_sizes.dart';
import '../constants/app_text.dart';
import '../l10n/app_localizations.dart';
import '../setup/app_locator.dart';
import '../setup/app_settings.dart';
import 'app_routes.dart';

/// Which path opens which screen.
abstract final class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: AppRoutes.start,
    routes: [
      GoRoute(
        path: AppRoutes.start,
        builder: (context, state) => const _StartScreen(),
      ),
    ],
  );
}

/// Only here so the app can run. Delete it when you add your first feature.
class _StartScreen extends StatelessWidget {
  const _StartScreen();

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final settings = AppLocator.get<AppSettings>();

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.l),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(texts.startTitle, style: AppText.headline(context)),
                const SizedBox(height: AppSizes.s),
                Text(
                  texts.startBody,
                  textAlign: TextAlign.center,
                  style: AppText.body(context)
                      .copyWith(color: AppColors.mediumGray(context)),
                ),
                const SizedBox(height: AppSizes.l),
                ListenableBuilder(
                  listenable: settings,
                  builder: (context, child) => SegmentedButton<ThemeMode>(
                    segments: [
                      ButtonSegment(
                        value: ThemeMode.system,
                        label: Text(texts.themeSystem),
                      ),
                      ButtonSegment(
                        value: ThemeMode.light,
                        label: Text(texts.themeLight),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        label: Text(texts.themeDark),
                      ),
                    ],
                    selected: {settings.themeMode},
                    onSelectionChanged: (modes) =>
                        settings.setThemeMode(modes.first),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
