import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/result.dart';
import '../../../core/l10n/app_localizations.dart';
import '../models/feature_model.dart';
import '../state/riverpod/feature_notifier.dart';
import '../widgets/feature_form_dialog.dart';
import '../widgets/feature_list.dart';

/// The list: loading, empty, error, pull to refresh, load more,
/// add, edit and delete.
///
/// Only this file knows Riverpod. The widgets get everything from their
/// constructor.
class FeatureScreen extends ConsumerStatefulWidget {
  const FeatureScreen({super.key});

  @override
  ConsumerState<FeatureScreen> createState() => _FeatureScreenState();
}

class _FeatureScreenState extends ConsumerState<FeatureScreen> {
  FeatureNotifier get _notifier => ref.read(FeatureNotifier.provider.notifier);

  @override
  void initState() {
    super.initState();
    // The state can not change while Flutter builds, so we wait a moment.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _notifier.load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final state = ref.watch(FeatureNotifier.provider);

    // With an empty list, the error is in the middle of the screen. With an
    // old list, we keep the list and show a small message.
    ref.listen(FeatureNotifier.provider, (before, now) {
      final error = now.error;
      if (error != null && error != before?.error && now.models.isNotEmpty) {
        _showMessage(error.message(context));
      }
      final syncError = now.syncError;
      if (syncError != null && syncError != before?.syncError) {
        _showMessage(syncError.message(context));
      }
    });

    return Scaffold(
      appBar: AppBar(title: Text(texts.featureTitle)),
      floatingActionButton: FloatingActionButton(
        onPressed: _add,
        tooltip: texts.featureAdd,
        child: const Icon(Icons.add),
      ),
      body: SafeArea(
        child: FeatureList(
          state: state,
          onLoad: _notifier.load,
          onLoadMore: _notifier.loadMore,
          onEdit: _edit,
          onDelete: _delete,
        ),
      ),
    );
  }

  Future<void> _add() => FeatureFormDialog.show(
        context,
        onSave: (title) => _notifier.add(FeatureModel(title: title)),
      );

  Future<void> _edit(FeatureModel model) => FeatureFormDialog.show(
        context,
        model: model,
        onSave: (title) => _notifier.update(model.copyWith(title: title)),
      );

  Future<void> _delete(FeatureModel model) async {
    final id = model.id;
    if (id == null) return;
    final texts = AppLocalizations.of(context);

    final isSure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(texts.featureDeleteQuestion),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(texts.buttonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(texts.buttonDelete),
          ),
        ],
      ),
    );
    if (isSure != true || !mounted) return;

    final result = await _notifier.delete(id);
    if (!mounted) return;
    if (result case Failure(:final error)) {
      _showMessage(error.message(context));
    }
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }
}
