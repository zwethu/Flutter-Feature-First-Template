import '../models/app_user.dart';

/// The contract: what the login backend can do.
///
/// To use your own backend, write a new class that implements this, and
/// change one line in `AppLocator`.
///
/// Every method that returns a Future throws an `AppException` when it fails.
abstract interface class AuthService {
  /// Null when nobody is logged in.
  AppUser? get currentUser;

  /// The user again, after every login and logout.
  Stream<AppUser?> userChanges();

  Future<void> signUp({required String email, required String password});

  Future<void> logIn({required String email, required String password});

  Future<void> logOut();

  /// Deletes the account for ever. The password proves it is the owner.
  Future<void> deleteAccount(String password);

  Future<void> sendPasswordReset(String email);
}
