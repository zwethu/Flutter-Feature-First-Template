import 'package:flutter/material.dart';

import '../constants/app_sizes.dart';
import '../constants/app_text.dart';
import '../l10n/app_localizations.dart';

class UpdateScreen extends StatelessWidget {
  const UpdateScreen({required this.onUpdate, this.onLater, super.key});

  final VoidCallback onUpdate;

  /// Null when the user must update.
  final VoidCallback? onLater;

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
                Text(texts.updateTitle, style: AppText.headline(context)),
                const SizedBox(height: AppSizes.s),
                Text(
                  onLater == null ? texts.updateRequired : texts.updateOptional,
                  textAlign: TextAlign.center,
                  style: AppText.body(context),
                ),
                const SizedBox(height: AppSizes.l),
                FilledButton(
                  onPressed: onUpdate,
                  child: Text(texts.updateNow),
                ),
                if (onLater != null)
                  TextButton(
                    onPressed: onLater,
                    child: Text(texts.updateLater),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
