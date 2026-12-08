import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_state.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import '../widgets/sheets.dart';
import 'addresses_page.dart';
import 'order_success_page.dart';
import 'saved_cards_page.dart';

const _kVisa = Color(0xFF1A3C8C);
const _kBkash = Color(0xFFE2136E);
const _kRocket = Color(0xFF8C3494);
const _kNagad = Color(0xFFF26522);

enum PayMethod { card, bkash, rocket, nagad, cod, bank }

class PaymentMethodPage extends StatefulWidget {
  const PaymentMethodPage({super.key});

  @override
  State<PaymentMethodPage> createState() => _PaymentMethodPageState();
}

class _PaymentMethodPageState extends State<PaymentMethodPage> {
  PayMethod _method = PayMethod.card;

  String _label() {
    switch (_method) {
      case PayMethod.card:
        final c = app.defaultCard;
        return c == null ? 'Credit/Debit Card' : '${c.brand} •••• ${c.last4}';
      case PayMethod.bkash:
        return 'bKash';
      case PayMethod.rocket:
        return 'Rocket';
      case PayMethod.nagad:
        return 'Nagad';
      case PayMethod.cod:
        return 'Cash On Delivery';
      case PayMethod.bank:
        return 'Bank Deposit';
    }
  }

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

  void _pay() {
    final addr = app.defaultAddress;
    final order = app.placeOrder(
      payment: _label(),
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
                  ListView(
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
                      const SizedBox(height: Sp.x3),
                      const _Heading('Recommended method'),
                      _Option(
                        selected: _method == PayMethod.card,
                        onTap: () => setState(() => _method = PayMethod.card),
                        leading: const _IconTile(Icons.credit_card_rounded),
                        title: 'Credit/Debit Card',
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: Sp.x2,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: _kVisa.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(Rd.sm),
                          ),
                          child: Text(
                            'VISA',
                            style: urbanist(
                              14,
                              weight: FontWeight.w800,
                              color: _kVisa,
                            ),
                          ),
                        ),
                        detail: _method == PayMethod.card
                            ? _cardDetail(context)
                            : null,
                      ),
                      const SizedBox(height: Sp.x4),
                      const _Heading('Other payment methods'),
                      _Option(
                        selected: _method == PayMethod.bkash,
                        onTap: () => setState(() => _method = PayMethod.bkash),
                        leading: const _Badge('b', _kBkash),
                        title: 'bKash',
                        subtitle: 'Instant mobile wallet payment',
                      ),
                      _Option(
                        selected: _method == PayMethod.rocket,
                        onTap: () => setState(() => _method = PayMethod.rocket),
                        leading: const _Badge('R', _kRocket),
                        title: 'Rocket',
                        subtitle: 'DBBL mobile banking',
                      ),
                      _Option(
                        selected: _method == PayMethod.nagad,
                        onTap: () => setState(() => _method = PayMethod.nagad),
                        leading: const _Badge('N', _kNagad),
                        title: 'Nagad',
                        subtitle: 'Digital financial service',
                      ),
                      _Option(
                        selected: _method == PayMethod.cod,
                        onTap: () => setState(() => _method = PayMethod.cod),
                        leading: const _IconTile(Icons.payments_outlined),
                        title: 'Cash On Delivery',
                        subtitle: 'Pay upon delivery at your site or doorstep.',
                      ),
                      _Option(
                        selected: _method == PayMethod.bank,
                        onTap: () => setState(() => _method = PayMethod.bank),
                        leading: const _IconTile(
                          Icons.account_balance_outlined,
                        ),
                        title: 'Bank Deposit / NPSB / RTGS',
                        detail: _method == PayMethod.bank
                            ? const _BankDetails()
                            : null,
                      ),
                      const SizedBox(height: Sp.x3),
                      Row(
                        children: [
                          const Icon(
                            Icons.lock_outline_rounded,
                            size: 15,
                            color: kSubtle,
                          ),
                          const SizedBox(width: Sp.x2),
                          Expanded(
                            child: Text(
                              'Demo checkout — no real payment is processed.',
                              style: dm(12, color: kSubtle),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Positioned(
                    left: Sp.x4,
                    right: Sp.x4,
                    bottom: bottom < 12 ? 12 : bottom,
                    child: GlassPanel(
                      radius: Rd.xl,
                      opacity: 0.9,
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
                                      money(app.total),
                                      style: urbanist(
                                        20,
                                        weight: FontWeight.w800,
                                        color: kInk,
                                        tabular: true,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: Sp.x3),
                            PrimaryButton(
                              label: 'Make Payment',
                              color: kBuyGreen,
                              onTap: _pay,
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
      ),
    );
  }

  Widget _cardDetail(BuildContext context) {
    final c = app.defaultCard;
    return Row(
      children: [
        Expanded(
          child: Text(
            c == null
                ? 'No saved card yet.'
                : '${c.brand} •••• ${c.last4} · ${c.holder}',
            style: dm(13, weight: FontWeight.w500, color: kMuted),
          ),
        ),
        TextButton(
          onPressed: () => Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const SavedCardsPage())),
          child: Text(
            c == null ? 'Add card' : 'Manage',
            style: dm(13, weight: FontWeight.w700, color: kBrandGreen),
          ),
        ),
      ],
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: Sp.x2),
    child: Text(
      text.toUpperCase(),
      style: AppText.sectionHeader(kMuted),
    ),
  );
}

class _IconTile extends StatelessWidget {
  const _IconTile(this.icon);
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    width: 42,
    height: 42,
    decoration: BoxDecoration(
      color: kSurfaceMuted,
      borderRadius: BorderRadius.circular(Rd.md),
    ),
    child: Icon(icon, size: 22, color: kInk),
  );
}

class _Badge extends StatelessWidget {
  const _Badge(this.letter, this.color);
  final String letter;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 42,
    height: 42,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(Rd.md),
    ),
    child: Text(
      letter,
      style: urbanist(18, weight: FontWeight.w800, color: Colors.white),
    ),
  );
}

