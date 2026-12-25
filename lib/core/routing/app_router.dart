import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/feature/repositories/feature_repository.dart';
import '../../features/feature/screens/feature_screen.dart';
import '../../features/feature/state/riverpod/feature_notifier.dart';
import '../constants/app_colors.dart';
import '../constants/app_sizes.dart';
import '../constants/app_text.dart';
import '../l10n/app_localizations.dart';
import '../network/internet_checker.dart';
import '../setup/app_locator.dart';
import '../setup/app_settings.dart';
import 'app_routes.dart';

/// Which path opens which screen.
///
/// This is the place to call `AppLocator.get` and give the result to a screen.
/// The screen itself gets everything from its constructor.
abstract final class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: AppRoutes.start,
    routes: [
      GoRoute(
        path: AppRoutes.start,
        builder: (context, state) => StartScreen(
          settings: AppLocator.get<AppSettings>(),
        ),
      ),
      GoRoute(
        path: AppRoutes.feature,
        builder: (context, state) => ProviderScope(
          overrides: [
            FeatureNotifier.provider.overrideWith(
              () => FeatureNotifier(
                repository: AppLocator.get<FeatureRepository>(),
                internet: AppLocator.get<InternetChecker>(),
              ),
            ),
          ],
          child: const FeatureScreen(),
        ),
      ),
    ],
  );
}

/// Only here so the app can run. Delete it when you add your first feature.
class StartScreen extends StatelessWidget {
  const StartScreen({required this.settings, super.key});

  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);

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
                const SizedBox(height: AppSizes.l),
                FilledButton(
                  onPressed: () => context.push(AppRoutes.feature),
                  child: Text(texts.startButton),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
