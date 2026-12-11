import 'package:ecomace_app/view/add_to_cart/add_to_cart_screen.dart';
import 'package:ecomace_app/view/favorites/favorite_screen.dart';
import 'package:ecomace_app/core/theme/auth_theme.dart';
import 'package:ecomace_app/view/product/product_screen.dart';
import 'package:ecomace_app/view/profile_screen/profile_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  final PersistentTabController _controller = PersistentTabController(
    initialIndex: 0,
  );

  static const _accent = Color(0xFF7C3AED);

  List<Widget> _screens() => [
    HomeScreen(),
    FavoriteScreen(),
    CartScreen(),
    ProfileScreen(),
  ];

  List<PersistentTabConfig> _tabs() {
    final screens = _screens();
    return [
      PersistentTabConfig(
        screen: screens[0],
        item: ItemConfig(icon: const Icon(Iconsax.home_2_copy), title: 'Home'),
      ),
      PersistentTabConfig(
        screen: screens[1],
        item: ItemConfig(
          icon: const Icon(Iconsax.heart_add),
          title: 'Favorites',
        ),
      ),
      PersistentTabConfig(
        screen: screens[2],
        item: ItemConfig(icon: const Icon(Iconsax.shopping_bag), title: 'Cart'),
      ),
      PersistentTabConfig(
        screen: screens[3],
        item: ItemConfig(icon: const Icon(Iconsax.user), title: 'Profile'),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    AuthTheme.bindTo(context);
    return PersistentTabView(
      controller: _controller,
      tabs: _tabs(),
      navBarBuilder: (navBarConfig) => _FloatingNavBar(
        navBarConfig: navBarConfig,
        accent: _accent,
        mutedGrey: AuthTheme.textMuted,
      ),
      backgroundColor: AuthTheme.scaffoldTint,
    );
  }
}

class _FloatingNavBar extends StatelessWidget {
  const _FloatingNavBar({
    required this.navBarConfig,
    required this.accent,
    required this.mutedGrey,
  });

  final NavBarConfig navBarConfig;
  final Color accent;
  final Color mutedGrey;

  @override
  Widget build(BuildContext context) {
    final items = navBarConfig.items;
    final selectedIndex = navBarConfig.selectedIndex;

    return SafeArea(
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: AuthTheme.cardWhite,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: accent.withValues(alpha: 0.15),
              blurRadius: 30,
              offset: const Offset(0, 14),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(items.length, (index) {
            final isActive = index == selectedIndex;
            final item = items[index];

            return GestureDetector(
              onTap: () => navBarConfig.onItemSelected(index),
              behavior: HitTestBehavior.opaque,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOut,
                padding: EdgeInsets.symmetric(
                  horizontal: isActive ? 16 : 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: isActive ? accent : Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    IconTheme(
                      data: IconThemeData(
                        color: isActive ? Colors.white : mutedGrey,
                        size: 22,
                      ),
                      child: item.icon,
                    ),
                    AnimatedSize(
                      duration: const Duration(milliseconds: 250),
                      child: isActive
                          ? Padding(
                              padding: const EdgeInsets.only(left: 8),
                              child: Text(
                                item.title ?? '',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
