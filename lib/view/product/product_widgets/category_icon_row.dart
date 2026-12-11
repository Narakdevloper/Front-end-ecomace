import 'package:ecomace_app/models/categories_model.dart';
import 'package:ecomace_app/core/theme/auth_theme.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

class CategoryIconRow extends StatelessWidget {
  const CategoryIconRow({
    super.key,
    required this.categories,
    required this.selectedCategoryId,
    required this.onTap,
  });

  final List<CategoryModel> categories;
  final int selectedCategoryId;
  final ValueChanged<int> onTap;

  String? _customAssetFor(String name) {
    final n = name.toLowerCase();
    if (n.contains('cloth') || n.contains('shirt') || n.contains('fashion')) {
      return 'lib/images/male-clothes.png';
    }
    if (n.contains('shoe') || n.contains('sneaker')) {
      return 'lib/images/shoes.png';
    }
    if (n.contains('bag')) {
      return 'lib/images/school-bag.png';
    }
    if (n.contains('electronics')) {
      return 'lib/images/electronic-devices.png';
    }
    if (n.contains('accessories')) {
      return 'lib/images/women-hat.png';
    }
    return null;
  }

  PhosphorIconData _iconFor(String name) {
    final n = name.toLowerCase();
    if (n.contains('apple') ||
        n.contains('iphone') ||
        n.contains('macbook') ||
        n.contains('electronic')) {
      return PhosphorIconsRegular.deviceMobile;
    }
    if (n.contains('shoe') || n.contains('sneaker'))
      return PhosphorIconsRegular.sneaker;
    if (n.contains('watch')) return PhosphorIconsRegular.watch;
    if (n.contains('bag')) return PhosphorIconsRegular.bag;
    if (n.contains('accessor')) return PhosphorIconsRegular.diamond;
    if (n.contains('cloth') || n.contains('shirt') || n.contains('fashion'))
      return PhosphorIconsRegular.tShirt;
    if (n.contains('book')) return PhosphorIconsRegular.book;
    if (n.contains('beauty') || n.contains('cosmetic'))
      return PhosphorIconsRegular.paintBrush;
    return PhosphorIconsRegular.squaresFour;
  }

  Widget _iconWidget(String categoryName, bool isSelected) {
    final customAsset = _customAssetFor(categoryName);

    if (customAsset != null) {
      return Image.asset(
        customAsset,
        width: 28,
        height: 28,
        // Custom PNGs are full-color illustrations, so they don't tint
        // white/accent like the Phosphor icons do when selected — they
        // keep their own colors in both states.
      );
    }

    return Icon(
      _iconFor(categoryName),
      color: isSelected ? Colors.white : AuthTheme.accent,
      size: 24,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: categories.map((category) {
        final isSelected = category.id == selectedCategoryId;

        return Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => onTap(category.id),
            borderRadius: BorderRadius.circular(18),
            splashColor: AuthTheme.accent.withValues(alpha: 0.15),
            highlightColor: AuthTheme.accent.withValues(alpha: 0.08),
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Column(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      gradient: isSelected
                          ? const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [AuthTheme.accent, AuthTheme.accentLight],
                            )
                          : null,
                      color: isSelected ? null : AuthTheme.cardWhite,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: AuthTheme.accent.withValues(
                            alpha: isSelected ? 0.35 : 0.1,
                          ),
                          blurRadius: isSelected ? 22 : 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Center(
                      child: _iconWidget(category.name, isSelected),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: 60,
                    child: Text(
                      category.name,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: isSelected
                            ? AuthTheme.accent
                            : AuthTheme.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
