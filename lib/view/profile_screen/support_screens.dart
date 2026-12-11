import 'package:ecomace_app/core/theme/auth_theme.dart';
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class HelpCenterScreen extends StatelessWidget {
  const HelpCenterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    AuthTheme.bindTo(context);
    return Scaffold(
      backgroundColor: AuthTheme.scaffoldTint,
      appBar: AppBar(title: const Text('Help center')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'How can we help?',
            style: AuthTheme.heading.copyWith(fontSize: 21),
          ),
          const SizedBox(height: 6),
          Text(
            'Browse answers to common questions about shopping in the app.',
            style: AuthTheme.subheading,
          ),
          const SizedBox(height: 18),
          _question(
            'How do I place an order?',
            'Add products to your cart, continue to checkout, choose a delivery address, and confirm your order.',
          ),
          _question(
            'Where can I see my orders?',
            'Open Profile and tap My orders to see order status, items, and totals.',
          ),
          _question(
            'How do I save a product?',
            'Tap the heart on a product. You can find saved products in Favorites.',
          ),
          _question(
            'How do I update my address?',
            'Open Profile, choose My addresses, and add or remove an address.',
          ),
          const SizedBox(height: 12),
          Card(
            color: AuthTheme.cardWhite,
            child: ListTile(
              leading: Icon(Iconsax.message_question, color: AuthTheme.accent),
              title: Text('Need more help?', style: AuthTheme.body),
              subtitle: Text(
                'Contact the store using the support details provided by the store owner.',
                style: AuthTheme.subheading.copyWith(fontSize: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _question(String question, String answer) {
    return Card(
      color: AuthTheme.cardWhite,
      margin: const EdgeInsets.only(bottom: 8),
      child: ExpansionTile(
        title: Text(question, style: AuthTheme.body),
        iconColor: AuthTheme.accent,
        collapsedIconColor: AuthTheme.textMuted,
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(answer, style: AuthTheme.subheading),
          ),
        ],
      ),
    );
  }
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    AuthTheme.bindTo(context);
    return Scaffold(
      backgroundColor: AuthTheme.scaffoldTint,
      appBar: AppBar(title: const Text('About')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const SizedBox(height: 28),
          Center(
            child: Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                gradient: AuthTheme.orbGradient,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(
                Iconsax.shopping_bag,
                color: Colors.white,
                size: 38,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: Text(
              'Ecomace',
              style: AuthTheme.heading.copyWith(fontSize: 24),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              'Discover products, save favorites, and manage your orders in one place.',
              textAlign: TextAlign.center,
              style: AuthTheme.subheading,
            ),
          ),
          const SizedBox(height: 28),
          Card(
            color: AuthTheme.cardWhite,
            child: ListTile(
              title: Text('App version', style: AuthTheme.body),
              trailing: Text('1.0.0', style: AuthTheme.subheading),
            ),
          ),
        ],
      ),
    );
  }
}
