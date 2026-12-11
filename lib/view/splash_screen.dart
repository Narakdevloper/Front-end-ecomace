import 'package:ecomace_app/providers/auth/auth_provider.dart';
import 'package:ecomace_app/view/bottom_navigationbar.dart';

import 'package:ecomace_app/view/auth_screen/login_screen.dart';
import 'package:ecomace_app/core/theme/auth_theme.dart';
import 'package:ecomace_app/services/onboarding/onboarding_storage.dart';
import 'package:ecomace_app/view/onboarding/onboarding_screen.dart';
import 'package:flutter_svg/svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);

    _scaleAnimation = Tween<double>(
      begin: 0.85,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));

    _controller.forward();
    _checkAuth();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _checkAuth() async {
    final authProvider = context.read<AuthProvider>();

    // Run everything in parallel so the splash still lasts ~1.4s, not longer.
    final seenOnboardingFuture = OnboardingStorage.hasSeen();
    await Future.wait([
      authProvider.tryAutoLogin(),
      seenOnboardingFuture,
      Future.delayed(const Duration(milliseconds: 1400)),
    ]);
    final seenOnboarding = await seenOnboardingFuture;

    if (!mounted) return;

    if (authProvider.status == AuthStatus.authenticated) {
      // Already signed in -> straight to the app (no onboarding).
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const MainNavigation()),
      );
    } else if (!seenOnboarding) {
      // First launch -> onboarding, then the login screen.
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => const OnboardingScreen(next: LoginScreen()),
        ),
      );
    } else {
      Navigator.of(
        context,
      ).pushReplacement(MaterialPageRoute(builder: (_) => const LoginScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    AuthTheme.bindTo(context);
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: AuthTheme.backgroundGradient),
        child: Center(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: ScaleTransition(
              scale: _scaleAnimation,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: AuthTheme.orbGradient,
                      boxShadow: [
                        BoxShadow(
                          color: AuthTheme.accent.withAlpha(40),
                          blurRadius: 30,
                          spreadRadius: 4,
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: SvgPicture.asset('lib/images/download (1).svg'),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text('SabayTinh', style: AuthTheme.heading),
                  const SizedBox(height: 8),
                  Text(
                    'Your marketplace, simplified',
                    style: AuthTheme.subheading,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
