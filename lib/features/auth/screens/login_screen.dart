import 'package:flutter/material.dart';

import '../../../core/constants/app_sizes.dart';
import '../../../core/errors/result.dart';
import '../../../core/l10n/app_localizations.dart';
import '../state/provider/auth_provider.dart';
import '../widgets/login_form.dart';

/// Log in, sign up and "forgot password".
///
/// It does not open the next page. The router sees the login and does it.
class LoginScreen extends StatefulWidget {
  const LoginScreen({required this.auth, super.key});

  final AuthProvider auth;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();

  bool _isSignUp = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (widget.auth.isLoading) return;
    final email = _email.text.trim();
    // A password can start or end with a space, so we do not trim it.
    final password = _password.text;
    if (email.isEmpty || password.isEmpty) {
      setState(() => _error = AppLocalizations.of(context).errorBadInput);
      return;
    }

    setState(() => _error = null);
    final result = _isSignUp
        ? await widget.auth.signUp(email: email, password: password)
        : await widget.auth.logIn(email: email, password: password);
    if (!mounted) return;
    if (result case Failure(:final error)) {
      setState(() => _error = error.message(context));
    }
  }

  Future<void> _resetPassword() async {
    final texts = AppLocalizations.of(context);
    final email = _email.text.trim();
    if (email.isEmpty) {
      setState(() => _error = texts.errorBadInput);
      return;
    }

    setState(() => _error = null);
    final result = await widget.auth.sendPasswordReset(email);
    if (!mounted) return;
    switch (result) {
      case Success():
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(texts.authResetSent)));
      case Failure(:final error):
        setState(() => _error = error.message(context));
    }
  }

  void _switchMode() => setState(() {
        _isSignUp = !_isSignUp;
        _error = null;
      });

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isSignUp ? texts.authSignUp : texts.authLogIn),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSizes.l),
            child: ListenableBuilder(
              listenable: widget.auth,
              builder: (context, child) => LoginForm(
                email: _email,
                password: _password,
                isSignUp: _isSignUp,
                isLoading: widget.auth.isLoading,
                error: _error,
                onSubmit: _submit,
                onSwitch: _switchMode,
                onForgotPassword: _resetPassword,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
