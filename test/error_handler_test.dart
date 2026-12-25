import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_feature_first_template/core/errors/app_error_handler.dart';
import 'package:flutter_feature_first_template/core/errors/app_exception.dart';
import 'package:flutter_feature_first_template/core/errors/firebase_auth_error.dart';
import 'package:flutter_feature_first_template/core/setup/app_firebase.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('crashes are sent to report', () {
    final oldFlutter = FlutterError.onError;
    final oldPlatform = PlatformDispatcher.instance.onError;
    addTearDown(() {
      FlutterError.onError = oldFlutter;
      PlatformDispatcher.instance.onError = oldPlatform;
    });

    final reported = <Object>[];
    AppErrorHandler.setup(report: (error, stack) => reported.add(error));

    FlutterError.onError!(const FlutterErrorDetails(exception: 'widget'));
    final handled =
        PlatformDispatcher.instance.onError!('other', StackTrace.empty);

    expect(handled, isTrue);
    expect(reported, ['widget', 'other']);
  });

  test('Firebase is off by default, and a crash report is safe', () async {
    await AppFirebase.setup();
    expect(
      () => AppFirebase.reportCrash('crash', StackTrace.empty),
      returnsNormally,
    );
  });

  testWidgets('AppErrorBox works without a MaterialApp', (tester) async {
    await tester.pumpWidget(const AppErrorBox());
    expect(tester.takeException(), isNull);
    expect(find.textContaining('Something went wrong'), findsOneWidget);
  });

  test('wrong password and unknown email give the same type', () {
    for (final code in ['wrong-password', 'user-not-found']) {
      final error = _authError(code);
      expect(FirebaseAuthError.from(error).type, AppErrorType.wrongLogin);
      expect(FirebaseAuthError.from(error).cause, error);
    }
  });

  test('a new Firebase code gives unknown', () {
    expect(
      FirebaseAuthError.from(_authError('new-code')).type,
      AppErrorType.unknown,
    );
  });
}

FirebaseAuthException _authError(String code) =>
    // ignore: invalid_use_of_protected_member
    FirebaseAuthException(code: code);
