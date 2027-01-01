import 'package:flutter/material.dart';

import '../../../core/errors/result.dart';
import '../../../core/l10n/app_localizations.dart';

/// Asks for the password, then deletes the account.
///
/// It stays open when `onDelete` fails, so the user can try again.
class DeleteAccountDialog extends StatefulWidget {
  const DeleteAccountDialog({required this.onDelete, super.key});

  final Future<Result<void>> Function(String password) onDelete;

  static Future<void> show(
    BuildContext context, {
    required Future<Result<void>> Function(String password) onDelete,
  }) =>
      showDialog<void>(
        context: context,
        builder: (context) => DeleteAccountDialog(onDelete: onDelete),
      );

  @override
  State<DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<DeleteAccountDialog> {
  final TextEditingController _password = TextEditingController();

  bool _isDeleting = false;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    if (_isDeleting) return;
    if (_password.text.isEmpty) {
      setState(() => _error = AppLocalizations.of(context).errorBadInput);
      return;
    }

    setState(() {
      _isDeleting = true;
      _error = null;
    });
    final result = await widget.onDelete(_password.text);
    if (!mounted) return;

    switch (result) {
      case Success():
        // The router can already be on the login page. Do not close that.
        if (ModalRoute.of(context)?.isCurrent ?? false) Navigator.pop(context);
      case Failure(:final error):
        setState(() {
          _isDeleting = false;
          _error = error.message(context);
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);

    return AlertDialog(
      title: Text(texts.authDeleteAccount),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(texts.authDeleteQuestion),
          TextField(
            controller: _password,
            enabled: !_isDeleting,
            obscureText: true,
            onSubmitted: (_) => _delete(),
            decoration: InputDecoration(
              labelText: texts.authPassword,
              errorText: _error,
              errorMaxLines: 3,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _isDeleting ? null : () => Navigator.pop(context),
          child: Text(texts.buttonCancel),
        ),
        FilledButton(
          onPressed: _isDeleting ? null : _delete,
          child: Text(texts.buttonDelete),
        ),
      ],
    );
  }
}
