import 'package:carousel_slider/carousel_slider.dart';
import 'package:ecomace_app/core/theme/auth_theme.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/widgets.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:ecomace_app/models/promotion_model.dart';

class SpecialOfferBanner extends StatefulWidget {
  const SpecialOfferBanner({super.key, required this.promotions});

  final List<PromotionModel> promotions;

  @override
  State<SpecialOfferBanner> createState() => _SpecialOfferBannerState();
}

class _SpecialOfferBannerState extends State<SpecialOfferBanner> {
  int _currentPage = 0;

  @override
  Widget build(BuildContext context) {
    if (widget.promotions.isEmpty) return const SizedBox.shrink();

    return Column(
      children: [
        CarouselSlider.builder(
          itemCount: widget.promotions.length,
          itemBuilder: (context, index, realIndex) {
            return ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: CachedNetworkImage(
                imageUrl: widget.promotions[index].image,
                fit: BoxFit.cover,
                width: double.infinity,
                placeholder: (context, url) =>
                    Container(color: AuthTheme.fieldFill),
                errorWidget: (context, url, error) =>
                    Container(color: AuthTheme.fieldFill),
              ),
            );
          },
          options: CarouselOptions(
            // 20% taller than the original 16/7 ratio: (16/7) / 1.2 = 16/8.4
            aspectRatio: 16 / 8.4,
            viewportFraction: 1,
            autoPlay: true,
            autoPlayInterval: const Duration(seconds: 4),
            autoPlayAnimationDuration: const Duration(milliseconds: 500),
            autoPlayCurve: Curves.easeInOut,
            onPageChanged: (index, reason) =>
                setState(() => _currentPage = index),
          ),
        ),
        const SizedBox(height: 10),
        AnimatedSmoothIndicator(
          activeIndex: _currentPage,
          count: widget.promotions.length,
          effect: ExpandingDotsEffect(
            dotHeight: 6,
            dotWidth: 6,
            activeDotColor: AuthTheme.accent,
            dotColor: const Color(0xFFDCD5EC),
          ),
        ),
      ],
    );
  }
}
