import 'dart:math' as math;

import 'package:ecomace_app/core/navigation/page_transitions.dart';
import 'package:ecomace_app/core/theme/auth_theme.dart';
import 'package:ecomace_app/services/onboarding/onboarding_storage.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.next});

  /// Screen to open when the user taps Skip / Get Started
  /// (normally `MainNavigation()`).
  final Widget next;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

// ───────────────────────────── content ─────────────────────────────

class _OnboardingPage {
  const _OnboardingPage({
    required this.title,
    required this.description,
    required this.mainIcon,
    required this.chipIcons,
  });

  final String title;
  final String description;
  final IconData mainIcon; // big icon on the centre card
  final List<IconData> chipIcons; // 3 small floating icons around it
}

const List<_OnboardingPage> _pages = [
  _OnboardingPage(
    title: 'Easy Shopping',
    description: 'Browse hundreds of products, find what you love and add it to your cart in a few taps.',
    mainIcon: Icons.storefront_rounded,
    chipIcons: [
      Icons.shopping_bag_rounded,
      Icons.favorite_rounded,
      Icons.star_rounded,
    ],
  ),
  _OnboardingPage(
    title: 'Secure Payment',
    description: 'Order with confidence. Pay in cash on delivery today, with more payment options coming soon.',
    mainIcon: Icons.credit_card_rounded,
    chipIcons: [
      Icons.verified_user_rounded,
      Icons.lock_rounded,
      Icons.attach_money_rounded,
    ],
  ),
  _OnboardingPage(
    title: 'Quick Delivery',
    description: 'Get your order delivered to your door and review all your orders anytime.',
    mainIcon: Icons.local_shipping_rounded,
    chipIcons: [
      Icons.inventory_2_rounded,
      Icons.location_on_rounded,
      Icons.schedule_rounded,
    ],
  ),
];

// ───────────────────────────── screen ─────────────────────────────

