import 'package:flutter/material.dart';

import '../core/app_state.dart';
import '../core/models.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import 'payment_method_page.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final _promo = TextEditingController();

  @override
  void dispose() {
    _promo.dispose();
    super.dispose();
  }

  void _checkout() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const PaymentMethodPage()));
  }

  void _applyPromo([String? code]) {
    final target = code ?? _promo.text;
    final ok = app.applyPromo(target);
    _promo.clear();
    FocusScope.of(context).unfocus();
    toast(
      context,
      ok ? 'Promo code applied' : 'That code is not recognised. Try WELCOME10.',
    );
  }

  void _remove(Product p, int qty) {
    app.removeFromCart(p.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${p.name} removed'),
          action: SnackBarAction(
            label: 'Undo',
            textColor: kInfo,
            onPressed: () => app.setQty(p.id, qty),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    final navHeight = 64 + (bottom < 12 ? 12.0 : bottom);
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final items = app.cart.entries
            .map((e) => (productById(e.key), e.value))
            .toList();
        return GlassHeaderColumn(
          children: [
            PageHeader(title: 'Cart', onBack: () => shellIndex.value = 0),
            const CheckoutSteps(current: 0),
            Expanded(
              child: items.isEmpty
                  ? Builder(
                      builder: (ctx) => Padding(
                        padding: EdgeInsets.only(top: GlassTopInset.of(ctx)),
                        child: EmptyHero(
                          icon: Icons.shopping_bag_outlined,
                          title: 'Your cart is empty',
                          message:
                              'Add cement, bricks or geosynthetics and they will show up here.',
                          actionLabel: 'Start shopping',
                          onAction: () => shellIndex.value = 0,
                          iconColor: kBrandGreen,
                        ),
                      ),
                    )
                  : Stack(
                      children: [
                        ListView(
                          padding: EdgeInsets.fromLTRB(
                            Sp.page,
                            Sp.x2,
                            Sp.page,
                            navHeight + 124,
                          ),
                          children: [
                            const GlassInsetSpacer(),
                            const FormSectionHeader(
                              title: 'Shopping Cart',
                              subtitle:
                                  'Review your materials or apply a promo code before checkout.',
                            ),
                            _CountRow(count: app.cartCount),
                            if (app.discount > 0) ...[
                              const SizedBox(height: Sp.x3),
                              _SavingBanner(amount: app.discount),
                            ],
                            const SizedBox(height: Sp.x3),
                            for (final e in items)
                              Padding(
                                padding: const EdgeInsets.only(bottom: Sp.x3),
                                child: Dismissible(
                                  key: ValueKey(e.$1.id),
                                  direction: DismissDirection.endToStart,
                                  onDismissed: (_) => _remove(e.$1, e.$2),
                                  background: Container(
                                    alignment: Alignment.centerRight,
                                    padding: const EdgeInsets.only(
                                      right: Sp.x6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: kDanger,
                                      borderRadius: BorderRadius.circular(
                                        Rd.lg,
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.delete_outline_rounded,
                                      color: Colors.white,
                                    ),
                                  ),
                                  child: _CartCard(
                                    product: e.$1,
                                    qty: e.$2,
                                    onRemove: () => _remove(e.$1, e.$2),
                                  ),
                                ),
                              ),
                            const SizedBox(height: Sp.x1),
                            _PromoCard(
                              controller: _promo,
                              code: app.promoCode,
                              onApply: () => _applyPromo(),
                              onQuickApply: _applyPromo,
                              onClear: app.clearPromo,
                            ),
                            const SizedBox(height: Sp.x4),
                            const _Summary(),
                          ],
                        ),
                        Positioned(
                          left: Sp.x4,
                          right: Sp.x4,
                          bottom: navHeight + Sp.x2,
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
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Total · ${app.cartCount} ${app.cartCount == 1 ? 'item' : 'items'}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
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
                                    label: 'Place Order',
                                    color: kBrandGreen,
                                    onTap: _checkout,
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
        );
      },
    );
  }
}

class _CountRow extends StatelessWidget {
  const _CountRow({required this.count});
  final int count;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          '$count ${count == 1 ? 'item' : 'items'} in cart',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: dm(13, weight: FontWeight.w700, color: kMuted),
        ),
      ),
      const SizedBox(width: Sp.x2),
      const Icon(Icons.swipe_left_alt_rounded, size: 16, color: kSubtle),
      const SizedBox(width: Sp.x1),
      Text('Swipe to remove', style: dm(12, color: kSubtle)),
    ],
  );
}

class _SavingBanner extends StatelessWidget {
  const _SavingBanner({required this.amount});
  final double amount;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: Sp.x4, vertical: Sp.x3),
    decoration: BoxDecoration(
      color: kSoftGreen,
      borderRadius: BorderRadius.circular(Rd.lg),
      border: Border.all(color: kBrandGreen.withValues(alpha: 0.2)),
    ),
    child: Row(
      children: [
        const Icon(Icons.savings_outlined, color: kBuyGreen, size: 20),
        const SizedBox(width: Sp.x3),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: 'You are saving ',
                  style: dm(13, weight: FontWeight.w500, color: kBuyGreen),
                ),
                TextSpan(
                  text: money(amount),
                  style: dm(
                    13,
                    weight: FontWeight.w800,
                    color: kBuyGreen,
                    tabular: true,
                  ),
                ),
                TextSpan(
                  text: ' on this order',
                  style: dm(13, weight: FontWeight.w500, color: kBuyGreen),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

class _CartCard extends StatelessWidget {
  const _CartCard({
    required this.product,
    required this.qty,
    required this.onRemove,
  });
  final Product product;
  final int qty;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final brand = brands
        .firstWhere((b) => b.id == product.brandId)
        .title
        .replaceAll(' Products', '');
    return SurfaceCard(
      padding: const EdgeInsets.all(Sp.x3),
      radius: Rd.lg,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            clipBehavior: Clip.antiAlias,
            width: 86,
            height: 86,
            decoration: BoxDecoration(
              color: product.photo
                  ? kSurfaceMuted
                  : product.tint.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(Rd.md),
            ),
            child: ProductImage.of(product),
          ),
          const SizedBox(width: Sp.x3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        product.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: urbanist(
                          15,
                          weight: FontWeight.w700,
                          color: kInk,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Remove',
                      onPressed: onRemove,
                      visualDensity: VisualDensity.compact,
                      constraints: const BoxConstraints(
                        minWidth: 32,
                        minHeight: 32,
                      ),
                      padding: EdgeInsets.zero,
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        size: 19,
                        color: kSubtle,
                      ),
                    ),
                  ],
                ),
                Text(brand, style: dm(12, color: kMuted)),
                const SizedBox(height: 2),
                Text(
                  '${moneyCompact(product.price)} / ${product.unit}',
                  style: dm(
                    12,
                    weight: FontWeight.w700,
                    color: kBuyGreen,
                    tabular: true,
                  ),
                ),
                const SizedBox(height: Sp.x2),
                Row(
                  children: [
                    _MiniQty(
                      qty: qty,
                      onChanged: (v) => app.setQty(product.id, v),
                    ),
                    const Spacer(),
                    Text(
                      money(product.price * qty),
                      style: urbanist(
                        17,
                        weight: FontWeight.w800,
                        color: kInk,
                        tabular: true,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniQty extends StatelessWidget {
  const _MiniQty({required this.qty, required this.onChanged});
  final int qty;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget btn(IconData i, String tip, VoidCallback f) => IconButton(
      tooltip: tip,
      onPressed: f,
      visualDensity: VisualDensity.compact,
      constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
      padding: EdgeInsets.zero,
      icon: Icon(i, size: 17, color: kInk),
    );
    return Container(
      decoration: BoxDecoration(
        color: kSurfaceMuted,
        borderRadius: BorderRadius.circular(Rd.pill),
        border: Border.all(color: kBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          btn(Icons.remove_rounded, 'Decrease', () => onChanged(qty - 1)),
          SizedBox(
            width: 26,
            child: Center(
              child: Text(
                '$qty',
                style: dm(
                  14,
                  weight: FontWeight.w800,
                  color: kInk,
                  tabular: true,
                ),
              ),
            ),
          ),
          btn(Icons.add_rounded, 'Increase', () => onChanged(qty + 1)),
        ],
      ),
    );
  }
}

class _PromoCard extends StatelessWidget {
  const _PromoCard({
    required this.controller,
    required this.code,
    required this.onApply,
    required this.onQuickApply,
    required this.onClear,
  });
  final TextEditingController controller;
  final String? code;
  final VoidCallback onApply;
  final ValueChanged<String> onQuickApply;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final applied = code != null;
    return SurfaceCard(
      color: applied ? kSoftGreen : kSurface,
      borderColor: applied ? kBrandGreen.withValues(alpha: 0.3) : kBorder,
      padding: const EdgeInsets.fromLTRB(Sp.x4, Sp.x2, Sp.x2, Sp.x2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.local_offer_outlined,
                size: 20,
                color: applied ? kBuyGreen : kMuted,
              ),
              const SizedBox(width: Sp.x3),
              Expanded(
                child: applied
                    ? Text(
                        '$code applied',
                        style: dm(
                          14,
                          weight: FontWeight.w700,
                          color: kBuyGreen,
                        ),
                      )
                    : TextField(
                        controller: controller,
                        textCapitalization: TextCapitalization.characters,
                        onSubmitted: (_) => onApply(),
                        style: dm(14, weight: FontWeight.w600, color: kInk),
                        decoration: InputDecoration(
                          isDense: true,
                          border: InputBorder.none,
                          hintText: 'Enter promo code',
                          hintStyle: dm(14, color: kSubtle),
                        ),
                      ),
              ),
              if (applied)
                IconButton(
                  tooltip: 'Remove code',
                  onPressed: onClear,
                  icon: const Icon(
                    Icons.close_rounded,
                    size: 20,
                    color: kBuyGreen,
                  ),
                )
              else
                TextButton(
                  onPressed: onApply,
                  child: Text(
                    'Apply',
                    style: dm(14, weight: FontWeight.w700, color: kBrandGreen),
                  ),
                ),
            ],
          ),
          if (!applied)
            Padding(
              padding: const EdgeInsets.only(bottom: Sp.x1),
              child: Wrap(
                spacing: Sp.x2,
                children: [
                  for (final c in const ['WELCOME10', 'BUILD5'])
                    GestureDetector(
                      onTap: () => onQuickApply(c),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: Sp.x2 + 2,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: kSurfaceMuted,
                          borderRadius: BorderRadius.circular(Rd.pill),
                          border: Border.all(color: kBorder),
                        ),
                        child: Text(
                          'Tap to use $c',
                          style: dm(
                            11,
                            weight: FontWeight.w700,
                            color: kBrandGreen,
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

class _Summary extends StatelessWidget {
  const _Summary();

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: const EdgeInsets.all(Sp.x5),
      radius: Rd.xl,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Order Summary',
            style: urbanist(18, weight: FontWeight.w800, color: kInk),
          ),
          const SizedBox(height: Sp.x3),
          _Line('Subtotal', money(app.subtotal)),
          if (app.discount > 0)
            _Line(
              'Discount (${(app.discountPct * 100).round()}%)',
              '-${money(app.discount)}',
              color: kBuyGreen,
            ),
          const _Line('Delivery', 'Free', color: kBuyGreen),
          _Line('Estimated delivery', deliveryEta()),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: Sp.x3),
            child: Divider(),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total',
                style: dm(16, weight: FontWeight.w700, color: kInk),
              ),
              Text(
                money(app.total),
                style: urbanist(
                  22,
                  weight: FontWeight.w800,
                  color: kInk,
                  tabular: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.value, {this.color = kInk});
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: Sp.x1),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: dm(14, color: kMuted),
          ),
        ),
        const SizedBox(width: Sp.x2),
        Text(
          value,
          style: dm(14, weight: FontWeight.w700, color: color, tabular: true),
        ),
      ],
    ),
  );
}
