import 'package:flutter/material.dart';
import 'package:flutter_feature_first_template/core/errors/app_exception.dart';
import 'package:flutter_feature_first_template/core/errors/result.dart';
import 'package:flutter_feature_first_template/core/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('run returns Success', () async {
    final result = await Result.run(() async => 1);
    expect(result, isA<Success<int>>().having((r) => r.data, 'data', 1));
  });

  test('run keeps the AppException type', () async {
    final result = await Result.run<int>(
      () async => throw const AppException(AppErrorType.noInternet),
    );
    expect(
      result,
      isA<Failure<int>>()
          .having((r) => r.error.type, 'type', AppErrorType.noInternet),
    );
  });

  test('run turns other exceptions into unknown', () async {
    final result =
        await Result.run<int>(() async => throw const FormatException());
    expect(
      result,
      isA<Failure<int>>()
          .having((r) => r.error.type, 'type', AppErrorType.unknown),
    );
  });

  testWidgets('every error type has a text for the user', (tester) async {
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (c) {
            context = c;
            return const SizedBox();
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    for (final type in AppErrorType.values) {
      expect(AppException(type).message(context), isNotEmpty);
    }
    expect(
      const AppException(AppErrorType.noInternet).message(context),
      'No internet. Please try again.',
    );
  });
}
