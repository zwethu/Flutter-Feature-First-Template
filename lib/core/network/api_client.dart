import 'package:dio/dio.dart';

import '../errors/app_exception.dart';

/// Makes all HTTP calls. Turns HTTP errors into [AppException].
class ApiClient {
  ApiClient({required String baseUrl, this.getToken, Dio? dio})
      : _dio = dio ?? Dio() {
    _dio.options
      ..baseUrl = baseUrl
      ..connectTimeout = const Duration(seconds: 15)
      ..receiveTimeout = const Duration(seconds: 15);
  }

  final Dio _dio;

  /// Returns the login token, or null when nobody is logged in.
  final Future<String?> Function()? getToken;

  Future<dynamic> get(String path, {Map<String, dynamic>? query}) =>
      _send('GET', path, query: query);

  Future<dynamic> post(String path, {Object? body}) =>
      _send('POST', path, body: body);

  Future<dynamic> put(String path, {Object? body}) =>
      _send('PUT', path, body: body);

  Future<dynamic> delete(String path) => _send('DELETE', path);

  Future<dynamic> _send(
    String method,
    String path, {
    Object? body,
    Map<String, dynamic>? query,
  }) async {
    final token = await getToken?.call();
    try {
      final response = await _dio.request<dynamic>(
        path,
        data: body,
        queryParameters: query,
        options: Options(
          method: method,
          headers: {if (token != null) 'Authorization': 'Bearer $token'},
        ),
      );
      return response.data;
    } on DioException catch (error) {
      throw AppException(_typeOf(error), error);
    }
  }

  static AppErrorType _typeOf(DioException error) {
    final code = error.response?.statusCode;
    if (code != null) {
      return switch (code) {
        400 || 422 => AppErrorType.badInput,
        401 => AppErrorType.notLoggedIn,
        403 => AppErrorType.noPermission,
        404 => AppErrorType.notFound,
        429 => AppErrorType.tooManyTries,
        >= 500 => AppErrorType.server,
        _ => AppErrorType.unknown,
      };
    }
    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.connectionError =>
        AppErrorType.noInternet,
      _ => AppErrorType.unknown,
    };
  }
}
