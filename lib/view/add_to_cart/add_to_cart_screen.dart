import 'package:cached_network_image/cached_network_image.dart';
import 'package:ecomace_app/view/add_to_cart/checkout_screen.dart';
import 'package:ecomace_app/models/cart_model.dart';
import 'package:ecomace_app/providers/add_to_cart/cart_provider.dart';
import 'package:ecomace_app/providers/auth/auth_provider.dart';
import 'package:ecomace_app/core/navigation/page_transitions.dart';
import 'package:ecomace_app/view/add_to_cart/widgets/cart_action.dart';
import 'package:ecomace_app/core/theme/auth_theme.dart';
import 'package:ecomace_app/view/auth_screen/login_screen.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key, this.showBack = false});

  /// true when opened as a normal page (e.g. from "Buy Now") so a back
  /// button is shown; false when it is the bottom-nav tab.
  final bool showBack;

  String _money(double v) => '\$${v.toStringAsFixed(2)}';

  // ───────────── actions ─────────────

  Future<void> _changeQuantity(
    BuildContext context,
    CartItemModel item,
    int newQuantity,
  ) async {
    final cart = context.read<CartProvider>();
    final ok = await cart.updateQuantity(item.id, newQuantity);
    if (!context.mounted) return;
    if (!ok) {
      showCartSnack(
        context,
        cart.errorMessage ?? 'Could not update quantity',
        error: true,
      );
      cart.clearError();
    }
  }

  Future<void> _remove(BuildContext context, CartItemModel item) async {
    final cart = context.read<CartProvider>();
    final ok = await cart.removeItem(item.id);
    if (!context.mounted) return;

    if (ok) {
      showCartSnack(
        context,
        '${item.product.name} removed',
        action: SnackBarAction(
          label: 'Undo',
          textColor: Colors.white,
          onPressed: () =>
              cart.addToCart(item.product.id, quantity: item.quantity),
        ),
      );
    } else {
      showCartSnack(
        context,
        cart.errorMessage ?? 'Could not remove item',
        error: true,
      );
      cart.clearError();
    }
  }

  Future<void> _confirmClear(BuildContext context) async {
    final cart = context.read<CartProvider>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          'Clear cart?',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
        ),
        content: Text(
          'All items will be removed from your cart.',
          style: GoogleFonts.poppins(fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Clear', style: TextStyle(color: Colors.red.shade600)),
          ),
        ],
      ),
    );

    if (ok != true) return;
    final cleared = await cart.clearCart();
    if (!context.mounted) return;
    if (!cleared) {
      showCartSnack(
        context,
        cart.errorMessage ?? 'Could not clear cart',
        error: true,
      );
      cart.clearError();
    }
  }

  // ───────────── build ─────────────

  @override
  Widget build(BuildContext context) {
    AuthTheme.bindTo(context);
    final isLoggedIn = context.watch<AuthProvider>().token != null;
    final cart = context.watch<CartProvider>();

    return Scaffold(
      backgroundColor: AuthTheme.scaffoldTint,
      body: SafeArea(
        child: !isLoggedIn ? _guestView(context) : _content(context, cart),
      ),
    );
  }

  Widget _content(BuildContext context, CartProvider cart) {
    Widget body;

    if (cart.isLoading && cart.cart == null) {
      body = Center(child: CircularProgressIndicator(color: AuthTheme.accent));
    } else if (cart.cart == null && cart.errorMessage != null) {
      body = _errorView(context, cart.errorMessage!);
    } else if (cart.isEmpty) {
      body = _emptyView();
    } else {
      body = Column(
        children: [
          Expanded(
            child: RefreshIndicator(
              color: AuthTheme.accent,
              onRefresh: () => context.read<CartProvider>().fetchCart(),
              child: ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                itemCount: cart.items.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, i) =>
                    _itemCard(context, cart, cart.items[i]),
              ),
            ),
          ),
          _summary(context, cart),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 8, 12),
          child: Row(
            children: [
              if (showBack)
                IconButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: Icon(
                    Iconsax.arrow_left_2,
                    color: AuthTheme.textPrimary,
                  ),
                ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'My cart',
                      style: GoogleFonts.poppins(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AuthTheme.textPrimary,
                      ),
                    ),
                    if (!cart.isEmpty)
                      Text(
                        '${cart.itemCount} ${cart.itemCount == 1 ? 'item' : 'items'}',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: AuthTheme.textMuted,
                        ),
                      ),
                  ],
                ),
              ),
              if (!cart.isEmpty)
                TextButton(
                  onPressed: () => _confirmClear(context),
                  child: Text(
                    'Clear',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.red.shade500,
                    ),
                  ),
                ),
            ],
          ),
        ),
        Expanded(child: body),
      ],
    );
  }

  // ───────────── item card ─────────────

  Widget _itemCard(
    BuildContext context,
    CartProvider cart,
    CartItemModel item,
  ) {
    final busy = cart.isItemBusy(item.id);

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 150),
      opacity: busy ? 0.55 : 1,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AuthTheme.cardWhite,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AuthTheme.borderColor),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: SizedBox(
                width: 84,
                height: 84,
                child: item.product.image == null
                    ? Container(
                        color: AuthTheme.fieldFill,
                        child: Icon(
                          Iconsax.gallery,
                          color: AuthTheme.accent.withValues(alpha: 0.3),
                        ),
                      )
                    : CachedNetworkImage(
                        imageUrl: item.product.image!,
                        fit: BoxFit.cover,
                        placeholder: (_, __) =>
                            Container(color: AuthTheme.fieldFill),
                        errorWidget: (_, __, ___) => Container(
                          color: AuthTheme.fieldFill,
                          child: Icon(
                            Iconsax.gallery_slash,
                            color: AuthTheme.accent.withValues(alpha: 0.3),
                          ),
                        ),
                      ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          item.product.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AuthTheme.textPrimary,
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: busy ? null : () => _remove(context, item),
                        borderRadius: BorderRadius.circular(20),
                        child: Padding(
                          padding: const EdgeInsets.all(4),
                          child: Icon(
                            Iconsax.trash,
                            size: 18,
                            color: Colors.red.shade400,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${_money(item.price)} each',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: AuthTheme.textMuted,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _stepper(context, item, busy),
                      Text(
                        _money(item.lineTotal),
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AuthTheme.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stepper(BuildContext context, CartItemModel item, bool busy) {
    final canMinus = !busy && item.quantity > 1;
    final canPlus = !busy && item.quantity < item.product.stock;

    Widget button(IconData icon, bool enabled, VoidCallback onTap) {
      return InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Icon(
            icon,
            size: 16,
            color: enabled
                ? AuthTheme.accent
                : AuthTheme.textMuted.withValues(alpha: 0.4),
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: AuthTheme.fieldFill,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          button(
            Icons.remove_rounded,
            canMinus,
            () => _changeQuantity(context, item, item.quantity - 1),
          ),
          SizedBox(
            width: 26,
            child: Text(
              '${item.quantity}',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AuthTheme.textPrimary,
              ),
            ),
          ),
          button(
            Icons.add_rounded,
            canPlus,
            () => _changeQuantity(context, item, item.quantity + 1),
          ),
        ],
      ),
    );
  }

  // ───────────── summary ─────────────

  Widget _summary(BuildContext context, CartProvider cart) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      decoration: BoxDecoration(
        color: AuthTheme.cardWhite,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: AuthTheme.accent.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AuthTheme.textMuted,
                ),
              ),
              Text(
                _money(cart.total),
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AuthTheme.accent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: () =>
                  Navigator.of(context).push(slideTo(const CheckoutScreen())),
              style: ElevatedButton.styleFrom(
                backgroundColor: AuthTheme.accent,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                'Checkout',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ───────────── other states ─────────────

  Widget _emptyView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                color: AuthTheme.accent.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Iconsax.shopping_cart,
                size: 36,
                color: AuthTheme.accent,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Your cart is empty',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AuthTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Browse products and tap “Add to Cart”.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: AuthTheme.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _errorView(BuildContext context, String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off_rounded, size: 40, color: AuthTheme.textMuted),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: AuthTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => context.read<CartProvider>().fetchCart(),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _guestView(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                color: AuthTheme.accent.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Iconsax.shopping_cart,
                size: 36,
                color: AuthTheme.accent,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Sign in to see your cart',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AuthTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Your cart is saved to your account.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: AuthTheme.textMuted,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                onPressed: () =>
                    Navigator.of(context).push(slideTo(const LoginScreen())),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AuthTheme.accent,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  'Sign in',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
