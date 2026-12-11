import 'package:ecomace_app/core/theme/auth_theme.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';

class RatingStars extends StatelessWidget {
  const RatingStars({
    super.key,
    required this.rating,
    this.size = 16,
    this.spacing = 2,
  });

  final double rating;
  final double size;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        final filled = index < rating.round();
        return Padding(
          padding: EdgeInsets.only(right: index == 4 ? 0 : spacing),
          child: Icon(
            filled ? Icons.star_rounded : Icons.star_border_rounded,
            size: size,
            color: filled ? Colors.amber.shade600 : AuthTheme.textMuted,
          ),
        );
      }),
    );
  }
}

/// ផ្កាយសម្រាប់ user ជ្រើសរើស (interactive)
class RatingStarsInput extends StatelessWidget {
  const RatingStarsInput({
    super.key,
    required this.rating,
    required this.onChanged,
    this.size = 32,
  });

  final int rating;
  final ValueChanged<int> onChanged;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        final starValue = index + 1;
        final filled = starValue <= rating;
        return GestureDetector(
          onTap: () => onChanged(starValue),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: Icon(
              filled ? Icons.star_rounded : Icons.star_border_rounded,
              size: size,
              color: filled ? Colors.amber.shade600 : AuthTheme.textMuted,
            ),
          ),
        );
      }),
    );
  }
}
