import 'package:ecomace_app/providers/add_to_cart/cart_provider.dart';
import 'package:ecomace_app/providers/auth/auth_provider.dart';
import 'package:ecomace_app/providers/favorite_provider.dart';
import 'package:ecomace_app/providers/review_provider.dart';
import 'package:ecomace_app/view/add_to_cart/widgets/cart_action.dart';
import 'package:ecomace_app/core/theme/auth_theme.dart';
import 'package:ecomace_app/view/auth_screen/login_screen.dart';
import 'package:ecomace_app/core/navigation/page_transitions.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:ecomace_app/models/product_model.dart';

class ProductCard extends StatefulWidget {
  const ProductCard({
    super.key,
    required this.product,
    this.heroPrefix = '',
    this.onAdd,
    this.onTap,
  });

  final ProductModel product;
  final String heroPrefix;

  /// Optional override. When null (the normal case) the button adds the
  /// product to the cart by itself — no parent needs to pass anything.
  final VoidCallback? onAdd;
  final VoidCallback? onTap;

  String get heroTag => 'product-image-$heroPrefix${product.id}';

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || widget.product.id == 0) return;
      final reviewProvider = context.read<ReviewProvider>();
      if (!reviewProvider.hasFetchedFor(widget.product.id) &&
          !reviewProvider.isLoadingFor(widget.product.id)) {
        reviewProvider.fetchReviews(widget.product.id);
      }
    });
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

  // Rating row — 3 states: loading skeleton / no rating / stars.
  // Unchanged logic — only reads from ReviewProvider, no fake data.
  Widget _ratingRow() {
    final isLoading = context.select<ReviewProvider, bool>(
      (p) => p.isLoadingFor(widget.product.id),
    );
    final hasFetched = context.select<ReviewProvider, bool>(
      (p) => p.hasFetchedFor(widget.product.id),
    );
    final avg = context.select<ReviewProvider, double>(
      (p) => p.averageRatingFor(widget.product.id),
    );
    final count = context.select<ReviewProvider, int>(
      (p) => p.reviewsCountFor(widget.product.id),
    );

    if (isLoading || !hasFetched) {
      return Container(
        width: 64,
        height: 11,
        decoration: BoxDecoration(
          color: AuthTheme.fieldFill,
          borderRadius: BorderRadius.circular(4),
        ),
      );
    }

    if (count == 0) {
      return Text(
        'No ratings',
        style: GoogleFonts.poppins(fontSize: 10, color: AuthTheme.textMuted),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.star_rounded, size: 13, color: Color(0xFFFFB800)),
        const SizedBox(width: 3),
        Text(
          avg.toStringAsFixed(1),
          style: GoogleFonts.poppins(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: AuthTheme.textPrimary,
          ),
        ),
        const SizedBox(width: 3),
        Text(
          '($count)',
          style: GoogleFonts.poppins(fontSize: 10, color: AuthTheme.textMuted),
        ),
      ],
    );
  }

  // "Add to Cart" — solid accent, spinner while the request is running,
  // grey only when the product is really out of stock.
  Widget _addToCartButton(bool isOutOfStock, bool isAdding) {
    return SizedBox(
      width: double.infinity,
      height: 32,
      child: ElevatedButton(
        onPressed: (isOutOfStock || isAdding)
            ? null
            : (widget.onAdd ??
                  () {
                    addProductToCart(context, widget.product);
                  }),
        style: ElevatedButton.styleFrom(
          backgroundColor: AuthTheme.accent,
          foregroundColor: Colors.white,
          // While adding, onPressed is null — keep the accent colour so the
          // button doesn't flash grey.
          disabledBackgroundColor: isOutOfStock
              ? AuthTheme.fieldFill
              : AuthTheme.accent,
          disabledForegroundColor: isOutOfStock
              ? AuthTheme.textMuted
              : Colors.white,
          elevation: 0,
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: isAdding
            ? const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Iconsax.shopping_cart,
                    size: 13,
                    color: isOutOfStock ? AuthTheme.textMuted : Colors.white,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    isOutOfStock ? 'Sold out' : 'Add to Cart',
                    style: AuthTheme.buttonText.copyWith(
                      fontSize: 11,
                      color: isOutOfStock ? AuthTheme.textMuted : Colors.white,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final isFavorite = context.watch<FavoriteProvider>().isFavorite(product.id);
    final isAdding = context.select<CartProvider, bool>(
      (p) => p.isAdding(product.id),
    );
    final isOutOfStock = product.stock <= 0;

    // Image widget's width/height = double.infinity, matched to
    // StackFit.expand below, so the image is EXACTLY the size of the
    // image container — no inner padding, no smaller box inside it.
    final imageContent = product.image == null
        ? Container(
            color: AuthTheme.fieldFill,
            child: Center(
              child: Icon(
                Iconsax.gallery,
                color: AuthTheme.accent.withValues(alpha: 0.25),
                size: 34,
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
                  color: AuthTheme.accent.withValues(alpha: 0.25),
                  size: 34,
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
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: Container(
          // Outer card — no fixed height, fills whatever the parent
          // (GridView cell) gives it.
          decoration: BoxDecoration(
            color: AuthTheme.cardWhite,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AuthTheme.borderColor, width: 1),
            boxShadow: [
              BoxShadow(
                color: AuthTheme.accent.withValues(
                  alpha: _pressed ? 0.04 : 0.07,
                ),
                blurRadius: _pressed ? 8 : 18,
                offset: Offset(0, _pressed ? 2 : 6),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      width: double.infinity,
                      color: AuthTheme.fieldFill,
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
                                  color: Colors.black.withValues(alpha: 0.30),
                                ),
                              ),
                            ),
                          if (isOutOfStock)
                            Positioned(
                              left: 8,
                              top: 8,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.6),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  'Out of stock',
                                  style: GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          Positioned(
                            top: 8,
                            right: 8,
                            child: GestureDetector(
                              onTap: () => _handleFavoriteTap(context),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                width: 30,
                                height: 30,
                                decoration: BoxDecoration(
                                  color: AuthTheme.cardWhite,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.12,
                                      ),
                                      blurRadius: 6,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 200),
                                  transitionBuilder: (child, anim) =>
                                      ScaleTransition(
                                        scale: anim,
                                        child: child,
                                      ),
                                  child: Icon(
                                    isFavorite ? Icons.favorite : Iconsax.heart,
                                    key: ValueKey(isFavorite),
                                    size: 14,
                                    color: isFavorite
                                        ? AuthTheme.accent
                                        : AuthTheme.textPrimary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AuthTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                _ratingRow(),
                const SizedBox(height: 6),
                Text(
                  '\$${product.price.toStringAsFixed(2)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AuthTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                _addToCartButton(isOutOfStock, isAdding),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
