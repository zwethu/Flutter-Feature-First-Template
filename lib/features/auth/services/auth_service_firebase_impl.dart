import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/errors/firebase_auth_error.dart';
import '../models/app_user.dart';
import 'auth_service.dart';

/// Email and password login with Firebase.
///
/// Turn on "Email/Password" in the Firebase console first.
class AuthServiceFirebaseImpl implements AuthService {
  const AuthServiceFirebaseImpl(this._auth);

  final FirebaseAuth _auth;

  @override
  AppUser? get currentUser => _toUser(_auth.currentUser);

  @override
  Stream<AppUser?> userChanges() => _auth.authStateChanges().map(_toUser);

  @override
  Future<void> signUp({required String email, required String password}) =>
      _run(
        () => _auth.createUserWithEmailAndPassword(
          email: email,
          password: password,
        ),
      );

  @override
  Future<void> logIn({required String email, required String password}) => _run(
        () => _auth.signInWithEmailAndPassword(
          email: email,
          password: password,
        ),
      );

  @override
  Future<void> logOut() => _run(_auth.signOut);

  // Firebase deletes only after a new login, so we check the password first.
  @override
  Future<void> deleteAccount(String password) => _run(() async {
        final user = _auth.currentUser;
        final email = user?.email;
        if (user == null || email == null) {
          throw const AppException(AppErrorType.notLoggedIn);
        }
        await user.reauthenticateWithCredential(
          EmailAuthProvider.credential(email: email, password: password),
        );
        await user.delete();
        return null;
      });

  @override
  Future<void> sendPasswordReset(String email) =>
      _run(() => _auth.sendPasswordResetEmail(email: email));

  static Future<void> _run(Future<Object?> Function() call) async {
    try {
      await call();
    } on FirebaseAuthException catch (error) {
      throw FirebaseAuthError.from(error);
    }
  }

  static AppUser? _toUser(User? user) =>
      user == null ? null : AppUser(id: user.uid, email: user.email);
}
