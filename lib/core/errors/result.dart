import 'dart:developer';

import 'app_exception.dart';

/// Success or failure. Repositories return this and never throw.
sealed class Result<T> {
  const Result();

  /// Runs a service call and turns an exception into a [Failure].
  static Future<Result<T>> run<T>(Future<T> Function() call) async {
    try {
      return Success(await call());
    } on AppException catch (error, stack) {
      log('Service failed', error: error, stackTrace: stack);
      return Failure(error);
    } on Exception catch (error, stack) {
      log('Unknown error', error: error, stackTrace: stack);
      return Failure(AppException(AppErrorType.unknown, error));
    }
  }
}

final class Success<T> extends Result<T> {
  const Success(this.data);
  final T data;
}

final class Failure<T> extends Result<T> {
  const Failure(this.error);
  final AppException error;
}
