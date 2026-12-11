import 'package:dio/dio.dart';
import 'package:ecomace_app/core/network/api_client.dart';
import 'package:ecomace_app/models/response_model.dart';

class AuthService {
  final ApiClient _apiClient;
  AuthService(this._apiClient);

  Future<AuthResponseModel> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _apiClient.dio.post(
        'login',
        data: {'email': email, 'password': password},
      );

      final data = response.data;
      if (data is! Map<String, dynamic>) {
        throw const AuthException('Unexpected response format from server');
      }

      final authResponse = AuthResponseModel.fromJson(data);

      if (authResponse.token != null) {
        _apiClient.setAuthToken(authResponse.token!);
      }

      return authResponse;
    } on DioException catch (e) {
      throw AuthException(_extractErrorMessage(e, 'Failed to login'));
    }
  }

  Future<AuthResponseModel> register({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      final response = await _apiClient.dio.post(
        'register',
        data: {
          'name': name,
          'email': email,
          'password': password,
          'password_confirmation': password,
        },
      );

      final data = response.data;
      if (data is! Map<String, dynamic>) {
        throw const AuthException('Unexpected response format from server');
      }

      final authResponse = AuthResponseModel.fromJson(data);

      if (authResponse.token != null) {
        _apiClient.setAuthToken(authResponse.token!);
      }

      return authResponse;
    } on DioException catch (e) {
      throw AuthException(_extractErrorMessage(e, 'Failed to register'));
    }
  }

  Future<void> logout() async {
    try {
      await _apiClient.dio.post('logout');
    } on DioException catch (e) {
      throw AuthException(_extractErrorMessage(e, 'Failed to logout'));
    } finally {
      _apiClient.clearAuthToken();
    }
  }

  String _extractErrorMessage(DioException e, String fallback) {
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout) {
      return 'Connection timeout. Please check your internet and try again.';
    }
    if (e.type == DioExceptionType.connectionError) {
      return 'Cannot connect to server. Please check your internet connection.';
    }
    final data = e.response?.data;
    if (data is Map<String, dynamic> && data['message'] is String) {
      return data['message'] as String;
    }

    return e.message ?? fallback;
  }
}

class AuthException implements Exception {
  final String message;
  const AuthException(this.message);

  @override
  String toString() => message;
}