class _Option extends StatelessWidget {
  const _Option({
    required this.selected,
    required this.onTap,
    required this.leading,
    required this.title,
    this.subtitle,
    this.trailing,
    this.detail,
  });

  final bool selected;
  final VoidCallback onTap;
  final Widget leading;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final Widget? detail;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Sp.x2),
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.all(Sp.x3),
          decoration: BoxDecoration(
            color: selected ? kSoftGreen.withValues(alpha: 0.45) : kSurface,
            borderRadius: BorderRadius.circular(Rd.lg),
            border: Border.all(
              color: selected ? kBrandGreen : kBorder,
              width: selected ? 1.8 : 1,
            ),
            boxShadow: Elev.card,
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
                          style: dm(14, weight: FontWeight.w700, color: kInk),
                        ),
                        if (subtitle != null)
                          Text(subtitle!, style: dm(12, color: kMuted)),
                      ],
                    ),
                  ),
                  ?trailing,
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
                        ? const Icon(Icons.check, size: 14, color: Colors.white)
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
    );
  }
}

class _BankDetails extends StatelessWidget {
  const _BankDetails();

  @override
  Widget build(BuildContext context) {
    Widget row(String k, String v, {bool copy = false}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 112,
            child: Text(k, style: dm(12, color: kMuted)),
          ),
          Expanded(
            child: Text(
              v,
              style: dm(12, weight: FontWeight.w700, color: kInk),
            ),
          ),
          if (copy)
            GestureDetector(
              onTap: () {
                Clipboard.setData(ClipboardData(text: v));
                toast(context, '$k copied');
              },
              child: const Padding(
                padding: EdgeInsets.only(left: Sp.x2),
                child: Icon(Icons.copy_rounded, size: 15, color: kBrandGreen),
              ),
            ),
        ],
      ),
    );
    return Column(
      children: [
        row('Account Name', 'Madina Cement Industries Ltd.'),
        row('Bank Name', 'Dutch Bangla Bank Ltd.'),
        row('Account Number', '110-323-434-343', copy: true),
        row('Branch Name', 'Karwan Bazar'),
        row('Routing Number', '2473953', copy: true),
      ],
    );
  }
}

class _AddressCard extends StatelessWidget {
  const _AddressCard({required this.onChange});
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    final a = app.defaultAddress;
    return SurfaceCard(
      padding: const EdgeInsets.fromLTRB(Sp.x4, Sp.x3, Sp.x2, Sp.x3),
      radius: Rd.lg,
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: const BoxDecoration(
              color: kSoftGreen,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.location_on_rounded,
              size: 22,
              color: kBuyGreen,
            ),
          ),
          const SizedBox(width: Sp.x3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Deliver to', style: dm(12, color: kMuted)),
                Text(
                  a == null ? 'No delivery address yet' : a.oneLine,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: dm(14, weight: FontWeight.w700, color: kInk),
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
