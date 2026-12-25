import 'package:flutter/material.dart';

import '../constants/app_sizes.dart';
import '../constants/app_text.dart';
import '../l10n/app_localizations.dart';

/// A text in the middle of the screen, for an empty list or an error.
class AppMessage extends StatelessWidget {
  const AppMessage({
    required this.text,
    required this.onTryAgain,
    super.key,
  });

  final String text;
  final VoidCallback onTryAgain;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.l),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              text,
              textAlign: TextAlign.center,
              style: AppText.body(context),
            ),
            const SizedBox(height: AppSizes.m),
            FilledButton(
              onPressed: onTryAgain,
              child: Text(AppLocalizations.of(context).buttonTryAgain),
            ),
          ],
        ),
      ),
    );
  }
}
