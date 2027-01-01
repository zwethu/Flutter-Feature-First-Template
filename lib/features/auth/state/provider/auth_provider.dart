import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../core/errors/result.dart';
import '../../models/app_user.dart';
import '../../repositories/auth_repository.dart';

/// Who is logged in. One for the whole app, because the router listens to it.
class AuthProvider extends ChangeNotifier {
  AuthProvider({required AuthRepository repository})
      : _repository = repository,
        _user = repository.currentUser {
    _subscription = _repository.userChanges().listen((user) {
      if (user == _user) return;
      _user = user;
      notifyListeners();
    });
  }

  final AuthRepository _repository;
  late final StreamSubscription<AppUser?> _subscription;

  AppUser? _user;
  AppUser? get user => _user;
  bool get isLoggedIn => _user != null;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isDisposed = false;

  Future<Result<void>> logIn({
    required String email,
    required String password,
  }) =>
      _run(() => _repository.logIn(email: email, password: password));

  Future<Result<void>> signUp({
    required String email,
    required String password,
  }) =>
      _run(() => _repository.signUp(email: email, password: password));

  Future<Result<void>> logOut() => _run(_repository.logOut);

  Future<Result<void>> deleteAccount(String password) =>
      _run(() => _repository.deleteAccount(password));

  Future<Result<void>> sendPasswordReset(String email) =>
      _run(() => _repository.sendPasswordReset(email));

  Future<Result<void>> _run(Future<Result<void>> Function() call) async {
    _setLoading(true);
    final result = await call();
    _setLoading(false);
    return result;
  }

  void _setLoading(bool value) {
    if (_isDisposed) return;
    _isLoading = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    _subscription.cancel();
    super.dispose();
  }
}