class _OnboardingScreenState extends State<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  final PageController _controller = PageController();

  // Drives the gentle up/down floating of the illustration icons.
  late final AnimationController _float = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  )..repeat(reverse: true);

  int _index = 0;
  bool _finishing = false;

  @override
  void dispose() {
    _controller.dispose();
    _float.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    if (_finishing) return;
    _finishing = true;

    await OnboardingStorage.markSeen();
    if (!mounted) return;

    Navigator.of(context).pushReplacement(slideTo(widget.next));
  }

  void _next() {
    if (_index == _pages.length - 1) {
      _finish();
      return;
    }
    _controller.nextPage(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    AuthTheme.bindTo(context);
    final isLast = _index == _pages.length - 1;

    return Scaffold(
      backgroundColor: AuthTheme.scaffoldTint,
      body: Container(
        decoration: BoxDecoration(gradient: AuthTheme.backgroundGradient),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: _pages.length,
                  onPageChanged: (i) => setState(() => _index = i),
                  itemBuilder: (context, i) => _PageContent(
                    page: _pages[i],
                    index: i,
                    controller: _controller,
                    float: _float,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(28, 8, 28, 24),
                child: Row(
                  children: [
                    _dots(),
                    const Spacer(),
                    if (!isLast)
                      TextButton(
                        onPressed: _finish,
                        child: Text(
                          'Skip',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AuthTheme.textMuted,
                          ),
                        ),
                      ),
                    const SizedBox(width: 8),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      child: isLast ? _startButton() : _nextButton(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dots() {
    return Row(
      children: List.generate(_pages.length, (i) {
        final active = i == _index;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          margin: const EdgeInsets.only(right: 6),
          width: active ? 24 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: active
                ? AuthTheme.accent
                : AuthTheme.accent.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(8),
          ),
        );
      }),
    );
  }

  Widget _nextButton() {
    return Material(
      key: const ValueKey('next'),
      color: Colors.transparent,
      child: InkWell(
        onTap: _next,
        customBorder: const CircleBorder(),
        child: Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AuthTheme.accent, AuthTheme.accentLight],
            ),
            boxShadow: [
              BoxShadow(
                color: AuthTheme.accent.withValues(alpha: 0.35),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: const Icon(Icons.arrow_forward_rounded, color: Colors.white),
        ),
      ),
    );
  }

  Widget _startButton() {
    return SizedBox(
      key: const ValueKey('start'),
      height: 52,
      child: ElevatedButton(
        onPressed: _finish,
        style: ElevatedButton.styleFrom(
          backgroundColor: AuthTheme.accent,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 28),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26),
          ),
        ),
        child: Text(
          'Get Started',
          style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

// ───────────────────────────── one page ─────────────────────────────

class _PageContent extends StatelessWidget {
  const _PageContent({
    required this.page,
    required this.index,
    required this.controller,
    required this.float,
  });

  final _OnboardingPage page;
  final int index;
  final PageController controller;
  final Animation<double> float;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        // Current scroll position (falls back to the start page before the
        // PageView has been laid out).
        double position = controller.initialPage.toDouble();
        if (controller.hasClients && controller.position.haveDimensions) {
          position = controller.page ?? position;
        }

        // delta: -1 (page is to the left) .. 0 (centred) .. 1 (to the right)
        final delta = (position - index).clamp(-1.0, 1.0);
        final centred = 1 - delta.abs(); // 1 when fully visible

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Illustration slides a bit faster and scales/fades in.
              Opacity(
                opacity: centred.clamp(0.0, 1.0),
                child: Transform.translate(
                  offset: Offset(delta * -60, 0),
                  child: Transform.scale(
                    scale: 0.85 + 0.15 * centred,
                    child: _Illustration(page: page, float: float),
                  ),
                ),
              ),
              const SizedBox(height: 36),
              Opacity(
                opacity: centred.clamp(0.0, 1.0),
                child: Transform.translate(
                  offset: Offset(delta * -30, 0),
                  child: Column(
                    children: [
                      Text(
                        page.title,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: AuthTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        page.description,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          height: 1.65,
                          color: AuthTheme.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ───────────────────────────── illustration ─────────────────────────────
// Drawn with plain widgets (no image assets): a soft blob, a centre "app card"
// and three floating icon chips. It is laid out on a 300×300 canvas and scaled
// down on small screens by FittedBox.

class _Illustration extends StatelessWidget {
  const _Illustration({required this.page, required this.float});

  final _OnboardingPage page;
  final Animation<double> float;

  @override
  Widget build(BuildContext context) {
    final side = math.min(MediaQuery.of(context).size.height * 0.36, 300.0);

    return SizedBox(
      width: side,
      height: side,
      child: FittedBox(
        child: SizedBox(
          width: 300,
          height: 300,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // soft background blob
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AuthTheme.accent.withValues(alpha: 0.16),
                        AuthTheme.accentLight.withValues(alpha: 0.05),
                      ],
                    ),
                  ),
                ),
              ),
              // small decorative dots
              Positioned(
                right: 18,
                top: 26,
                child: _dot(46, AuthTheme.accentLight.withValues(alpha: 0.22)),
              ),
              Positioned(
                left: 16,
                bottom: 58,
                child: _dot(26, AuthTheme.accent.withValues(alpha: 0.14)),
              ),
              Positioned(
                right: 60,
                bottom: 18,
                child: _dot(12, AuthTheme.accent.withValues(alpha: 0.25)),
              ),

              // centre "app card"
              Center(
                child: _floating(phase: 0.0, amplitude: 4, child: _card()),
              ),

              // floating chips
              Positioned(
                left: 0,
                top: 64,
                child: _floating(phase: 0.25, child: _chip(page.chipIcons[0])),
              ),
              Positioned(
                right: -4,
                top: 112,
                child: _floating(phase: 0.55, child: _chip(page.chipIcons[1])),
              ),
              Positioned(
                left: 38,
                bottom: 26,
                child: _floating(phase: 0.85, child: _chip(page.chipIcons[2])),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dot(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }

  Widget _floating({
    required Widget child,
    required double phase,
    double amplitude = 7,
  }) {
    return AnimatedBuilder(
      animation: float,
      child: child,
      builder: (context, child) {
        final dy = math.sin((float.value + phase) * 2 * math.pi) * amplitude;
        return Transform.translate(offset: Offset(0, dy), child: child);
      },
    );
  }

  Widget _card() {
    return Container(
      width: 164,
      height: 196,
      decoration: BoxDecoration(
        color: AuthTheme.cardWhite,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: AuthTheme.accent.withValues(alpha: 0.2),
            blurRadius: 36,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 82,
            height: 82,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AuthTheme.accent, AuthTheme.accentLight],
              ),
            ),
            child: Icon(page.mainIcon, size: 42, color: Colors.white),
          ),
          const SizedBox(height: 20),
          _bar(104),
          const SizedBox(height: 8),
          _bar(78),
          const SizedBox(height: 8),
          _bar(54),
        ],
      ),
    );
  }

  Widget _bar(double width) {
    return Container(
      width: width,
      height: 8,
      decoration: BoxDecoration(
        color: AuthTheme.fieldFill,
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }

  Widget _chip(IconData icon) {
    return Container(
      width: 54,
      height: 54,
      decoration: BoxDecoration(
        color: AuthTheme.cardWhite,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AuthTheme.accent.withValues(alpha: 0.18),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Icon(icon, size: 26, color: AuthTheme.accent),
    );
  }
}
