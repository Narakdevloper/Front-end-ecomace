import 'package:ecomace_app/models/product_model.dart';
import 'package:ecomace_app/providers/add_to_cart/cart_provider.dart';
import 'package:ecomace_app/providers/auth/auth_provider.dart';
import 'package:ecomace_app/core/navigation/page_transitions.dart';
import 'package:ecomace_app/core/theme/auth_theme.dart';
import 'package:ecomace_app/view/auth_screen/login_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Shared action and snackbar helpers for cart screens and product cards.
void showCartSnack(
  BuildContext context,
  String message, {
  bool error = false,
  SnackBarAction? action,
}) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: Text(message),
      behavior: SnackBarBehavior.floating,
      backgroundColor: error ? Colors.red.shade600 : AuthTheme.accent,
      action: action,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}

/// Adds [product] to the cart.
/// - not logged in  -> opens the login screen, returns false
/// - success        -> shows a snackbar, returns true
/// - failure        -> shows the server's message (e.g. "Only 3 left in stock")
///
/// Use it from every "Add to Cart" button so they all behave the same:
///   addProductToCart(context, product);
///   addProductToCart(context, product, quantity: 2);
Future<bool> addProductToCart(
  BuildContext context,
  ProductModel product, {
  int quantity = 1,
}) async {
  // skeleton/placeholder products have id 0 — ignore them
  if (product.id == 0) return false;

  final isLoggedIn = context.read<AuthProvider>().token != null;
  if (!isLoggedIn) {
    Navigator.of(context).push(slideTo(const LoginScreen()));
    return false;
  }

  final cart = context.read<CartProvider>();
  final ok = await cart.addToCart(product.id, quantity: quantity);

  if (!context.mounted) return ok;

  if (ok) {
    showCartSnack(context, '${product.name} added to cart');
  } else {
    showCartSnack(
      context,
      cart.errorMessage ?? 'Could not add to cart',
      error: true,
    );
    cart.clearError();
  }
  return ok;
}
