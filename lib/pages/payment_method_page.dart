import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_state.dart';
import '../core/ssl_payment.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import '../widgets/sheets.dart';
import 'addresses_page.dart';
import 'order_success_page.dart';

/// Online payment goes through SSLCommerz; cash stays for site deliveries.
enum PayMethod { ssl, cod }

class PaymentMethodPage extends StatefulWidget {
  const PaymentMethodPage({super.key});

  @override
  State<PaymentMethodPage> createState() => _PaymentMethodPageState();
}

class _PaymentMethodPageState extends State<PaymentMethodPage> {
  PayMethod _method = PayMethod.ssl;
  bool _busy = false;

  void _pickAddress(BuildContext context) {
    if (app.addresses.length < 2) {
      Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => const AddressesPage()));
      return;
    }
    showDragSheet<void>(
      context,
      title: 'Deliver to',
      subtitle: 'Pick a saved delivery site or add a new one',
      child: Column(
        children: [
          for (final a in app.addresses)
            Padding(
              padding: const EdgeInsets.only(bottom: Sp.x2),
              child: SheetEntryRow(
                icon: a.label == 'Office'
                    ? Icons.business_outlined
                    : a.label == 'Home'
                    ? Icons.home_outlined
                    : a.label == 'Site'
                    ? Icons.construction_outlined
                    : Icons.place_outlined,
                title: a.label,
                subtitle: a.line,
                selected: app.defaultAddress?.id == a.id,
                onTap: () {
                  app.setDefaultAddress(a.id);
                  Navigator.of(context).pop();
                },
              ),
            ),
          const SizedBox(height: Sp.x1),
          Align(
            alignment: Alignment.centerLeft,
            child: Builder(
              builder: (ctx) => TextButton.icon(
                onPressed: () => closeSheetThen(ctx, () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const AddressesPage()),
                  );
                }),
                icon: const Icon(Icons.edit_location_alt_outlined, size: 18),
                label: Text(
                  'Manage addresses',
                  style: dm(13, weight: FontWeight.w600),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _finish(String payment) {
    final addr = app.defaultAddress;
    final order = app.placeOrder(
      payment: payment,
      address: addr == null ? '' : '${addr.name}, ${addr.line}',
    );
    if (order == null) {
      Navigator.of(context).pop();
      return;
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => OrderSuccessPage(order: order)),
    );
  }

  Future<void> _pay() async {
    if (_method == PayMethod.cod) return _finish('Cash On Delivery');
    if (!sslSupported) {
      toast(context, 'SSLCommerz works on Android and iOS only.');
      return;
    }
    setState(() => _busy = true);
    final r = await payWithSslCommerz(
      amount: double.parse(app.total.toStringAsFixed(2)),
      items: app.cartCount,
      customerName: app.name.isEmpty ? 'Customer' : app.name,
      // shortcut: login has no validation, so email may be empty; collect a
      // real one at sign-up before going live.
      customerEmail: app.email.contains('@') ? app.email : 'customer@we.com.bd',
      address: app.defaultAddress,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    switch (r.status) {
      case SslStatus.paid:
        final via = r.method == null || r.method!.isEmpty
            ? ''
            : ' · ${r.method!.split('-').first}';
        _finish('SSLCommerz$via');
      case SslStatus.cancelled:
        toast(context, 'Payment cancelled. Your cart is unchanged.');
      case SslStatus.failed:
        toast(
          context,
          'Payment failed. Please try again or pick another method.',
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      body: ListenableBuilder(
        listenable: app,
        builder: (context, _) => GlassHeaderColumn(
          children: [
            const PageHeader(title: 'Checkout'),
            const CheckoutSteps(current: 1),
            Expanded(
              child: Stack(
                children: [
                  ContentWidth(
                    maxWidth: 640,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(
                        Sp.page,
                        0,
                        Sp.page,
                        130,
                      ),
                      children: [
                        const GlassInsetSpacer(),
                        const FormSectionHeader(
                          title: 'Select Payment Method',
                          topSpacing: Sp.x2,
                          bottomSpacing: Sp.x3,
                        ),
                        _AddressCard(onChange: () => _pickAddress(context)),
                        const SizedBox(height: Sp.x5),
                        const _Heading('Pay online'),
                        _Option(
                          selected: _method == PayMethod.ssl,
                          onTap: () => setState(() => _method = PayMethod.ssl),
                          leading: const _IconTile(
                            Icons.verified_user_outlined,
                          ),
                          title: 'SSLCommerz',
                          subtitle: 'Cards, mobile wallets and net banking',
                          detail: _method == PayMethod.ssl
                              ? const _SslMethods()
                              : null,
                        ),
                        const SizedBox(height: Sp.x4),
                        const _Heading('Pay later'),
                        _Option(
                          selected: _method == PayMethod.cod,
                          onTap: () => setState(() => _method = PayMethod.cod),
                          leading: const _IconTile(Icons.payments_outlined),
                          title: 'Cash On Delivery',
                          subtitle:
                              'Pay upon delivery at your site or doorstep.',
                        ),
                        const SizedBox(height: Sp.x4),
                        const _Heading('Summary'),
                        const _OrderSummary(),
                        const SizedBox(height: Sp.x4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.lock_outline_rounded,
                              size: 15,
                              color: kSubtle,
                            ),
                            const SizedBox(width: Sp.x2),
                            Flexible(
                              child: Text(
                                SslConfig.live
                                    ? 'Online payments are secured by SSLCommerz.'
                                    : 'SSLCommerz sandbox — no real money is charged.',
                                style: dm(12, color: kSubtle),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    left: Sp.x4,
                    right: Sp.x4,
                    bottom: bottom < 12 ? 12 : bottom,
                    child: ContentWidth(
                      maxWidth: 640,
                      child: GlassPanel(
                        radius: Rd.xxl,
                        opacity: 0.86,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(
                            Sp.x5,
                            Sp.x3,
                            Sp.x3,
                            Sp.x3,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Total due',
                                      style: dm(
                                        12,
                                        weight: FontWeight.w600,
                                        color: kMuted,
                                      ),
                                    ),
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        app.totalText,
                                        style: AppText.price(20, color: kInk),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: Sp.x3),
                              PrimaryButton(
                                label: _busy ? 'Processing…' : 'Make Payment',
                                icon: Icons.lock_outline_rounded,
                                color: kBrandGreen,
                                onTap: _busy ? null : _pay,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: Sp.x3, left: Sp.x1),
    child: Text(
      text,
      style: urbanist(16, weight: FontWeight.w700, color: kInk),
    ),
  );
}

class _IconTile extends StatelessWidget {
  const _IconTile(this.icon);
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    width: 44,
    height: 44,
    decoration: BoxDecoration(
      color: kSurfaceMuted,
      borderRadius: BorderRadius.circular(Rd.md),
    ),
    child: Icon(icon, size: 22, color: kInk),
  );
}

class _Option extends StatelessWidget {
  const _Option({
    required this.selected,
    required this.onTap,
    required this.leading,
    required this.title,
    this.subtitle,
    this.detail,
  });

  final bool selected;
  final VoidCallback onTap;
  final Widget leading;
  final String title;
  final String? subtitle;
  final Widget? detail;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Sp.x2),
      child: Semantics(
        button: true,
        selected: selected,
        label: title,
        child: GestureDetector(
          onTap: () {
            HapticFeedback.selectionClick();
            onTap();
          },
          behavior: HitTestBehavior.opaque,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.all(Sp.x3),
            decoration: BoxDecoration(
              color: selected ? kSoftGreen.withValues(alpha: 0.5) : kSurface,
              borderRadius: BorderRadius.circular(Rd.xl),
              border: Border.all(
                color: selected ? kBrandGreen : kBorder,
                width: selected ? 1.5 : 1,
              ),
              boxShadow: selected ? null : Elev.card,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    leading,
                    const SizedBox(width: Sp.x3),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: dm(15, weight: FontWeight.w600, color: kInk),
                          ),
                          if (subtitle != null)
                            Text(subtitle!, style: dm(12, color: kMuted)),
                        ],
                      ),
                    ),
                    const SizedBox(width: Sp.x3),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: selected ? kBrandGreen : Colors.transparent,
                        border: Border.all(
                          color: selected ? kBrandGreen : kSubtle,
                          width: 2,
                        ),
                      ),
                      child: selected
                          ? const Icon(
                              Icons.check,
                              size: 14,
                              color: Colors.white,
                            )
                          : null,
                    ),
                  ],
                ),
                if (detail != null) ...[
                  const SizedBox(height: Sp.x3),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(Sp.x3),
                    decoration: BoxDecoration(
                      color: kSurface,
                      borderRadius: BorderRadius.circular(Rd.md),
                      border: Border.all(color: kBorder),
                    ),
                    child: detail,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The ways SSLCommerz lets the customer pay, shown under the option.
class _SslMethods extends StatelessWidget {
  const _SslMethods();

  static const _names = [
    'Visa',
    'Mastercard',
    'Amex',
    'bKash',
    'Nagad',
    'Rocket',
    'Upay',
    'Net banking',
  ];

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 6,
    runSpacing: 6,
    children: [
      for (final n in _names)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: kSurface,
            borderRadius: BorderRadius.circular(Rd.pill),
            border: Border.all(color: kBorder),
          ),
          child: Text(
            n,
            style: dm(12, weight: FontWeight.w600, color: kMuted),
          ),
        ),
    ],
  );
}

class _AddressCard extends StatelessWidget {
  const _AddressCard({required this.onChange});
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    final a = app.defaultAddress;
    return SurfaceCard(
      padding: const EdgeInsets.fromLTRB(Sp.x4, Sp.x4, Sp.x2, Sp.x4),
      radius: Rd.xl,
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: kSoftGreen,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.location_on_rounded,
              size: 22,
              color: kBrandGreen,
            ),
          ),
          const SizedBox(width: Sp.x3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  a == null ? 'Deliver to' : 'Deliver to · ${a.label}',
                  style: dm(12, color: kMuted),
                ),
                const SizedBox(height: 2),
                Text(
                  a == null ? 'No delivery address yet' : a.line,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: dm(14, weight: FontWeight.w600, color: kInk),
                ),
                if (a != null)
                  Text(
                    '${a.name} · ${a.phone}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: dm(12, color: kSubtle),
                  ),
              ],
            ),
          ),
          TextButton(
            onPressed: onChange,
            child: Text(
              a == null ? 'Add' : 'Change',
              style: dm(14, weight: FontWeight.w700, color: kBrandGreen),
            ),
          ),
        ],
      ),
    );
  }
}

/// Compact recap of what is being paid for.
class _OrderSummary extends StatelessWidget {
  const _OrderSummary();

  @override
  Widget build(BuildContext context) {
    Widget line(String k, String v, {Color color = kInk}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Text(k, style: dm(14, color: kMuted)),
          ),
          Text(
            v,
            style: dm(14, weight: FontWeight.w600, color: color, tabular: true),
          ),
        ],
      ),
    );
    final n = app.cartCount;
    return SurfaceCard(
      radius: Rd.xl,
      padding: const EdgeInsets.all(Sp.x4),
      child: Column(
        children: [
          line('Items ($n)', app.subtotalText),
          if (app.discount > 0)
            line(
              'Promo ${app.promoCode}',
              '-${money(app.discount)}',
              color: kGreen,
            ),
          line('Delivery', 'Free', color: kGreen),
          line('Estimated delivery', deliveryEta()),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: Sp.x2),
            child: Divider(),
          ),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Total',
                  style: dm(16, weight: FontWeight.w700, color: kInk),
                ),
              ),
              Text(app.totalText, style: AppText.price(20, color: kInk)),
            ],
          ),
        ],
      ),
    );
  }
}
