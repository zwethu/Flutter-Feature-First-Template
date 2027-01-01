import 'package:flutter/material.dart';

import '../../../core/constants/app_sizes.dart';
import '../../../core/l10n/app_localizations.dart';

/// The email and password boxes with their buttons.
class LoginForm extends StatelessWidget {
  const LoginForm({
    required this.email,
    required this.password,
    required this.isSignUp,
    required this.isLoading,
    required this.error,
    required this.onSubmit,
    required this.onSwitch,
    required this.onForgotPassword,
    super.key,
  });

  final TextEditingController email;
  final TextEditingController password;
  final bool isSignUp;
  final bool isLoading;
  final String? error;
  final VoidCallback onSubmit;
  final VoidCallback onSwitch;
  final VoidCallback onForgotPassword;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);

    return AutofillGroup(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: email,
            enabled: !isLoading,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autocorrect: false,
            autofillHints: const [AutofillHints.email],
            decoration: InputDecoration(labelText: texts.authEmail),
          ),
          const SizedBox(height: AppSizes.m),
          TextField(
            controller: password,
            enabled: !isLoading,
            obscureText: true,
            autofillHints: [
              if (isSignUp)
                AutofillHints.newPassword
              else
                AutofillHints.password,
            ],
            onSubmitted: (_) => onSubmit(),
            decoration: InputDecoration(
              labelText: texts.authPassword,
              errorText: error,
              errorMaxLines: 3,
            ),
          ),
          const SizedBox(height: AppSizes.l),
          FilledButton(
            onPressed: isLoading ? null : onSubmit,
            child: Text(isSignUp ? texts.authSignUp : texts.authLogIn),
          ),
          TextButton(
            onPressed: isLoading ? null : onSwitch,
            child: Text(isSignUp ? texts.authHaveAccount : texts.authNewHere),
          ),
          if (!isSignUp)
            TextButton(
              onPressed: isLoading ? null : onForgotPassword,
              child: Text(texts.authForgotPassword),
            ),
        ],
      ),
    );
  }
}
