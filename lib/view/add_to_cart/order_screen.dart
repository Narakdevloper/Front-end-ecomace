import 'package:ecomace_app/models/order_model.dart';
import 'package:ecomace_app/providers/add_to_cart/order_provider.dart';
import 'package:ecomace_app/core/theme/auth_theme.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !context.read<OrderProvider>().hasLoaded) {
        context.read<OrderProvider>().fetchOrders();
      }
    });
  }

  String _money(double v) => '\$${v.toStringAsFixed(2)}';

  String _date(DateTime? d) {
    if (d == null) return '';
    final h = d.hour.toString().padLeft(2, '0');
    final m = d.minute.toString().padLeft(2, '0');
    return '${d.day}/${d.month}/${d.year}  $h:$m';
  }

  String _statusLabel(String s) =>
      s.isEmpty ? 'Pending' : s[0].toUpperCase() + s.substring(1).toLowerCase();

  Color _statusColor(String s) {
    switch (s.toLowerCase()) {
      case 'paid':
      case 'delivered':
      case 'completed':
        return Colors.green.shade600;
      case 'processing':
      case 'shipped':
        return Colors.blue.shade600;
      case 'cancelled':
      case 'canceled':
        return Colors.red.shade500;
      default:
        return Colors.amber.shade800; // pending
    }
  }

  String _paymentLabel(String m) =>
      m.toLowerCase() == 'cod' ? 'Cash on delivery' : m.toUpperCase();

  @override
  Widget build(BuildContext context) {
    AuthTheme.bindTo(context);
    final provider = context.watch<OrderProvider>();
    final orders = provider.orders;

    Widget body;
    if (provider.isLoading && orders.isEmpty) {
      body = Center(child: CircularProgressIndicator(color: AuthTheme.accent));
    } else if (orders.isEmpty && provider.errorMessage != null) {
      body = _message(
        icon: Icons.cloud_off_rounded,
        title: provider.errorMessage!,
        action: TextButton(
          onPressed: () => context.read<OrderProvider>().fetchOrders(),
          child: const Text('Retry'),
        ),
      );
    } else if (orders.isEmpty) {
      body = _message(
        icon: Iconsax.box,
        title: 'No orders yet',
        subtitle: 'Your orders will show up here.',
      );
    } else {
      body = RefreshIndicator(
        color: AuthTheme.accent,
        onRefresh: () => context.read<OrderProvider>().fetchOrders(),
        child: ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          itemCount: orders.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (_, i) => _orderCard(orders[i]),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AuthTheme.scaffoldTint,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: AuthTheme.textPrimary,
        title: Text(
          'My orders',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AuthTheme.textPrimary,
          ),
        ),
      ),
      body: body,
    );
  }

  Widget _orderCard(OrderModel order) {
    final color = _statusColor(order.status);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AuthTheme.cardWhite,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AuthTheme.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Order #${order.id}',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AuthTheme.textPrimary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _statusLabel(order.status),
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            _date(order.createdAt),
            style: GoogleFonts.poppins(
              fontSize: 11,
              color: AuthTheme.textMuted,
            ),
          ),
          Divider(color: AuthTheme.borderColor, height: 20),
          for (final item in order.items)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${item.quantity} × ${item.productName}',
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
                      color: AuthTheme.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          if (order.addressText != null && order.addressText!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Iconsax.location, size: 14, color: AuthTheme.textMuted),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    order.addressText!,
                    style: GoogleFonts.poppins(
                      fontSize: 11.5,
                      color: AuthTheme.textMuted,
                    ),
                  ),
                ),
              ],
            ),
          ],
          Divider(color: AuthTheme.borderColor, height: 20),
          Row(
            children: [
              Expanded(
                child: Text(
                  _paymentLabel(order.paymentMethod),
                  style: GoogleFonts.poppins(
                    fontSize: 11.5,
                    color: AuthTheme.textMuted,
                  ),
                ),
              ),
              Text(
                _money(order.totalAmount),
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

  Widget _message({
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? action,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: AuthTheme.accent.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 32, color: AuthTheme.accent),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AuthTheme.textPrimary,
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: AuthTheme.textMuted,
                ),
              ),
            ],
            if (action != null) ...[const SizedBox(height: 8), action],
          ],
        ),
      ),
    );
  }
}
