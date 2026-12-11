import 'package:ecomace_app/core/network/api_client.dart';
import 'package:ecomace_app/models/product_model.dart';
import 'package:ecomace_app/providers/auth/user_scoped_state.dart';
import 'package:ecomace_app/services/favorite_service.dart';
import 'package:flutter/foundation.dart';

class FavoriteProvider extends ChangeNotifier with UserScopedState {
  FavoriteProvider(ApiClient apiClient)
    : _favoriteService = FavoriteService(apiClient);

  final FavoriteService _favoriteService;

  final Set<int> _favoriteIds = {};
  final List<ProductModel> _favorites = [];

  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  Set<int> get favoriteIds => Set.unmodifiable(_favoriteIds);
  List<ProductModel> get favorites => List.unmodifiable(_favorites);

  bool isFavorite(int productId) => _favoriteIds.contains(productId);

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// សម្អាត favorites និងស្ថានភាពពាក់ព័ន្ធ ពេល logout ឬប្តូរ user។
  @override
  void resetUserData() {
    _favoriteIds.clear();
    _favorites.clear();
    _isLoading = false;
    _errorMessage = null;
    // កុំហៅ notifyListeners() នៅទីនេះ។
  }

  /// ទាញ favorites របស់ user ថ្មីក្រោយ login។
  @override
  void onUserLoggedIn() {
    fetchFavorites();
  }

  Future<void> fetchFavorites() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _favoriteService.getFavorites();

      _favoriteIds
        ..clear()
        ..addAll(result.map((product) => product.id));

      _favorites
        ..clear()
        ..addAll(result);
    } on FavoriteException catch (e) {
      _errorMessage = e.message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// អាចផ្ញើ [product] ដើម្បីបង្ហាញវាក្នុងបញ្ជីភ្លាមៗ។
  Future<bool> toggle(int productId, {ProductModel? product}) async {
    final wasFavorite = _favoriteIds.contains(productId);

    // ធ្វើបច្ចុប្បន្នភាពភ្លាមៗ មុន server ឆ្លើយតប។
    if (wasFavorite) {
      _favoriteIds.remove(productId);
      _favorites.removeWhere((item) => item.id == productId);
    } else {
      _favoriteIds.add(productId);
      if (product != null) _favorites.add(product);
    }

    _errorMessage = null;
    notifyListeners();

    try {
      final isFavoriteNow = await _favoriteService.toggle(productId);

      if (isFavoriteNow) {
        _favoriteIds.add(productId);
        if (product != null &&
            !_favorites.any((item) => item.id == productId)) {
          _favorites.add(product);
        }
      } else {
        _favoriteIds.remove(productId);
        _favorites.removeWhere((item) => item.id == productId);
      }

      notifyListeners();
      return true;
    } on FavoriteException catch (e) {
      // ត្រឡប់ទៅស្ថានភាពមុន បើ server បរាជ័យ។
      if (wasFavorite) {
        _favoriteIds.add(productId);
        if (product != null &&
            !_favorites.any((item) => item.id == productId)) {
          _favorites.add(product);
        }
      } else {
        _favoriteIds.remove(productId);
        _favorites.removeWhere((item) => item.id == productId);
      }

      _errorMessage = e.message;
      notifyListeners();
      return false;
    }
  }
}
