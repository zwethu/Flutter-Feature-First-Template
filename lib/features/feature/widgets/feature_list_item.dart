import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text.dart';
import '../../../core/l10n/app_localizations.dart';
import '../models/feature_model.dart';

/// One row of the list.
class FeatureListItem extends StatelessWidget {
  const FeatureListItem({
    required this.model,
    required this.onTap,
    required this.onDelete,
    super.key,
  });

  final FeatureModel model;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final createdAt = model.createdAt;

    return ListTile(
      onTap: onTap,
      title: Text(
        model.title ?? texts.featureNoTitle,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: AppText.body(context),
      ),
      subtitle: createdAt == null
          ? null
          : Text(
              MaterialLocalizations.of(context)
                  .formatMediumDate(createdAt.toLocal()),
              style: AppText.label(context)
                  .copyWith(color: AppColors.mediumGray(context)),
            ),
      trailing: IconButton(
        onPressed: onDelete,
        tooltip: texts.buttonDelete,
        icon: Icon(Icons.delete_outline, color: AppColors.error(context)),
      ),
    );
  }
}
