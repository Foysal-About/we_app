import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../widgets/common.dart';

class HelpPage extends StatelessWidget {
  const HelpPage({super.key});

  static const _faqs = [
    (
      'How do I place an order?',
      'Open a product, choose a quantity and tap Add to cart. In the cart, review the summary and tap Place Order, then pick a payment method.',
    ),
    (
      'Which payment methods can I use?',
      'Credit/debit card, bKash, Rocket, Nagad, Cash On Delivery and bank deposit are all available at checkout.',
    ),
    (
      'How can I track my order?',
      'Go to Profile → My orders and tap Details on any order to see its progress from Order Confirmed to Delivered.',
    ),
    (
      'Can I use a promo code?',
      'Yes. Enter it in the Promo code box in your cart and tap Apply. The discount shows in your order summary.',
    ),
    (
      'How do I save a product for later?',
      'Tap the heart on any product. Everything you save appears in the Favourites tab.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GlassHeaderColumn(
        children: [
          const PageHeader(title: 'Support'),
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                Sp.page,
                PageHeader.heightOf(context) + Sp.x2,
                Sp.page,
                MediaQuery.paddingOf(context).bottom + Sp.x6,
              ),
              children: [
                const FormSectionHeader(
                  title: 'Help & Support',
                  subtitle:
                      'Contact our team or browse answers to common questions.',
                ),
                Row(
                  children: [
                    for (var i = 0; i < 3; i++) ...[
                      if (i > 0) const SizedBox(width: Sp.x3),
                      Expanded(
                        child: _Contact(
                          icon: const [
                            Icons.phone_outlined,
                            Icons.chat_bubble_outline_rounded,
                            Icons.mail_outline_rounded,
                          ][i],
                          label: const ['Call', 'Chat', 'Email'][i],
                          color: const [kBrandGreen, kAccent, kInfo][i],
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: Sp.x6),
                Text(
                  'Frequently asked',
                  style: urbanist(18, weight: FontWeight.w800, color: kInk),
                ),
                const SizedBox(height: Sp.x3),
                for (final f in _faqs)
                  Padding(
                    padding: const EdgeInsets.only(bottom: Sp.x3),
                    child: SurfaceCard(
                      padding: EdgeInsets.zero,
                      child: Theme(
                        data: Theme.of(
                          context,
                        ).copyWith(dividerColor: Colors.transparent),
                        child: ExpansionTile(
                          tilePadding: const EdgeInsets.symmetric(
                            horizontal: Sp.x4,
                          ),
                          childrenPadding: const EdgeInsets.fromLTRB(
                            Sp.x4,
                            0,
                            Sp.x4,
                            Sp.x4,
                          ),
                          expandedAlignment: Alignment.centerLeft,
                          shape: const RoundedRectangleBorder(),
                          collapsedShape: const RoundedRectangleBorder(),
                          title: Text(
                            f.$1,
                            style: dm(14, weight: FontWeight.w700, color: kInk),
                          ),
                          children: [
                            Text(
                              f.$2,
                              style: dm(13, color: kMuted, height: 1.45),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Contact extends StatelessWidget {
  const _Contact({
    required this.icon,
    required this.label,
    required this.color,
  });
  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      onTap: () => toast(context, '$label support is not part of this demo'),
      padding: EdgeInsets.zero,
      child: SizedBox(
        height: 88,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(height: Sp.x2),
            Text(
              label,
              style: dm(13, weight: FontWeight.w700, color: kInk),
            ),
          ],
        ),
      ),
    );
  }
}
