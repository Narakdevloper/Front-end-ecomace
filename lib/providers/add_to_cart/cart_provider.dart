import 'package:dio/dio.dart';
import 'package:ecomace_app/core/network/api_client.dart';
import 'package:ecomace_app/models/cart_model.dart';
import 'package:ecomace_app/providers/auth/user_scoped_state.dart';
import 'package:flutter/foundation.dart';

class CartProvider extends ChangeNotifier with UserScopedState {
  CartProvider(this._api);

  // IMPORTANT: must be the SAME ApiClient instance AuthProvider uses,
  // because the login token lives inside it.
  final ApiClient _api;

  CartModel? _cart;
  bool _isLoading = false;
  String? _errorMessage;

  // product ids currently being added (disables that card's button)
  final Set<int> _addingProductIds = {};
  // cart item ids currently being updated / removed
  final Set<int> _busyItemIds = {};

  CartModel? get cart => _cart;
  List<CartItemModel> get items => _cart?.items ?? const [];
  int get itemCount => _cart?.itemsCount ?? 0;
  double get total => _cart?.total ?? 0;
  bool get isLoading => _isLoading;
  bool get isEmpty => items.isEmpty;
  String? get errorMessage => _errorMessage;

  bool isAdding(int productId) => _addingProductIds.contains(productId);
  bool isItemBusy(int itemId) => _busyItemIds.contains(itemId);

  void clearError() {
    _errorMessage = null;
  }

  // Wiped automatically on login / logout / account switch
  // (see UserScopedState).
  @override
  void resetUserData() {
    _cart = null;
    _isLoading = false;
    _errorMessage = null;
    _addingProductIds.clear();
    _busyItemIds.clear();
  }

  // After a login, load that user's cart (also covers auto-login).
  @override
  void onUserLoggedIn() => fetchCart();

  /// Manual reset (kept for existing callers).
  void clear() {
    resetUserData();
    notifyListeners();
  }

  String _messageFrom(Object e) {
    if (e is DioException) {
      final data = e.response?.data;
      if (data is Map) {
        final errors = data['errors'];
        if (errors is Map && errors.isNotEmpty) {
          final first = errors.values.first;
          if (first is List && first.isNotEmpty) return first.first.toString();
        }
        if (data['message'] != null) return data['message'].toString();
      }
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        return 'Cannot reach the server. Check your connection.';
      }
    }
    return 'Something went wrong';
  }

  // Every cart endpoint returns { status, message, cart: {...} }.
  void _applyResponse(dynamic data) {
    _cart = CartModel.fromJson(
      Map<String, dynamic>.from((data as Map)['cart'] as Map),
    );
  }

  Future<void> fetchCart() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await _api.dio.get('cart');
      _applyResponse(res.data);
    } catch (e) {
      _errorMessage = _messageFrom(e);
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> addToCart(int productId, {int quantity = 1}) async {
    _errorMessage = null;
    _addingProductIds.add(productId);
    notifyListeners();

    try {
      final res = await _api.dio.post(
        'cart/items',
        data: {'product_id': productId, 'quantity': quantity},
      );
      _applyResponse(res.data);
      _addingProductIds.remove(productId);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = _messageFrom(e);
      _addingProductIds.remove(productId);
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateQuantity(int itemId, int quantity) async {
    _errorMessage = null;
    _busyItemIds.add(itemId);
    notifyListeners();

    try {
      final res = await _api.dio.put(
        'cart/items/$itemId',
        data: {'quantity': quantity},
      );
      _applyResponse(res.data);
      _busyItemIds.remove(itemId);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = _messageFrom(e);
      _busyItemIds.remove(itemId);
      notifyListeners();
      return false;
    }
  }

  Future<bool> removeItem(int itemId) async {
    _errorMessage = null;
    _busyItemIds.add(itemId);
    notifyListeners();

    try {
      final res = await _api.dio.delete('cart/items/$itemId');
      _applyResponse(res.data);
      _busyItemIds.remove(itemId);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = _messageFrom(e);
      _busyItemIds.remove(itemId);
      notifyListeners();
      return false;
    }
  }

  Future<bool> clearCart() async {
    _errorMessage = null;
    _isLoading = true;
    notifyListeners();

    try {
      final res = await _api.dio.delete('cart');
      _applyResponse(res.data);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = _messageFrom(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}
