import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class ApiClient {
  static String get baseUrl => defaultTargetPlatform == TargetPlatform.android
      ? 'http://10.0.2.2:8000/api/'
      : 'http://127.0.0.1:8000/api/';

  final Dio dio;
  String? _token;

  String? get token => _token;

  /// Set by AuthProvider. Called when the server answers 401 to a request
  /// that carried OUR CURRENT token (expired / revoked) so the app can sign
  /// the user out instead of failing silently on every screen.
  VoidCallback? onUnauthorized;

  ApiClient()
    : dio = Dio(
        BaseOptions(
          baseUrl: baseUrl,
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 15),
          headers: {'Accept': 'application/json'},
        ),
      ) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final t = _token;
          if (t != null && t.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $t';
          } else {
            options.headers.remove('Authorization');
          }
          return handler.next(options);
        },
        onError: (error, handler) {
          debugPrint(
            '[ApiClient] ${error.requestOptions.method} '
            '${error.requestOptions.path} -> '
            '${error.response?.statusCode} ${error.response?.data}',
          );

          if (error.response?.statusCode == 401 && _shouldSignOut(error)) {
            onUnauthorized?.call();
          }

          return handler.next(error);
        },
      ),
    );
  }

  // Only react to a 401 when:
  //  - it is NOT a login/register/logout call (a wrong password is also a
  //    401 and must just show "incorrect password"), and
  //  - the request carried the token we are using RIGHT NOW. A late 401 from
  //    the previous user's request must not sign the new user out.
  bool _shouldSignOut(DioException error) {
    final path = error.requestOptions.path;
    final isAuthCall =
        path.contains('login') ||
        path.contains('register') ||
        path.contains('logout');
    if (isAuthCall) return false;

    final current = _token;
    if (current == null || current.isEmpty) return false;

    final sent = error.requestOptions.headers['Authorization'];
    return sent == 'Bearer $current';
  }

  void setAuthToken(String token) {
    _token = token;
  }

  void clearAuthToken() {
    _token = null;
    dio.options.headers.remove('Authorization');
  }
}
