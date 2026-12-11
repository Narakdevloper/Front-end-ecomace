import 'package:ecomace_app/core/network/api_client.dart';
import 'package:ecomace_app/models/users_model.dart';
import 'package:ecomace_app/services/auth/auth_service.dart';
import 'package:ecomace_app/services/token_service.dart';
import 'package:flutter/widgets.dart';

enum AuthStatus { initial, loading, authenticated, unauthenticated, error }

class AuthProvider extends ChangeNotifier {
  final AuthService _authService;
  final ApiClient _apiClient;
  final TokenStorageService _tokenStorage = TokenStorageService();

  AuthProvider(this._apiClient) : _authService = AuthService(_apiClient) {
    // The server answered 401 to a request that carried our token
    // (expired / revoked) -> sign out locally.
    _apiClient.onUnauthorized = _handleUnauthorized;
  }

  AuthStatus _status = AuthStatus.initial;
  AuthStatus get status => _status;

  UserModel? _user;
  UserModel? get user => _user;

  String? _token;
  String? get token => _token;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Future<bool> login({required String email, required String password}) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _authService.login(email: email, password: password);
      _user = result.user;
      _token = result.token;

      if (_token != null) {
        _apiClient.setAuthToken(_token!);
        await _tokenStorage.saveToken(_token!);
      }

      _status = AuthStatus.authenticated;
      notifyListeners();
      return true;
    } on AuthException catch (e) {
      _errorMessage = e.message;
      _status = AuthStatus.error;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      await _authService.register(name: name, email: email, password: password);
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return true;
    } on AuthException catch (e) {
      _errorMessage = e.message;
      _status = AuthStatus.error;
      notifyListeners();
      return false;
    }
  }

  /// Always signs the user out locally, even when the server can't be
  /// reached (offline, expired token, 500...). Never throws.
  Future<void> logout() async {
    try {
      await _authService.logout();
    } on AuthException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      // Server unreachable or other error: still sign out on this device.
    } finally {
      await _clearSession();
    }
  }

  Future<void> tryAutoLogin() async {
    final savedToken = await _tokenStorage.getToken();
    if (savedToken != null) {
      _token = savedToken;
      _apiClient.setAuthToken(savedToken);
      _status = AuthStatus.authenticated;
    } else {
      _status = AuthStatus.unauthenticated;
    }
    notifyListeners();
  }

  // Called by ApiClient on a 401 for our current token.
  Future<void> _handleUnauthorized() async {
    if (_token == null) return; // already signed out
    await _clearSession();
  }

  // The ONE place that ends a session. Every ProxyProvider listens to
  // `token` and wipes its own data when it becomes null.
  Future<void> _clearSession() async {
    await _tokenStorage.deleteToken();
    _apiClient.clearAuthToken();
    _user = null;
    _token = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }
}
