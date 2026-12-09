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
            child: ContentWidth(
              maxWidth: 640,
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
                            caption: const [
                              '09612-345678',
                              '9am – 9pm',
                              'Reply in 24h',
                            ][i],
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: Sp.x6),
                  Text(
                    'Frequently asked',
                    style: urbanist(18, weight: FontWeight.w700, color: kInk),
                  ),
                  const SizedBox(height: Sp.x3),
                  SurfaceCard(
                    padding: EdgeInsets.zero,
                    radius: Rd.xl,
                    child: Column(
                      children: [
                        for (final f in _faqs)
                          Theme(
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
                                style: dm(
                                  15,
                                  weight: FontWeight.w600,
                                  color: kInk,
                                ),
                              ),
                              children: [
                                Text(
                                  f.$2,
                                  style: dm(13, color: kMuted, height: 1.45),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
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
    required this.caption,
  });
  final IconData icon;
  final String label;
  final String caption;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      onTap: () => toast(context, '$label support is not part of this demo'),
      padding: EdgeInsets.zero,
      child: SizedBox(
        height: 108,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: const BoxDecoration(
                color: kSurfaceMuted,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: kInk, size: 20),
            ),
            const SizedBox(height: Sp.x2),
            Text(
              label,
              style: dm(14, weight: FontWeight.w600, color: kInk),
            ),
            Text(caption, style: dm(11, color: kSubtle)),
          ],
        ),
      ),
    );
  }
}
