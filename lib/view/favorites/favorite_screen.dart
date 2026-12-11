import 'package:ecomace_app/providers/favorite_provider.dart';
import 'package:ecomace_app/core/navigation/page_transitions.dart';
import 'package:ecomace_app/core/theme/auth_theme.dart';
import 'package:ecomace_app/view/auth_screen/auth_widgets/auth_widget/stragged_entrance.dart';
import 'package:ecomace_app/view/product/product_detail_screen.dart';
import 'package:ecomace_app/view/product/product_widgets/product_list_card.dart';
import 'package:flutter/widgets.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class FavoriteScreen extends StatefulWidget {
  const FavoriteScreen({super.key});

  @override
  State<FavoriteScreen> createState() => _FavoriteScreenState();
}

class _FavoriteScreenState extends State<FavoriteScreen> {
  static const String _heroPrefix = 'favorites-';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FavoriteProvider>().fetchFavorites();
    });
  }

  @override
  Widget build(BuildContext context) {
    AuthTheme.bindTo(context);
    final favoriteState = context.watch<FavoriteProvider>();
    final favorites = favoriteState.favorites;
    final isInitialLoading = favoriteState.isLoading && favorites.isEmpty;

    return Scaffold(
      backgroundColor: AuthTheme.scaffoldTint,
      body: Container(
        decoration: BoxDecoration(gradient: AuthTheme.backgroundGradient),
        child: SafeArea(
          child: RefreshIndicator(
            color: AuthTheme.accent,
            onRefresh: () => context.read<FavoriteProvider>().fetchFavorites(),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: [
                // ✅ Header ថ្មី — icon badge + title + count pill
                StaggeredEntrance(
                  index: 0,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AuthTheme.accent, AuthTheme.accentLight],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: AuthTheme.accent.withValues(alpha: 0.3),
                              blurRadius: 14,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.favorite_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Wishlist',
                              style: AuthTheme.heading.copyWith(fontSize: 21),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              favorites.isEmpty
                                  ? 'Save items you love'
                                  : '${favorites.length} item${favorites.length == 1 ? '' : 's'} saved',
                              style: AuthTheme.subheading.copyWith(
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (favorites.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: AuthTheme.accent.withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${favorites.length}',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: AuthTheme.accent,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                if (isInitialLoading) ...[
                  _buildLoadingList(),
                ] else if (favoriteState.errorMessage != null &&
                    favorites.isEmpty) ...[
                  _buildErrorState(context, favoriteState.errorMessage!),
                ] else if (favorites.isEmpty) ...[
                  _buildEmptyState(),
                ] else ...[
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: favorites.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final product = favorites[index];
                      return StaggeredEntrance(
                        index: index + 2,
                        child: ProductListCard(
                          product: product,
                          heroPrefix: _heroPrefix,
                          onTap: () => Navigator.of(context).push(
                            slideTo(
                              ProductDetailScreen(
                                product: product,
                                heroPrefix: _heroPrefix,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ✅ Loading skeleton — មើលទៅដូច shimmer ពិត (image box + text lines)
  Widget _buildLoadingList() {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 5,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        return _ShimmerCard();
      },
    );
  }

  Widget _buildErrorState(BuildContext context, String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 44, horizontal: 24),
      margin: const EdgeInsets.only(top: 20),
      decoration: BoxDecoration(
        color: AuthTheme.cardWhite.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AuthTheme.accent.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Iconsax.warning_2,
              size: 30,
              color: Colors.red.shade400,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Something went wrong',
            style: AuthTheme.body.copyWith(
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AuthTheme.body.copyWith(
              color: AuthTheme.textMuted,
              fontSize: 12.5,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 42,
            child: ElevatedButton(
              onPressed: () =>
                  context.read<FavoriteProvider>().fetchFavorites(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AuthTheme.accent,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Try again',
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ✅ Empty state — illustration circle ធំ + subtitle + CTA button
  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 50, horizontal: 30),
      margin: const EdgeInsets.only(top: 10),
      decoration: BoxDecoration(
        color: AuthTheme.cardWhite.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        children: [
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AuthTheme.accent.withValues(alpha: 0.12),
                  AuthTheme.accentLight.withValues(alpha: 0.06),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Iconsax.heart,
              size: 42,
              color: AuthTheme.accent.withValues(alpha: 0.55),
            ),
          ),
          const SizedBox(height: 22),
          Text(
            'Your wishlist is empty',
            style: AuthTheme.heading.copyWith(fontSize: 17),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap the heart icon on any product\nto save it here for later',
            textAlign: TextAlign.center,
            style: AuthTheme.body.copyWith(
              color: AuthTheme.textMuted,
              fontSize: 13,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 22),
          GestureDetector(
            onTap: () => Navigator.of(context).maybePop(),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AuthTheme.accent, AuthTheme.accentLight],
                ),
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: AuthTheme.accent.withValues(alpha: 0.3),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Iconsax.shopping_bag,
                    size: 15,
                    color: Colors.white,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Start Shopping',
                    style: AuthTheme.buttonText.copyWith(fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ✅ Shimmer skeleton card — animated gradient sweep, mimics ProductListCard shape
class _ShimmerCard extends StatefulWidget {
  @override
  State<_ShimmerCard> createState() => _ShimmerCardState();
}

class _ShimmerCardState extends State<_ShimmerCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Container(
          height: 118,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AuthTheme.cardWhite,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _shimmerBox(width: 96, height: 98, radius: 14),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _shimmerBox(width: double.infinity, height: 14, radius: 6),
                    const SizedBox(height: 8),
                    _shimmerBox(width: 90, height: 11, radius: 6),
                    const SizedBox(height: 10),
                    _shimmerBox(width: 60, height: 18, radius: 6),
                    const Spacer(),
                    Row(
                      children: [
                        _shimmerBox(width: 70, height: 26, radius: 30),
                        const SizedBox(width: 8),
                        _shimmerBox(width: 32, height: 32, radius: 16),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _shimmerBox({
    required double width,
    required double height,
    required double radius,
  }) {
    return ShaderMask(
      shaderCallback: (bounds) {
        final t = _controller.value;
        return LinearGradient(
          colors: [
            AuthTheme.borderColor,
            AuthTheme.fieldFill,
            AuthTheme.borderColor,
          ],
          stops: const [0.0, 0.5, 1.0],
          begin: Alignment(-1.0 + t * 3, 0),
          end: Alignment(0.0 + t * 3, 0),
        ).createShader(bounds);
      },
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: AuthTheme.borderColor,
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
    );
  }
}
