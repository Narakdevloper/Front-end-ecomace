import 'package:ecomace_app/view/add_to_cart/order_success_screen.dart';
import 'package:ecomace_app/models/profile_model.dart';
import 'package:ecomace_app/providers/add_to_cart/cart_provider.dart';
import 'package:ecomace_app/providers/add_to_cart/order_provider.dart';
import 'package:ecomace_app/providers/auth/profile_provider.dart';
import 'package:ecomace_app/core/navigation/page_transitions.dart';
import 'package:ecomace_app/view/add_to_cart/widgets/cart_action.dart';
import 'package:ecomace_app/core/theme/auth_theme.dart';
import 'package:ecomace_app/view/profile_screen/addresses_screen.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  int? _selectedAddressId;
  final TextEditingController _noteCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<ProfileProvider>().fetchAddresses();
    });
  }

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  String _money(double v) => '\$${v.toStringAsFixed(2)}';

  Future<void> _placeOrder(int addressId) async {
    FocusScope.of(context).unfocus();

    final orders = context.read<OrderProvider>();
    final cart = context.read<CartProvider>();
    final navigator = Navigator.of(context);

    final order = await orders.placeOrder(
      addressId: addressId,
      note: _noteCtrl.text.trim(),
    );

    if (!mounted) return;

    if (order != null) {
      cart.fetchCart(); // the cart is empty on the server now
      navigator.pushReplacement(slideTo(OrderSuccessScreen(order: order)));
    } else {
      showCartSnack(
        context,
        orders.errorMessage ?? 'Could not place the order',
        error: true,
      );
      orders.clearError();
      cart.fetchCart(); // stock or prices may have changed — refresh
    }
  }

  @override
  Widget build(BuildContext context) {
    AuthTheme.bindTo(context);
    final cart = context.watch<CartProvider>();
    final profile = context.watch<ProfileProvider>();
    final placing = context.select<OrderProvider, bool>((p) => p.isPlacing);

    final addresses = profile.addresses;
    final selectedId = addresses.any((a) => a.id == _selectedAddressId)
        ? _selectedAddressId
        : (addresses.isNotEmpty ? addresses.first.id : null);

    final canPlace = selectedId != null && !cart.isEmpty && !placing;

    return Scaffold(
      backgroundColor: AuthTheme.scaffoldTint,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: AuthTheme.textPrimary,
        title: Text(
          'Checkout',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AuthTheme.textPrimary,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          _title('Delivery address'),
          _addressSection(profile, addresses, selectedId),
          const SizedBox(height: 22),
          _title('Payment method'),
          _paymentSection(),
          const SizedBox(height: 22),
          _title('Note (optional)'),
          TextField(
            controller: _noteCtrl,
            maxLines: 2,
            maxLength: 500,
            style: GoogleFonts.poppins(fontSize: 13),
            decoration: InputDecoration(
              hintText: 'Anything the seller should know?',
              hintStyle: GoogleFonts.poppins(
                fontSize: 13,
                color: AuthTheme.textMuted,
              ),
              filled: true,
              fillColor: AuthTheme.fieldFill,
              counterText: '',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 22),
          _title('Order summary'),
          _summaryCard(cart),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          decoration: BoxDecoration(
            color: AuthTheme.cardWhite,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            boxShadow: [
              BoxShadow(
                color: AuthTheme.accent.withValues(alpha: 0.08),
                blurRadius: 20,
                offset: const Offset(0, -6),
              ),
            ],
          ),
          child: Row(
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Total',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: AuthTheme.textMuted,
                    ),
                  ),
                  Text(
                    _money(cart.total),
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AuthTheme.accent,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 20),
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: canPlace ? () => _placeOrder(selectedId) : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AuthTheme.accent,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: AuthTheme.accent.withValues(
                        alpha: placing ? 0.8 : 0.35,
                      ),
                      disabledForegroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: placing
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.4,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            'Place order',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ───────────── sections ─────────────

  Widget _title(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 10),
      child: Text(
        text,
        style: GoogleFonts.poppins(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: AuthTheme.textPrimary,
        ),
      ),
    );
  }

  BoxDecoration _cardDecoration({bool selected = false}) {
    return BoxDecoration(
      color: AuthTheme.cardWhite,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(
        color: selected ? AuthTheme.accent : AuthTheme.borderColor,
        width: selected ? 1.6 : 1,
      ),
    );
  }

  Widget _addressSection(
    ProfileProvider profile,
    List<AddressModel> addresses,
    int? selectedId,
  ) {
    if (profile.isLoadingAddresses && addresses.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Center(
          child: CircularProgressIndicator(
            strokeWidth: 2.4,
            color: AuthTheme.accent,
          ),
        ),
      );
    }

    if (addresses.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: _cardDecoration(),
        child: Column(
          children: [
            Icon(Iconsax.location, size: 28, color: AuthTheme.accent),
            const SizedBox(height: 8),
            Text(
              'Add a delivery address to continue',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AuthTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () =>
                  Navigator.of(context).push(slideTo(const AddressesScreen())),
              child: const Text('Add address'),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        for (final a in addresses) ...[
          GestureDetector(
            onTap: () => setState(() => _selectedAddressId = a.id),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.all(14),
              decoration: _cardDecoration(selected: a.id == selectedId),
              child: Row(
                children: [
                  Icon(Iconsax.location, size: 20, color: AuthTheme.accent),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          a.street,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AuthTheme.textPrimary,
                          ),
                        ),
                        Text(
                          a.city,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: AuthTheme.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    a.id == selectedId
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color: a.id == selectedId
                        ? AuthTheme.accent
                        : AuthTheme.textMuted,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () =>
                Navigator.of(context).push(slideTo(const AddressesScreen())),
            icon: const Icon(Iconsax.add, size: 16),
            label: const Text('Add or edit addresses'),
          ),
        ),
      ],
    );
  }

  Widget _paymentSection() {
    return Column(
      children: [
        // Cash on delivery — the only method for now.
        Container(
          padding: const EdgeInsets.all(14),
          decoration: _cardDecoration(selected: true),
          child: Row(
            children: [
              Icon(Iconsax.money, size: 22, color: AuthTheme.accent),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Cash on delivery',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AuthTheme.textPrimary,
                      ),
                    ),
                    Text(
                      'Pay when your order arrives',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AuthTheme.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.check_circle_rounded, color: AuthTheme.accent),
            ],
          ),
        ),
        const SizedBox(height: 10),
        // ABA PayWay — placeholder until the integration exists.
        Opacity(
          opacity: 0.55,
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: _cardDecoration(),
            child: Row(
              children: [
                Icon(Iconsax.card, size: 22, color: AuthTheme.textMuted),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'ABA PayWay (KHQR / card)',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AuthTheme.textPrimary,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AuthTheme.fieldFill,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Coming soon',
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: AuthTheme.textMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _summaryCard(CartProvider cart) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _cardDecoration(),
      child: Column(
        children: [
          for (final item in cart.items)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${item.quantity} × ${item.product.name}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 12.5,
                        color: AuthTheme.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _money(item.lineTotal),
                    style: GoogleFonts.poppins(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: AuthTheme.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          Divider(color: AuthTheme.borderColor, height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AuthTheme.textPrimary,
                ),
              ),
              Text(
                _money(cart.total),
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AuthTheme.accent,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
