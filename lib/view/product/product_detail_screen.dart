import 'package:ecomace_app/core/navigation/page_transitions.dart';
import 'package:ecomace_app/core/theme/auth_theme.dart';
import 'package:ecomace_app/providers/favorite_provider.dart';
import 'package:ecomace_app/providers/review_provider.dart';
import 'package:ecomace_app/view/add_to_cart/add_to_cart_screen.dart';
import 'package:ecomace_app/view/add_to_cart/widgets/cart_action.dart';
import 'package:ecomace_app/view/auth_screen/login_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:ecomace_app/models/product_model.dart';
import 'package:ecomace_app/models/review_model.dart';
import 'package:ecomace_app/providers/auth/auth_provider.dart';
import 'package:ecomace_app/providers/add_to_cart/cart_provider.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({
    super.key,
    required this.product,
    this.heroPrefix = '',
  });

  final ProductModel product;

  /// ត្រូវតែដូច heroPrefix របស់ ProductCard ដែលចុចមក
  final String heroPrefix;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _quantity = 1;
  final _reviewsSectionKey = GlobalKey();

  String get _heroTag =>
      'product-image-${widget.heroPrefix}${widget.product.id}';

  @override
  void initState() {
    super.initState();
    // ✅ ទាញ reviews ភ្លាមៗពេលចូលទំព័រ - guard មិនឲ្យ fetch ដដែលៗ
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final reviewProvider = context.read<ReviewProvider>();
      if (!reviewProvider.hasFetchedFor(widget.product.id) &&
          !reviewProvider.isLoadingFor(widget.product.id)) {
        reviewProvider.fetchReviews(widget.product.id);
      }
    });
  }

  void _scrollToReviews() {
    final ctx = _reviewsSectionKey.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
        alignment: 0.05,
      );
    }
  }

  Future<void> _handleFavoriteTap() async {
    final isLoggedIn = context.read<AuthProvider>().token != null;

    if (!isLoggedIn) {
      Navigator.of(context).push(slideTo(const LoginScreen()));
      return;
    }

    final favorites = context.read<FavoriteProvider>();
    final ok = await favorites.toggle(
      widget.product.id,
      product: widget.product,
    );

    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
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

  void _incrementQuantity() {
    if (_quantity < widget.product.stock || widget.product.stock == 0) {
      setState(() => _quantity++);
    }
  }

  void _decrementQuantity() {
    if (_quantity > 1) setState(() => _quantity--);
  }

  Future<void> _addToCart() async {
    await addProductToCart(context, widget.product, quantity: _quantity);
  }

  Future<void> _buyNow() async {
    final ok = await addProductToCart(
      context,
      widget.product,
      quantity: _quantity,
    );
    if (ok && mounted) {
      Navigator.of(context).push(slideTo(const CartScreen(showBack: true)));
    }
  }

  // ✅ Bottom sheet សម្រាប់សរសេរ review
  void _openWriteReviewSheet() {
    final isLoggedIn = context.read<AuthProvider>().token != null;
    if (!isLoggedIn) {
      Navigator.of(context).push(slideTo(const LoginScreen()));
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _WriteReviewSheet(productId: widget.product.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    AuthTheme.bindTo(context);
    final product = widget.product;
    final isInStock = product.stock > 0;
    final isFavorite = context.watch<FavoriteProvider>().isFavorite(product.id);
    final isAddingToCart = context.select<CartProvider, bool>(
      (cart) => cart.isAdding(product.id),
    );

    final reviewProvider = context.watch<ReviewProvider>();
    final avgRating = reviewProvider.averageRatingFor(product.id);
    final reviewsCount = reviewProvider.reviewsCountFor(product.id);

    return Scaffold(
      backgroundColor: AuthTheme.scaffoldTint,
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Image section
                  Stack(
                    children: [
                      Container(
                        height: 340,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: const BorderRadius.only(
                            bottomLeft: Radius.circular(32),
                            bottomRight: Radius.circular(32),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AuthTheme.accent.withValues(alpha: 0.15),
                              blurRadius: 24,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: const BorderRadius.only(
                            bottomLeft: Radius.circular(32),
                            bottomRight: Radius.circular(32),
                          ),
                          child: Hero(
                            tag: _heroTag,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        AuthTheme.fieldFill,
                                        const Color(0xFFE9E2FA),
                                      ],
                                    ),
                                  ),
                                  child: product.image == null
                                      ? Center(
                                          child: Icon(
                                            Iconsax.gallery,
                                            color: AuthTheme.accent.withValues(
                                              alpha: 0.35,
                                            ),
                                            size: 80,
                                          ),
                                        )
                                      : CachedNetworkImage(
                                          imageUrl: product.image!,
                                          fit: BoxFit.cover,
                                          errorWidget: (context, url, error) =>
                                              Center(
                                                child: Icon(
                                                  Iconsax.gallery_slash,
                                                  color: AuthTheme.accent
                                                      .withValues(alpha: 0.35),
                                                  size: 80,
                                                ),
                                              ),
                                        ),
                                ),
                                Positioned(
                                  left: 0,
                                  right: 0,
                                  bottom: 0,
                                  height: 90,
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                                          Colors.transparent,
                                          Colors.black.withValues(alpha: 0.12),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                if (!isInStock)
                                  Positioned.fill(
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        color: Colors.black.withValues(
                                          alpha: 0.4,
                                        ),
                                      ),
                                      child: Center(
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 16,
                                            vertical: 8,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AuthTheme.cardWhite,
                                            borderRadius: BorderRadius.circular(
                                              30,
                                            ),
                                          ),
                                          child: Text(
                                            'Out of Stock',
                                            style: TextStyle(
                                              fontWeight: FontWeight.w700,
                                              fontSize: 13,
                                              color: AuthTheme.textPrimary,
                                            ),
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
                      SafeArea(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _circleButton(
                                icon: Iconsax.arrow_left_2,
                                onTap: () => Navigator.of(context).pop(),
                              ),
                              _circleButton(
                                icon: isFavorite
                                    ? Icons.favorite
                                    : Iconsax.heart,
                                iconColor: isFavorite
                                    ? AuthTheme.accent
                                    : AuthTheme.textMuted,
                                onTap: _handleFavoriteTap,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product.name,
                          style: AuthTheme.heading.copyWith(fontSize: 22),
                        ),
                        const SizedBox(height: 6),

                        // ✅ ១. Rating summary ក្រោម name ភ្លាមៗ
                        GestureDetector(
                          onTap: reviewsCount > 0 ? _scrollToReviews : null,
                          child: Row(
                            children: [
                              _starRow(avgRating, size: 16),
                              const SizedBox(width: 6),
                              Text(
                                avgRating > 0
                                    ? avgRating.toStringAsFixed(1)
                                    : 'No ratings',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AuthTheme.textPrimary,
                                ),
                              ),
                              if (reviewsCount > 0) ...[
                                const SizedBox(width: 4),
                                Text(
                                  '($reviewsCount reviews)',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: AuthTheme.textMuted,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),

                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Text(
                              '\$${product.price.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                color: AuthTheme.accent,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: isInStock
                                    ? AuthTheme.accentLight.withValues(
                                        alpha: 0.18,
                                      )
                                    : AuthTheme.fieldFill,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                isInStock ? 'In Stock' : 'Out of Stock',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: isInStock
                                      ? AuthTheme.accent
                                      : AuthTheme.textMuted,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 22),
                        Text(
                          'Quantity',
                          style: AuthTheme.body.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            _quantityButton(
                              icon: Iconsax.minus,
                              onTap: _decrementQuantity,
                            ),
                            SizedBox(
                              width: 44,
                              child: Text(
                                '$_quantity',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: AuthTheme.textPrimary,
                                ),
                              ),
                            ),
                            _quantityButton(
                              icon: Iconsax.add,
                              onTap: _incrementQuantity,
                              filled: true,
                            ),
                          ],
                        ),
                        const SizedBox(height: 22),
                        Text(
                          'Description',
                          style: AuthTheme.body.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          product.description ?? 'No description available.',
                          style: AuthTheme.body.copyWith(
                            color: AuthTheme.textMuted,
                            height: 1.6,
                          ),
                        ),

                        const SizedBox(height: 26),
                        Divider(color: AuthTheme.borderColor, height: 1),
                        const SizedBox(height: 22),

                        // ✅ ២. Reviews & Ratings section ពេញលេញ
                        Container(
                          key: _reviewsSectionKey,
                          child: _buildReviewsSection(
                            context,
                            reviewProvider,
                            avgRating,
                            reviewsCount,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ✅ Bottom bar - Add to Cart (white) + Buy Now (purple), ស្មើគ្នា half-half
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: isInStock && !isAddingToCart ? _addToCart : null,
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          height: 52,
                          decoration: BoxDecoration(
                            color: AuthTheme.cardWhite,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isInStock
                                  ? AuthTheme.accent
                                  : AuthTheme.borderColor,
                              width: 1.5,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (isAddingToCart)
                                const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AuthTheme.accent,
                                  ),
                                )
                              else
                                Icon(
                                  Iconsax.shopping_bag,
                                  size: 16,
                                  color: isInStock
                                      ? AuthTheme.accent
                                      : AuthTheme.textMuted,
                                ),
                              const SizedBox(width: 8),
                              Text(
                                isAddingToCart ? 'Adding...' : 'Add to Cart',
                                style: TextStyle(
                                  color: isInStock
                                      ? AuthTheme.accent
                                      : AuthTheme.textMuted,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: isInStock ? _buyNow : null,
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          height: 52,
                          decoration: BoxDecoration(
                            gradient: isInStock
                                ? const LinearGradient(
                                    colors: [
                                      AuthTheme.accent,
                                      AuthTheme.accentLight,
                                    ],
                                  )
                                : null,
                            color: isInStock ? null : AuthTheme.borderColor,
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: isInStock
                                ? [
                                    BoxShadow(
                                      color: AuthTheme.accent.withValues(
                                        alpha: 0.35,
                                      ),
                                      blurRadius: 20,
                                      offset: const Offset(0, 10),
                                    ),
                                  ]
                                : [],
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            isInStock ? 'Buy Now' : 'Out of Stock',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────── Reviews Section ───────────────────────────

  Widget _buildReviewsSection(
    BuildContext context,
    ReviewProvider provider,
    double avgRating,
    int reviewsCount,
  ) {
    final reviews = provider.reviewsFor(widget.product.id);
    final isLoading = provider.isLoadingFor(widget.product.id); // ✅ per-product

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Reviews & Ratings',
              style: AuthTheme.body.copyWith(
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
            ),
            GestureDetector(
              onTap: _openWriteReviewSheet,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: AuthTheme.accent.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Iconsax.edit_2,
                      size: 13,
                      color: AuthTheme.accent,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'Write a review',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AuthTheme.accent,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Rating summary card
        if (reviewsCount > 0)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AuthTheme.fieldFill,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Column(
                  children: [
                    Text(
                      avgRating.toStringAsFixed(1),
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                        color: AuthTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    _starRow(avgRating, size: 14),
                  ],
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Text(
                    'Based on $reviewsCount review${reviewsCount > 1 ? 's' : ''}',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: AuthTheme.textMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 16),

        // Loading state - ✅ per-product loading check
        if (isLoading && reviews.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 30),
            child: Center(
              child: CircularProgressIndicator(
                strokeWidth: 2.4,
                color: AuthTheme.accent,
              ),
            ),
          )
        // Empty state
        else if (reviews.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 26),
            decoration: BoxDecoration(
              color: AuthTheme.fieldFill,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Icon(
                  Iconsax.star,
                  size: 30,
                  color: AuthTheme.accent.withValues(alpha: 0.3),
                ),
                const SizedBox(height: 8),
                Text(
                  'No reviews yet',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AuthTheme.textMuted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Be the first to share your thoughts',
                  style: TextStyle(fontSize: 11.5, color: AuthTheme.textMuted),
                ),
              ],
            ),
          )
        // Review list
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: reviews.length,
            separatorBuilder: (_, __) =>
                Divider(color: AuthTheme.borderColor, height: 26),
            itemBuilder: (context, index) => _reviewTile(reviews[index]),
          ),
      ],
    );
  }

  Widget _reviewTile(ReviewModel review) {
    final name = review.user?.name ?? 'User #${review.userId}';
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Avatar letter
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: AuthTheme.accent.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Text(
            initial,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AuthTheme.accent,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: AuthTheme.textPrimary,
                      ),
                    ),
                  ),
                  Text(
                    _formatDate(review.createdAt),
                    style: TextStyle(fontSize: 11, color: AuthTheme.textMuted),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              _starRow(review.rating.toDouble(), size: 13),
              if (review.comment != null && review.comment!.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  review.comment!,
                  style: AuthTheme.body.copyWith(
                    fontSize: 12.5,
                    color: AuthTheme.textMuted,
                    height: 1.5,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inDays >= 30) {
      return '${date.day}/${date.month}/${date.year}';
    } else if (diff.inDays >= 1) {
      return '${diff.inDays}d ago';
    } else if (diff.inHours >= 1) {
      return '${diff.inHours}h ago';
    }
    return 'Just now';
  }

  Widget _starRow(double rating, {double size = 14}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        final filled = i < rating.round();
        return Icon(
          filled ? Icons.star_rounded : Icons.star_outline_rounded,
          size: size,
          color: filled ? const Color(0xFFFFB800) : AuthTheme.borderColor,
        );
      }),
    );
  }

  Widget _circleButton({
    required IconData icon,
    required VoidCallback onTap,
    Color? iconColor,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AuthTheme.cardWhite.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Icon(icon, size: 18, color: iconColor ?? AuthTheme.textPrimary),
      ),
    );
  }

  Widget _quantityButton({
    required IconData icon,
    required VoidCallback onTap,
    bool filled = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: filled ? AuthTheme.accent : AuthTheme.fieldFill,
          borderRadius: BorderRadius.circular(10),
          boxShadow: filled
              ? [
                  BoxShadow(
                    color: AuthTheme.accent.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
              : [],
        ),
        child: Icon(
          icon,
          size: 16,
          color: filled ? Colors.white : AuthTheme.textPrimary,
        ),
      ),
    );
  }
}

// ═══════════════════════════ Write Review Bottom Sheet ═══════════════════════════

class _WriteReviewSheet extends StatefulWidget {
  const _WriteReviewSheet({required this.productId});

  final int productId;

  @override
  State<_WriteReviewSheet> createState() => _WriteReviewSheetState();
}

class _WriteReviewSheetState extends State<_WriteReviewSheet> {
  int _rating = 5;
  final _commentController = TextEditingController();

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final provider = context.read<ReviewProvider>();
    final ok = await provider.submitReview(
      widget.productId,
      rating: _rating,
      comment: _commentController.text.trim().isEmpty
          ? null
          : _commentController.text.trim(),
    );

    if (!mounted) return;

    if (ok) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Thanks for your review!'),
          backgroundColor: AuthTheme.accent,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? 'Something went wrong'),
          backgroundColor: Colors.red.shade600,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
      provider.clearError();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSubmitting = context.watch<ReviewProvider>().isSubmitting;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        decoration: BoxDecoration(
          color: AuthTheme.cardWhite,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AuthTheme.borderColor,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Write a review',
              style: AuthTheme.heading.copyWith(fontSize: 18),
            ),
            const SizedBox(height: 18),

            // Star picker
            Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(5, (i) {
                  final starIndex = i + 1;
                  return GestureDetector(
                    onTap: () => setState(() => _rating = starIndex),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: Icon(
                        starIndex <= _rating
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        size: 34,
                        color: starIndex <= _rating
                            ? const Color(0xFFFFB800)
                            : AuthTheme.borderColor,
                      ),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 20),

            // Comment field
            TextField(
              controller: _commentController,
              maxLines: 4,
              maxLength: 500,
              decoration: InputDecoration(
                hintText: 'Share your experience with this product...',
                hintStyle: TextStyle(color: AuthTheme.textMuted, fontSize: 13),
                filled: true,
                fillColor: AuthTheme.fieldFill,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.all(14),
              ),
            ),
            const SizedBox(height: 8),

            // Submit button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: isSubmitting ? null : _submit,
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AuthTheme.accent, AuthTheme.accentLight],
                      ),
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: AuthTheme.accent.withValues(alpha: 0.35),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: isSubmitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.4,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Submit Review',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
