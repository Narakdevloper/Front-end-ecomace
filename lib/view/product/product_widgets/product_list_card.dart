import 'package:ecomace_app/providers/auth/auth_provider.dart';
import 'package:ecomace_app/providers/favorite_provider.dart';
import 'package:ecomace_app/view/add_to_cart/widgets/cart_action.dart';
import 'package:ecomace_app/core/theme/auth_theme.dart';
import 'package:ecomace_app/view/auth_screen/login_screen.dart';
import 'package:ecomace_app/core/navigation/page_transitions.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:ecomace_app/models/product_model.dart';

/// Horizontal list-style card ‑ ប្រើសម្រាប់ Wishlist/Favorite, Search results
/// (រូបខាងឆ្វេង + ព័ត៌មានខាងស្តាំ)
class ProductListCard extends StatefulWidget {
  const ProductListCard({
    super.key,
    required this.product,
    this.heroPrefix = '',
    this.onAdd,
    this.onTap,
  });

  final ProductModel product;
  final String heroPrefix;
  final VoidCallback? onAdd;
  final VoidCallback? onTap;

  String get heroTag => 'product-image-$heroPrefix${product.id}';

  @override
  State<ProductListCard> createState() => _ProductListCardState();
}

class _ProductListCardState extends State<ProductListCard> {
  bool _pressed = false;

  void _handleShopTap() {
    final onAdd = widget.onAdd;
    if (onAdd != null) {
      onAdd();
      return;
    }

    addProductToCart(context, widget.product);
  }

  Future<void> _handleFavoriteTap(BuildContext context) async {
    final isLoggedIn = context.read<AuthProvider>().token != null;

    if (!isLoggedIn) {
      Navigator.of(context).push(slideTo(const LoginScreen()));
      return;
    }

    final favorites = context.read<FavoriteProvider>();
    final messenger = ScaffoldMessenger.of(context);

    final ok = await favorites.toggle(
      widget.product.id,
      product: widget.product,
    );

    if (!ok && context.mounted) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(favorites.errorMessage ?? 'Something went wrong'),
          backgroundColor: Colors.red.shade600,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
      favorites.clearError();
    }
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final isFavorite = context.watch<FavoriteProvider>().isFavorite(product.id);
    final isOutOfStock = product.stock <= 0;

    final imageContent = product.image == null
        ? Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AuthTheme.fieldFill,
                  AuthTheme.accent.withValues(alpha: 0.08),
                ],
              ),
            ),
            child: Center(
              child: Icon(
                Iconsax.gallery,
                color: AuthTheme.accent.withValues(alpha: 0.3),
                size: 30,
              ),
            ),
          )
        : CachedNetworkImage(
            imageUrl: product.image!,
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
            fadeInDuration: const Duration(milliseconds: 250),
            placeholder: (context, url) =>
                Container(color: AuthTheme.fieldFill),
            errorWidget: (context, url, error) => Container(
              color: AuthTheme.fieldFill,
              child: Center(
                child: Icon(
                  Iconsax.gallery_slash,
                  color: AuthTheme.accent.withValues(alpha: 0.3),
                  size: 30,
                ),
              ),
            ),
          );

    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.98 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AuthTheme.cardWhite,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: AuthTheme.accent.withValues(
                  alpha: _pressed ? 0.04 : 0.08,
                ),
                blurRadius: _pressed ? 8 : 16,
                offset: Offset(0, _pressed ? 2 : 6),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ✅ រូបភាព ខាងឆ្វេង
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: SizedBox(
                  width: 96,
                  height: 110,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      product.id == 0
                          ? imageContent
                          : Hero(tag: widget.heroTag, child: imageContent),
                      if (isOutOfStock)
                        Positioned.fill(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.35),
                            ),
                            child: const Center(
                              child: Text(
                                'Out of\nstock',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  height: 1.2,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // ✅ ព័ត៌មាន ខាងស្តាំ — height កំណត់ 110 ដូចរូបភាព ដើម្បីជៀសវាង
              // "RenderFlex unbounded height" error
              Expanded(
                child: SizedBox(
                  height: 110,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // ក្រុមខាងលើ: ឈ្មោះ + description + stock badge
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            product.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AuthTheme.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            product.description?.isNotEmpty == true
                                ? product.description!
                                : 'No description',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              color: AuthTheme.textMuted,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: isOutOfStock
                                  ? AuthTheme.fieldFill
                                  : AuthTheme.accentLight.withValues(
                                      alpha: 0.15,
                                    ),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              isOutOfStock ? 'Out of stock' : 'In stock',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: isOutOfStock
                                    ? AuthTheme.textMuted
                                    : AuthTheme.accent,
                              ),
                            ),
                          ),
                        ],
                      ),

                      // ក្រុមខាងក្រោម: តម្លៃ + Shop button + Heart
                      Row(
                        children: [
                          Text(
                            '\$${product.price.toStringAsFixed(2)}',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: AuthTheme.textPrimary,
                            ),
                          ),
                          const Spacer(),

                          // Shop / Add button (pill)
                          GestureDetector(
                            onTap: isOutOfStock ? null : _handleShopTap,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                gradient: isOutOfStock
                                    ? null
                                    : LinearGradient(
                                        colors: [
                                          AuthTheme.accent,
                                          AuthTheme.accentLight,
                                        ],
                                      ),
                                color: isOutOfStock
                                    ? AuthTheme.fieldFill
                                    : null,
                                borderRadius: BorderRadius.circular(30),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Iconsax.shopping_bag,
                                    size: 13,
                                    color: isOutOfStock
                                        ? AuthTheme.textMuted
                                        : Colors.white,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    'Shop',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: isOutOfStock
                                          ? AuthTheme.textMuted
                                          : Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),

                          // Heart button (circle)
                          GestureDetector(
                            onTap: () => _handleFavoriteTap(context),
                            child: Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: AuthTheme.fieldFill,
                                shape: BoxShape.circle,
                              ),
                              child: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 200),
                                transitionBuilder: (child, anim) =>
                                    ScaleTransition(scale: anim, child: child),
                                child: Icon(
                                  isFavorite ? Icons.favorite : Iconsax.heart,
                                  key: ValueKey(isFavorite),
                                  size: 14,
                                  color: isFavorite
                                      ? AuthTheme.accent
                                      : AuthTheme.textMuted,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
