import '../../../core/errors/result.dart';
import '../models/app_user.dart';

/// The contract: what the app can do with login. Never throws.
abstract interface class AuthRepository {
  AppUser? get currentUser;

  Stream<AppUser?> userChanges();

  Future<Result<void>> signUp({
    required String email,
    required String password,
  });

  Future<Result<void>> logIn({
    required String email,
    required String password,
  });

  /// Also deletes the saved data of this user from the phone.
  Future<Result<void>> logOut();

  /// Also deletes the saved data of this user from the phone.
  Future<Result<void>> deleteAccount(String password);

  Future<Result<void>> sendPasswordReset(String email);
}
