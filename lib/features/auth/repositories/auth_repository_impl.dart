import '../../../core/errors/result.dart';
import '../models/app_user.dart';
import '../services/auth_service.dart';
import 'auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl({
    required AuthService service,
    required Future<void> Function() clearUserData,
  })  : _service = service,
        _clearUserData = clearUserData;

  final AuthService _service;
  final Future<void> Function() _clearUserData;

  @override
  AppUser? get currentUser => _service.currentUser;

  @override
  Stream<AppUser?> userChanges() => _service.userChanges();

  @override
  Future<Result<void>> signUp({
    required String email,
    required String password,
  }) =>
      Result.run(() => _service.signUp(email: email, password: password));

  @override
  Future<Result<void>> logIn({
    required String email,
    required String password,
  }) =>
      Result.run(() => _service.logIn(email: email, password: password));

  // Logout first. When it fails, the user is still in and keeps the data.
  @override
  Future<Result<void>> logOut() => Result.run(() async {
        await _service.logOut();
        await _clearUserData();
      });

  @override
  Future<Result<void>> deleteAccount(String password) => Result.run(() async {
        await _service.deleteAccount(password);
        await _clearUserData();
      });

  @override
  Future<Result<void>> sendPasswordReset(String email) =>
      Result.run(() => _service.sendPasswordReset(email));
}
