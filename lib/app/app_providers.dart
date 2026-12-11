import 'package:ecomace_app/core/network/api_client.dart';
import 'package:ecomace_app/providers/add_to_cart/cart_provider.dart';
import 'package:ecomace_app/providers/add_to_cart/order_provider.dart';
import 'package:ecomace_app/providers/auth/auth_provider.dart';
import 'package:ecomace_app/providers/auth/profile_provider.dart';
import 'package:ecomace_app/providers/favorite_provider.dart';
import 'package:ecomace_app/providers/products/product_provider.dart';
import 'package:ecomace_app/providers/promotion_provider.dart';
import 'package:ecomace_app/providers/review_provider.dart';
import 'package:ecomace_app/providers/theme_provider.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

Widget withAppProviders({required ApiClient apiClient, required Widget child}) {
  return MultiProvider(
    providers: [
      Provider<ApiClient>.value(value: apiClient),
      ChangeNotifierProvider(create: (_) => ThemeProvider()..load()),
      ChangeNotifierProvider(create: (_) => AuthProvider(apiClient)),
      ChangeNotifierProvider(create: (_) => ProductProvider(apiClient)),
      ChangeNotifierProvider(create: (_) => PromotionProvider(apiClient)),
      ChangeNotifierProxyProvider<AuthProvider, FavoriteProvider>(
        create: (_) => FavoriteProvider(apiClient),
        update: (_, auth, favorites) => favorites!..onAuthChanged(auth.token),
      ),
      ChangeNotifierProxyProvider<AuthProvider, CartProvider>(
        create: (_) => CartProvider(apiClient),
        update: (_, auth, cart) => cart!..onAuthChanged(auth.token),
      ),
      ChangeNotifierProxyProvider<AuthProvider, OrderProvider>(
        create: (_) => OrderProvider(apiClient),
        update: (_, auth, orders) => orders!..onAuthChanged(auth.token),
      ),
      ChangeNotifierProvider(create: (_) => ReviewProvider(apiClient)),
      ChangeNotifierProxyProvider<AuthProvider, ProfileProvider>(
        create: (_) => ProfileProvider(apiClient),
        update: (_, auth, profile) => profile!..onAuthChanged(auth.token),
      ),
    ],
    child: child,
  );
}
