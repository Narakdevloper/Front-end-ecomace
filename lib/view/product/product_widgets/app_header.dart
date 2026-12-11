import 'package:cached_network_image/cached_network_image.dart';
import 'package:ecomace_app/core/theme/auth_theme.dart';
import 'package:ecomace_app/providers/auth/auth_provider.dart';
import 'package:ecomace_app/providers/auth/profile_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:provider/provider.dart';

class AppHeader extends StatelessWidget {
  const AppHeader({
    super.key,
    this.onSearchTap,
    this.onOrderTap,
    this.onProfileTap,
    this.orderCount,
    this.profileImageUrl,
    this.brandName = "Let's shop!",
  });

  final VoidCallback? onSearchTap;
  final VoidCallback? onOrderTap;
  final VoidCallback? onProfileTap;
  final int? orderCount;
  final String? profileImageUrl;
  final String brandName;

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = context.watch<AuthProvider>().token != null;
    final profile = context.watch<ProfileProvider>();

    if (isLoggedIn && profile.shouldLoad) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.read<ProfileProvider>().fetchProfile();
      });
    }

    final avatarUrl = profileImageUrl ?? profile.profile?.imageUrl;

    return SizedBox(
      height: 44,
      child: Row(
        children: [
          Expanded(
            child: _Brand(
              brandName: brandName.isEmpty ? "Let's shop!" : brandName,
              userName: profile.profile?.name,
              imageUrl: avatarUrl,
              onTap: onProfileTap,
            ),
          ),
          _CircleIconButton(
            icon: Icons.search_rounded,
            onTap: onSearchTap,
            semanticLabel: 'Search',
          ),
          const SizedBox(width: 10),
          _CircleIconButton(
            icon: Iconsax.box,
            onTap: onOrderTap,
            badgeCount: orderCount,
            semanticLabel: 'My orders',
          ),
        ],
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand({
    required this.brandName,
    this.userName,
    this.imageUrl,
    this.onTap,
  });

  final String brandName;
  final String? userName;
  final String? imageUrl;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final name = userName?.trim();
    final greeting = name == null || name.isEmpty
        ? 'Hello there'
        : 'Hello, $name';

    return Row(
      children: [
        _ProfileAvatar(imageUrl: imageUrl, onTap: onTap),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                greeting,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AuthTheme.subheading.copyWith(
                  fontSize: 11,
                  fontWeight: FontWeight.w400,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                brandName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AuthTheme.heading.copyWith(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.3,
                  height: 1.1,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({
    this.icon,
    this.iconAsset,
    required this.semanticLabel,
    this.onTap,
    this.badgeCount,
  }) : assert(
         icon != null || iconAsset != null,
         'ត្រូវផ្តល់ icon ឬ iconAsset យ៉ាងហោចណាស់មួយ',
       );

  final IconData? icon;
  final String? iconAsset;
  final String semanticLabel;
  final VoidCallback? onTap;
  final int? badgeCount;

  @override
  Widget build(BuildContext context) {
    final hasBadge = (badgeCount ?? 0) > 0;

    return Semantics(
      button: true,
      label: semanticLabel,
      child: Material(
        color: AuthTheme.fieldFill,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 40,
            height: 40,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Center(
                  child: iconAsset != null
                      ? Image.asset(iconAsset!, width: 20, height: 20)
                      : Icon(icon, size: 20, color: AuthTheme.textPrimary),
                ),
                if (hasBadge)
                  Positioned(
                    top: -2,
                    right: -2,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 1,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      decoration: BoxDecoration(
                        color: AuthTheme.accent,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AuthTheme.cardWhite,
                          width: 1.5,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        badgeCount! > 9 ? '9+' : '$badgeCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          height: 1,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Circular profile/avatar action.
class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar({this.imageUrl, this.onTap});

  final String? imageUrl;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final hasImage = imageUrl != null && imageUrl!.isNotEmpty;

    return Semantics(
      button: true,
      label: 'Profile',
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Container(
          width: 44,
          height: 44,
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AuthTheme.accentLight, width: 1.5),
          ),
          child: ClipOval(
            child: hasImage
                ? CachedNetworkImage(
                    imageUrl: imageUrl!,
                    fit: BoxFit.cover,
                    placeholder: (_, __) =>
                        Container(color: AuthTheme.fieldFill),
                    errorWidget: (_, __, ___) => _placeholder(),
                  )
                : _placeholder(),
          ),
        ),
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      color: AuthTheme.fieldFill,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(9),
      child: SvgPicture.asset(
        'lib/images/download (1).svg',
        fit: BoxFit.contain,
      ),
    );
  }
}
