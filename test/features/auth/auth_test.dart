import 'dart:async';

import 'package:flutter_feature_first_template/core/errors/app_exception.dart';
import 'package:flutter_feature_first_template/core/errors/result.dart';
import 'package:flutter_feature_first_template/core/notifications/notification_route.dart';
import 'package:flutter_feature_first_template/core/routing/app_routes.dart';
import 'package:flutter_feature_first_template/core/routing/auth_redirect.dart';
import 'package:flutter_feature_first_template/features/auth/models/app_user.dart';
import 'package:flutter_feature_first_template/features/auth/repositories/auth_repository_impl.dart';
import 'package:flutter_feature_first_template/features/auth/services/auth_service.dart';
import 'package:flutter_feature_first_template/features/auth/state/provider/auth_provider.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeAuthService implements AuthService {
  final StreamController<AppUser?> _changes = StreamController.broadcast();

  /// Set it to make the next call fail.
  AppException? error;

  @override
  AppUser? currentUser;

  @override
  Stream<AppUser?> userChanges() => _changes.stream;

  @override
  Future<void> signUp({required String email, required String password}) =>
      logIn(email: email, password: password);

  @override
  Future<void> logIn({required String email, required String password}) async {
    _check();
    _set(AppUser(id: '1', email: email));
  }

  @override
  Future<void> logOut() async {
    _check();
    _set(null);
  }

  @override
  Future<void> deleteAccount(String password) => logOut();

  @override
  Future<void> sendPasswordReset(String email) async => _check();

  void _check() {
    final error = this.error;
    if (error != null) throw error;
  }

  void _set(AppUser? user) {
    currentUser = user;
    _changes.add(user);
  }
}

void main() {
  late FakeAuthService service;
  late AuthRepositoryImpl repository;
  late int cleared;

  setUp(() {
    service = FakeAuthService();
    cleared = 0;
    repository = AuthRepositoryImpl(
      service: service,
      clearUserData: () async => cleared++,
    );
  });

  test('logout deletes the saved data', () async {
    await repository.logOut();
    expect(cleared, 1);
  });

  test('a failed logout keeps the saved data', () async {
    service.error = const AppException(AppErrorType.noInternet);
    expect(await repository.logOut(), isA<Failure<void>>());
    expect(cleared, 0);
  });

  test('delete account deletes the saved data', () async {
    expect(await repository.deleteAccount('secret1'), isA<Success<void>>());
    expect(cleared, 1);
  });

  test('a failed account delete keeps the saved data', () async {
    service.error = const AppException(AppErrorType.wrongLogin);
    expect(await repository.deleteAccount('wrong'), isA<Failure<void>>());
    expect(cleared, 0);
  });

  test('the state follows login and logout', () async {
    final auth = AuthProvider(repository: repository);
    addTearDown(auth.dispose);

    await auth.logIn(email: 'a@b.com', password: 'secret1');
    await pumpEventQueue();
    expect(auth.isLoggedIn, isTrue);
    expect(auth.isLoading, isFalse);

    await auth.logOut();
    await pumpEventQueue();
    expect(auth.isLoggedIn, isFalse);
  });

  test('without internet, login fails with a clear error', () async {
    service.error = const AppException(AppErrorType.noInternet);
    final result = await repository.logIn(email: 'a@b.com', password: 'x');
    expect(
      result,
      isA<Failure<void>>()
          .having((r) => r.error.type, 'type', AppErrorType.noInternet),
    );
  });

  test('redirect sends the user to the right page', () {
    String? to(bool isLoggedIn, String location) =>
        AuthRedirect.to(isLoggedIn: isLoggedIn, location: location);

    expect(to(false, AppRoutes.feature), AppRoutes.login);
    expect(to(false, AppRoutes.login), isNull);
    expect(to(true, AppRoutes.login), AppRoutes.start);
    expect(to(true, AppRoutes.feature), isNull);
  });

  test('a notification opens only known pages', () {
    expect(NotificationRoute.from(AppRoutes.feature), AppRoutes.feature);
    expect(NotificationRoute.from('/admin'), isNull);
    expect(NotificationRoute.from(null), isNull);
  });
}
