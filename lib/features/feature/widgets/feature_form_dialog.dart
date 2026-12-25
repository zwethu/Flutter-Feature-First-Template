import 'package:flutter/material.dart';

import '../../../core/errors/result.dart';
import '../../../core/l10n/app_localizations.dart';
import '../models/feature_model.dart';

/// Add or edit one model.
///
/// It closes only after `onSave` worked. When it fails, the user still has
/// the text and can try again.
class FeatureFormDialog extends StatefulWidget {
  const FeatureFormDialog({required this.onSave, this.model, super.key});

  /// Null = add a new one.
  final FeatureModel? model;

  final Future<Result<FeatureModel>> Function(String title) onSave;

  static Future<void> show(
    BuildContext context, {
    required Future<Result<FeatureModel>> Function(String title) onSave,
    FeatureModel? model,
  }) =>
      showDialog<void>(
        context: context,
        builder: (context) => FeatureFormDialog(onSave: onSave, model: model),
      );

  @override
  State<FeatureFormDialog> createState() => _FeatureFormDialogState();
}

class _FeatureFormDialogState extends State<FeatureFormDialog> {
  late final TextEditingController _title =
      TextEditingController(text: widget.model?.title);

  bool _isSaving = false;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSaving) return;
    final title = _title.text.trim();
    if (title.isEmpty) {
      setState(() => _error = AppLocalizations.of(context).errorBadInput);
      return;
    }

    setState(() {
      _isSaving = true;
      _error = null;
    });
    final result = await widget.onSave(title);
    if (!mounted) return;

    switch (result) {
      case Success():
        Navigator.pop(context);
      case Failure(:final error):
        setState(() {
          _isSaving = false;
          _error = error.message(context);
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);

    return AlertDialog(
      title: Text(widget.model == null ? texts.featureAdd : texts.featureEdit),
      content: TextField(
        controller: _title,
        autofocus: true,
        enabled: !_isSaving,
        onSubmitted: (_) => _save(),
        decoration: InputDecoration(
          labelText: texts.featureTitleLabel,
          errorText: _error,
          errorMaxLines: 3,
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.pop(context),
          child: Text(texts.buttonCancel),
        ),
        FilledButton(
          onPressed: _isSaving ? null : _save,
          child: Text(texts.buttonSave),
        ),
      ],
    );
  }
}
