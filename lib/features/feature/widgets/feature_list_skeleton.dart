import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../models/feature_model.dart';
import 'feature_list_item.dart';

/// Gray rows while the first page loads. It uses the real row, so it always
/// has the same shape as the list.
class FeatureListSkeleton extends StatelessWidget {
  const FeatureListSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    // Nobody can read this text. Only its length is important.
    final model =
        FeatureModel(title: 'Some long title', createdAt: DateTime(2026));

    return Skeletonizer(
      child: ListView.builder(
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 8,
        itemBuilder: (context, index) =>
            FeatureListItem(model: model, onTap: () {}, onDelete: () {}),
      ),
    );
  }
}
