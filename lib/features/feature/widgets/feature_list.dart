import 'package:flutter/material.dart';

import '../../../core/constants/app_sizes.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/reusable_widgets/app_message.dart';
import '../models/feature_model.dart';
import '../state/feature_state.dart';
import 'feature_list_item.dart';
import 'feature_list_skeleton.dart';
import 'feature_load_more.dart';

/// Shows the state: loading, empty, error or the list.
class FeatureList extends StatelessWidget {
  const FeatureList({
    required this.state,
    required this.onLoad,
    required this.onLoadMore,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  final FeatureState state;
  final Future<void> Function() onLoad;
  final VoidCallback onLoadMore;
  final ValueChanged<FeatureModel> onEdit;
  final ValueChanged<FeatureModel> onDelete;

  @override
  Widget build(BuildContext context) {
    final models = state.models;
    final error = state.error;

    if (models.isEmpty && error != null) {
      return AppMessage(text: error.message(context), onTryAgain: onLoad);
    }
    if (models.isEmpty && !state.hasMore) {
      return AppMessage(
        text: AppLocalizations.of(context).featureEmpty,
        onTryAgain: onLoad,
      );
    }
    if (models.isEmpty) {
      return FeatureLoadMore(
        state: state,
        onLoadMore: onLoadMore,
        loading: const FeatureListSkeleton(),
      );
    }

    return RefreshIndicator(
      onRefresh: onLoad,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        // Space, so the add button does not cover the last item.
        padding: const EdgeInsets.only(bottom: AppSizes.xl * 3),
        itemCount: models.length + (state.hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == models.length) {
            return FeatureLoadMore(state: state, onLoadMore: onLoadMore);
          }
          final model = models[index];
          return FeatureListItem(
            key: ValueKey(model.id),
            model: model,
            onTap: () => onEdit(model),
            onDelete: () => onDelete(model),
          );
        },
      ),
    );
  }
}
