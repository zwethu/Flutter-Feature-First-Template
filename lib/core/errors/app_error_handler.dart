import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_sizes.dart';
import '../constants/app_text.dart';
import '../l10n/app_localizations.dart';

/// Catches the errors that nobody else caught. Call [setup] once in main.dart.
///
/// For us: it prints the crash, and gives it to `report`. In main.dart,
/// `report` sends it to Crashlytics.
///
/// For the user: a broken widget shows [AppErrorBox] in a release app.
abstract final class AppErrorHandler {
  static void setup({
    void Function(Object error, StackTrace? stack)? report,
  }) {
    // Errors from widgets.
    FlutterError.onError = (details) {
      FlutterError.presentError(details);
      report?.call(details.exception, details.stack);
    };

    // All other errors.
    PlatformDispatcher.instance.onError = (error, stack) {
      debugPrint('Crash: $error\n$stack');
      report?.call(error, stack);
      return true;
    };

    // While we develop, the red screen from Flutter is more useful.
    if (kReleaseMode) {
      ErrorWidget.builder = (details) => const AppErrorBox();
    }
  }
}

/// The friendly message in the place of a broken widget.
class AppErrorBox extends StatelessWidget {
  const AppErrorBox({super.key});

  @override
  Widget build(BuildContext context) {
    // Null when the crash happens above MaterialApp.
    final texts = Localizations.of<AppLocalizations>(context, AppLocalizations);

    return Directionality(
      textDirection: TextDirection.ltr,
      child: ColoredBox(
        color: AppColors.background(context),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.m),
            child: Text(
              texts?.errorCrash ??
                  'Something went wrong. Please go back and try again.',
              textAlign: TextAlign.center,
              style: AppText.body(context).copyWith(
                color: AppColors.text(context),
                decoration: TextDecoration.none,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
