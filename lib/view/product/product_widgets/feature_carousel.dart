import 'dart:async';
import 'package:ecomace_app/models/product_model.dart';
import 'package:ecomace_app/core/navigation/page_transitions.dart';
import 'package:ecomace_app/view/product/product_widgets/product_card.dart';
import 'package:ecomace_app/view/product/product_detail_screen.dart';
import 'package:material_ui/material_ui.dart';

class FeaturedCarousel extends StatefulWidget {
  const FeaturedCarousel({
    super.key,
    required this.products,
    this.heroPrefix = '',
  });

  final List<ProductModel> products;
  final String heroPrefix;

  @override
  State<FeaturedCarousel> createState() => _FeaturedCarouselState();
}

class _FeaturedCarouselState extends State<FeaturedCarousel> {
  // Looping needs enough products that the same one is never on screen twice
  // (that would also create duplicate Hero tags). Below this, use a normal
  // bounded PageView instead.
  static const int _minLoopCount = 4;

  // Start far from 0 so the user can also swipe backwards in loop mode.
  static const int _startLap = 1000;

  late PageController _controller;
  Timer? _autoScrollTimer;

  int get _count => widget.products.length;
  bool get _loops => _count >= _minLoopCount;

  PageController _makeController() => PageController(
    viewportFraction: 0.58,
    initialPage: _loops ? _startLap * _count : 0,
  );

  @override
  void initState() {
    super.initState();
    _controller = _makeController();
    _startAutoScroll();
  }

  @override
  void didUpdateWidget(covariant FeaturedCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The product list changed size (e.g. loaded from the API) — the
    // starting page depends on the count, so build a fresh controller.
    if (oldWidget.products.length != widget.products.length) {
      final old = _controller;
      _controller = _makeController();
      WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
    }
  }

  void _startAutoScroll() {
    _autoScrollTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!_controller.hasClients || _count < 2) return;

      if (_loops) {
        // Always forward — the list is endless, so there is no "last page".
        _controller.nextPage(
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
        return;
      }

      // Few products: bounded list, go back to the first card at the end.
      final current = _controller.page?.round() ?? 0;
      if (current >= _count - 1) {
        _controller.animateToPage(
          0,
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeInOut,
        );
      } else {
        _controller.nextPage(
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _autoScrollTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_count == 0) return const SizedBox.shrink();

    return SizedBox(
      height: 279,
      child: PageView.builder(
        key: ValueKey(_count),
        controller: _controller,
        padEnds: false,
        // null = endless. A huge fixed itemCount (what I used before) makes
        // Flutter's fixed-extent layout throw the
        // "computeMaxScrollOffset ... not an even multiple of itemExtent"
        // assertion, because of floating-point error.
        itemCount: _loops ? null : _count,
        itemBuilder: (context, index) {
          final product = widget.products[index % _count];
          return Padding(
            // Same spacing for every card, so the loop seam looks identical.
            padding: const EdgeInsets.only(right: 12),
            child: ProductCard(
              product: product,
              heroPrefix: widget.heroPrefix,
              onTap: () => Navigator.of(context).push(
                slideTo(
                  ProductDetailScreen(
                    product: product,
                    heroPrefix: widget.heroPrefix,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
