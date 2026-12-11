import 'package:flutter/foundation.dart';

/// Use this on every provider that holds data belonging to the logged-in
/// user (profile, cart, orders, favorites ...).
///
///   class CartProvider extends ChangeNotifier with UserScopedState {
///     @override
///     void resetUserData() { ... empty everything ... }
///
///     @override
///     void onUserLoggedIn() => fetchCart();   // optional
///   }
///
/// and register it in main.dart like this:
///
///   ChangeNotifierProxyProvider<AuthProvider, CartProvider>(
///     create: (_) => CartProvider(apiClient),
///     update: (_, auth, cart) => cart!..onAuthChanged(auth.token),
///   ),
///
/// From then on the provider wipes itself on logout, token expiry and
/// account switch — no screen has to remember to call clear().
mixin UserScopedState on ChangeNotifier {
  String? _ownerToken;
  bool _disposed = false;

  /// Throw away everything this provider knows about the previous user.
  /// Do NOT call notifyListeners() here — the mixin does it.
  void resetUserData();

  /// Called after a user logged in (token appeared) and the old data was
  /// wiped. Override to load that user's data. Optional.
  void onUserLoggedIn() {}

  /// Called by ChangeNotifierProxyProvider whenever AuthProvider changes.
  void onAuthChanged(String? token) {
    if (token == _ownerToken) return; // same user — nothing to do
    _ownerToken = token;

    // ProxyProvider.update() runs while the widget tree is building, so
    // listeners must not be notified synchronously.
    Future.microtask(() {
      if (_disposed) return;
      resetUserData(); // always wipe the previous user's data first
      notifyListeners();
      if (token != null) onUserLoggedIn();
    });
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
