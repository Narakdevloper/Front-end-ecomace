import 'package:ecomace_app/core/network/api_client.dart';
import 'package:ecomace_app/core/network/api_error.dart';
import 'package:ecomace_app/models/order_model.dart';
import 'package:ecomace_app/providers/auth/user_scoped_state.dart';
import 'package:flutter/foundation.dart';

class OrderProvider extends ChangeNotifier with UserScopedState {
  OrderProvider(this._api);

  // Must be the SAME ApiClient instance AuthProvider uses (it holds the token).
  final ApiClient _api;

  List<OrderModel> _orders = [];
  bool _isLoading = false;
  bool _isPlacing = false;
  bool _hasLoaded = false;
  String? _errorMessage;

  List<OrderModel> get orders => List.unmodifiable(_orders);
  bool get isLoading => _isLoading;
  bool get isPlacing => _isPlacing;
  bool get hasLoaded => _hasLoaded;
  String? get errorMessage => _errorMessage;

  void clearError() {
    _errorMessage = null;
  }

  // Wiped automatically on login / logout / account switch
  // (see UserScopedState). Orders load after sign-in for the header badge.
  @override
  void resetUserData() {
    _orders = [];
    _isLoading = false;
    _isPlacing = false;
    _hasLoaded = false;
    _errorMessage = null;
  }

  @override
  void onUserLoggedIn() {
    fetchOrders();
  }

  /// Manual reset (kept for existing callers).
  void clear() {
    resetUserData();
    notifyListeners();
  }

  Future<void> fetchOrders() async {
    if (_isLoading) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await _api.dio.get('orders');
      final list = (res.data as Map)['orders'] as List? ?? const [];
      _orders = list
          .map((e) => OrderModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (e) {
      _errorMessage = apiErrorMessage(e);
    }

    _hasLoaded = true;
    _isLoading = false;
    notifyListeners();
  }

  /// Turns the user's active cart into an order. Returns the order on
  /// success, or null (see [errorMessage]) when the server refuses —
  /// e.g. "Only 2 left of Fast Charger".
  Future<OrderModel?> placeOrder({
    required int addressId,
    String paymentMethod = 'cod',
    String? note,
  }) async {
    _isPlacing = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await _api.dio.post(
        'orders',
        data: {
          'address_id': addressId,
          'payment_method': paymentMethod,
          if (note != null && note.isNotEmpty) 'note': note,
        },
      );

      final order = OrderModel.fromJson(
        Map<String, dynamic>.from((res.data as Map)['order'] as Map),
      );
      _orders.insert(0, order);

      _isPlacing = false;
      notifyListeners();
      return order;
    } catch (e) {
      _errorMessage = apiErrorMessage(e);
      _isPlacing = false;
      notifyListeners();
      return null;
    }
  }
}
