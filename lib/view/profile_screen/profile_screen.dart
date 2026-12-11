import 'package:cached_network_image/cached_network_image.dart';
import 'package:ecomace_app/view/add_to_cart/order_screen.dart';
import 'package:ecomace_app/providers/add_to_cart/order_provider.dart';
import 'package:ecomace_app/providers/auth/auth_provider.dart';
import 'package:ecomace_app/providers/auth/profile_provider.dart';
import 'package:ecomace_app/providers/favorite_provider.dart';
import 'package:ecomace_app/providers/theme_provider.dart';
import 'package:ecomace_app/core/navigation/page_transitions.dart';
import 'package:ecomace_app/core/theme/auth_theme.dart';
import 'package:ecomace_app/view/auth_screen/login_screen.dart';
import 'package:ecomace_app/view/profile_screen/addresses_screen.dart';
import 'package:ecomace_app/view/profile_screen/edit_profile_screen.dart';
import 'package:ecomace_app/view/favorites/favorite_screen.dart';
import 'package:ecomace_app/view/profile_screen/support_screens.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  void _comingSoon(String label) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$label — coming soon'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AuthTheme.accent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _openEditProfile() {
    Navigator.of(context).push(slideTo(const EditProfileScreen()));
  }

  void _openAddresses() {
    Navigator.of(context).push(slideTo(const AddressesScreen()));
  }

  void _openOrders() {
    Navigator.of(context).push(slideTo(const OrdersScreen()));
  }

  void _openFavorites() {
    Navigator.of(context).push(slideTo(const FavoriteScreen()));
  }

  void _openHelpCenter() {
    Navigator.of(context).push(slideTo(const HelpCenterScreen()));
  }

  void _openAbout() {
    Navigator.of(context).push(slideTo(const AboutScreen()));
  }

  Future<void> _confirmLogout() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          'Log out?',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
        ),
        content: Text(
          'You will need to sign in again to use favorites and your cart.',
          style: GoogleFonts.poppins(fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              'Log out',
              style: TextStyle(color: Colors.red.shade600),
            ),
          ),
        ],
      ),
    );

    if (ok != true || !mounted) return;

    // Grab both providers before awaiting.
    final auth = context.read<AuthProvider>();
    final profile = context.read<ProfileProvider>();

    await auth.logout();
    profile.clear();
  }

  @override
  Widget build(BuildContext context) {
    AuthTheme.bindTo(context);
    final isLoggedIn = context.watch<AuthProvider>().token != null;
    final profileProvider = context.watch<ProfileProvider>();

    // Number of orders for the badge on "My orders".
    final ordersCount = context.select<OrderProvider, int>(
      (p) => p.orders.length,
    );
    final favoritesCount = context.select<FavoriteProvider, int>(
      (p) => p.favorites.length,
    );
    final isDarkMode = context.watch<ThemeProvider>().isDarkMode;

    // Load the profile once after login (also covers auto-login, where
    // AuthProvider restores only the token and not the user data).
    if (isLoggedIn && profileProvider.shouldLoad) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.read<ProfileProvider>().fetchProfile();
      });
    }

    return Scaffold(
      backgroundColor: AuthTheme.scaffoldTint,
      body: SafeArea(
        child: isLoggedIn
            ? _loggedInView(
                profileProvider,
                ordersCount,
                favoritesCount,
                isDarkMode,
              )
            : _guestView(),
      ),
    );
  }

  // ───────────── Guest (not logged in) ─────────────
  Widget _guestView() {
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
              child: Icon(Iconsax.user, size: 36, color: AuthTheme.accent),
            ),
            const SizedBox(height: 18),
            Text(
              'You are not signed in',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AuthTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Sign in to manage your profile, orders and favorites.',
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

  // ───────────── Logged in ─────────────
  Widget _loggedInView(
    ProfileProvider p,
    int ordersCount,
    int favoritesCount,
    bool isDarkMode,
  ) {
    return RefreshIndicator(
      color: AuthTheme.accent,
      onRefresh: () async {
        await Future.wait([
          context.read<ProfileProvider>().fetchProfile(),
          context.read<OrderProvider>().fetchOrders(),
        ]);
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 120),
        children: [
          Text(
            'Profile',
            style: GoogleFonts.poppins(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AuthTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          _headerCard(p),
          const SizedBox(height: 20),
          _section('Account', [
            _tile(Iconsax.user_edit, 'Edit profile', _openEditProfile),
            _tile(Iconsax.location, 'My addresses', _openAddresses),
            _tile(
              Iconsax.lock,
              'Change password',
              () => _comingSoon('Change password'),
            ),
          ]),
          _section('Shopping', [
            // Badge = total number of orders (1 order -> "1", 4 orders -> "4").
            _tile(Iconsax.box, 'My orders', _openOrders, badge: ordersCount),
            _tile(
              Iconsax.heart,
              'Favorites',
              _openFavorites,
              badge: favoritesCount,
            ),
            _tile(
              Iconsax.card,
              'Payment methods',
              () => _comingSoon('Payment methods'),
            ),
          ]),
          _section('Preferences', [
            _switchTile(
              Iconsax.moon,
              'Dark mode',
              isDarkMode,
              (value) => context.read<ThemeProvider>().setDarkMode(value),
            ),
          ]),
          _section('Support', [
            _tile(Iconsax.message_question, 'Help center', _openHelpCenter),
            _tile(Iconsax.info_circle, 'About', _openAbout),
          ]),
          const SizedBox(height: 6),
          SizedBox(
            height: 48,
            child: OutlinedButton.icon(
              onPressed: _confirmLogout,
              icon: Icon(Iconsax.logout, size: 18, color: Colors.red.shade600),
              label: Text(
                'Log out',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  color: Colors.red.shade600,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: Colors.red.shade200),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _headerCard(ProfileProvider p) {
    final profile = p.profile;
    final loadFailed =
        profile == null && !p.isLoading && p.errorMessage != null;

    final name = profile?.name ?? (p.isLoading ? 'Loading...' : '—');
    final email = loadFailed
        ? 'Could not load profile. Tap to retry.'
        : (profile?.email ?? '');
    final initial = (profile != null && profile.name.isNotEmpty)
        ? profile.name[0].toUpperCase()
        : '?';
    final imageUrl = profile?.imageUrl;

    return GestureDetector(
      onTap: loadFailed
          ? () => context.read<ProfileProvider>().fetchProfile()
          : (profile != null ? _openEditProfile : null),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AuthTheme.accent, AuthTheme.accentLight],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AuthTheme.accent.withValues(alpha: 0.3),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: AuthTheme.cardWhite,
              backgroundImage: imageUrl != null
                  ? CachedNetworkImageProvider(imageUrl)
                  : null,
              child: imageUrl == null
                  ? Text(
                      initial,
                      style: GoogleFonts.poppins(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: AuthTheme.accent,
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    email,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
            ),
            if (profile != null)
              const Padding(
                padding: EdgeInsets.all(8),
                child: Icon(Iconsax.edit_2, color: Colors.white, size: 20),
              ),
          ],
        ),
      ),
    );
  }

  Widget _section(String title, List<Widget> children) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AuthTheme.textMuted,
              ),
            ),
          ),
          Material(
            color: AuthTheme.cardWhite,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(color: AuthTheme.borderColor),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(children: children),
          ),
        ],
      ),
    );
  }

  Widget _iconBox(IconData icon) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: AuthTheme.accent.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, size: 18, color: AuthTheme.accent),
    );
  }

  // [badge] > 0 shows a small number pill before the arrow (99+ when large).
  Widget _tile(
    IconData icon,
    String label,
    VoidCallback onTap, {
    int badge = 0,
  }) {
    return ListTile(
      onTap: onTap,
      leading: _iconBox(icon),
      title: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AuthTheme.textPrimary,
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (badge > 0) ...[
            Container(
              constraints: const BoxConstraints(minWidth: 22),
              height: 22,
              padding: const EdgeInsets.symmetric(horizontal: 7),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AuthTheme.accent,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Text(
                badge > 99 ? '99+' : '$badge',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 6),
          ],
          Icon(Icons.chevron_right_rounded, color: AuthTheme.textMuted),
        ],
      ),
    );
  }

  Widget _switchTile(
    IconData icon,
    String label,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return ListTile(
      leading: _iconBox(icon),
      title: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AuthTheme.textPrimary,
        ),
      ),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeThumbColor: AuthTheme.accent,
      ),
    );
  }
}
