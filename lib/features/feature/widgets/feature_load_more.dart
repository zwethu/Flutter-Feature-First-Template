import 'package:flutter/material.dart';

import '../../../core/constants/app_sizes.dart';
import '../../../core/l10n/app_localizations.dart';
import '../state/feature_state.dart';

/// The last row of the list. When it is built, the next page loads.
class FeatureLoadMore extends StatelessWidget {
  const FeatureLoadMore({
    required this.state,
    required this.onLoadMore,
    this.loading = const Center(
      child: Padding(
        padding: EdgeInsets.all(AppSizes.m),
        child: CircularProgressIndicator(),
      ),
    ),
    super.key,
  });

  final FeatureState state;
  final VoidCallback onLoadMore;

  /// What the user sees while the page loads.
  final Widget loading;

  @override
  Widget build(BuildContext context) {
    // After an error we wait for the user. If not, we would try forever.
    if (state.error != null) {
      return Center(
        child: TextButton(
          onPressed: onLoadMore,
          child: Text(AppLocalizations.of(context).buttonTryAgain),
        ),
      );
    }

    // The state can not change while Flutter builds, so we wait a moment.
    if (state.canLoadMore) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) onLoadMore();
      });
    }
    return loading;
  }
}
