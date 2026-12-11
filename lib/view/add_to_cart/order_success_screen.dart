import 'package:ecomace_app/view/add_to_cart/order_screen.dart';
import 'package:ecomace_app/models/order_model.dart';
import 'package:ecomace_app/core/navigation/page_transitions.dart';
import 'package:ecomace_app/core/theme/auth_theme.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

class OrderSuccessScreen extends StatelessWidget {
  const OrderSuccessScreen({super.key, required this.order});

  final OrderModel order;

  @override
  Widget build(BuildContext context) {
    AuthTheme.bindTo(context);
    return Scaffold(
      backgroundColor: AuthTheme.scaffoldTint,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.check_rounded,
                  size: 52,
                  color: Colors.green.shade600,
                ),
              ),
              const SizedBox(height: 22),
              Text(
                'Order placed!',
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AuthTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Order #${order.id}',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AuthTheme.accent,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Please prepare \$${order.totalAmount.toStringAsFixed(2)} in cash.\nYou pay when your order arrives.',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  height: 1.6,
                  color: AuthTheme.textMuted,
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () =>
                      Navigator.of(context)
                          .pushReplacement(slideTo(const OrdersScreen())),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AuthTheme.accent,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    'View my orders',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () =>
                    Navigator.of(context).popUntil((route) => route.isFirst),
                child: Text(
                  'Continue shopping',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    color: AuthTheme.accent,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
