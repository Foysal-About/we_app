import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/models.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import 'order_details_page.dart';

class OrderSuccessPage extends StatelessWidget {
  const OrderSuccessPage({super.key, required this.order});
  final Order order;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 360,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    kGreen.withValues(alpha: 0.10),
                    kGreen.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          Column(
            children: [
              SizedBox(height: MediaQuery.paddingOf(context).top + Sp.x4),
              const CheckoutSteps(current: 2),
              Expanded(
                child: ContentWidth(
                  maxWidth: 640,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: Sp.page,
                      vertical: Sp.x4,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const _Burst(),
                        const SizedBox(height: Sp.x5),
                        _FadeUp(
                          delay: 0.25,
                          child: Text(
                            'Order placed!',
                            style: AppText.formTitle(kInk),
                          ),
                        ),
                        const SizedBox(height: Sp.x2),
                        _FadeUp(
                          delay: 0.35,
                          child: Text(
                            'Thank you for ordering with WE.\nWe will keep you posted at every step.',
                            textAlign: TextAlign.center,
                            style: dm(14, color: kMuted, height: 1.45),
                          ),
                        ),
                        const SizedBox(height: Sp.x6),
                        _FadeUp(delay: 0.5, child: _Receipt(order: order)),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  Sp.page,
                  Sp.x3,
                  Sp.page,
                  (bottom < 12 ? 12 : bottom) + Sp.x2,
                ),
                child: ContentWidth(
                  maxWidth: 640,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      PrimaryButton(
                        label: 'View order',
                        color: kBrandGreen,
                        width: double.infinity,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => OrderDetailsPage(order: order),
                          ),
                        ),
                      ),
                      const SizedBox(height: Sp.x3),
                      SecondaryButton(
                        label: 'Continue shopping',
                        width: double.infinity,
                        onTap: () {
                          shellIndex.value = 0;
                          Navigator.of(context).popUntil((r) => r.isFirst);
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Burst extends StatelessWidget {
  const _Burst();

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 900),
      builder: (_, t, _) {
        final pop = Curves.easeOutBack.transform((t * 1.4).clamp(0.0, 1.0));
        double ring(double from) =>
            Curves.easeOut.transform(((t - from) / (1 - from)).clamp(0.0, 1.0));
        Widget halo(double size, double r, double alpha) => Opacity(
          opacity: (1 - r) * alpha,
          child: Container(
            width: size * (0.7 + 0.3 * r),
            height: size * (0.7 + 0.3 * r),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: kGreen.withValues(alpha: 0.14),
            ),
          ),
        );
        return SizedBox(
          width: 170,
          height: 170,
          child: Stack(
            alignment: Alignment.center,
            children: [
              halo(170, ring(0.0), 1),
              halo(136, ring(0.15), 1),
              Transform.scale(
                scale: pop,
                child: Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    color: kGreen,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: kGreen.withValues(alpha: 0.32),
                        blurRadius: 22,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    color: Colors.white,
                    size: 54,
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

class _FadeUp extends StatelessWidget {
  const _FadeUp({required this.delay, required this.child});
  final double delay;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: const Duration(milliseconds: 950),
    curve: Interval(delay, 1, curve: Curves.easeOutCubic),
    builder: (_, v, c) => Opacity(
      opacity: v,
      child: Transform.translate(offset: Offset(0, 16 * (1 - v)), child: c),
    ),
    child: child,
  );
}

class _Receipt extends StatelessWidget {
  const _Receipt({required this.order});
  final Order order;

  @override
  Widget build(BuildContext context) {
    final items = order.items.take(3).toList();
    final more = order.items.length - items.length;
    return SurfaceCard(
      radius: Rd.xl,
      padding: const EdgeInsets.all(Sp.x5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Order number', style: dm(12, color: kMuted)),
                    Text(
                      order.id,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: urbanist(
                        18,
                        weight: FontWeight.w700,
                        color: kInk,
                        tabular: true,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Copy order number',
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: order.id));
                  toast(context, 'Order number copied');
                },
                icon: const Icon(Icons.copy_rounded, size: 19, color: kMuted),
              ),
            ],
          ),
          if (items.isNotEmpty) ...[
            const SizedBox(height: Sp.x3),
            for (final it in items) _ItemRow(item: it),
            if (more > 0)
              Padding(
                padding: const EdgeInsets.only(top: Sp.x1),
                child: Text(
                  '+ $more more ${more == 1 ? 'item' : 'items'}',
                  style: dm(12, color: kMuted),
                ),
              ),
          ],
          const Padding(
            padding: EdgeInsets.symmetric(vertical: Sp.x4),
            child: _Dashed(),
          ),
          _Row(Icons.payments_outlined, 'Payment', order.payment),
          _Row(
            Icons.local_shipping_outlined,
            'Estimated delivery',
            order.estimatedDelivery,
          ),
          if (order.address.isNotEmpty)
            _Row(Icons.location_on_outlined, 'Deliver to', order.address),
          const SizedBox(height: Sp.x3),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: Sp.x4,
              vertical: Sp.x3,
            ),
            decoration: BoxDecoration(
              color: kSurfaceMuted,
              borderRadius: BorderRadius.circular(Rd.lg),
            ),
            child: Row(
              children: [
                Text(
                  order.payment == 'Cash On Delivery'
                      ? 'Due on delivery'
                      : 'Total paid',
                  style: dm(14, weight: FontWeight.w600, color: kInk),
                ),
                const Spacer(),
                Text(money(order.total), style: AppText.price(22, color: kInk)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ItemRow extends StatelessWidget {
  const _ItemRow({required this.item});
  final OrderItem item;

  @override
  Widget build(BuildContext context) {
    final p = productById(item.productId);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Sp.x1),
      child: Row(
        children: [
          Container(
            clipBehavior: Clip.antiAlias,
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: p.photo ? kSurfaceMuted : p.tint.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(Rd.md),
            ),
            child: ProductImage.of(p),
          ),
          const SizedBox(width: Sp.x3),
          Expanded(
            child: Text(
              p.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: dm(14, weight: FontWeight.w600, color: kInk),
            ),
          ),
          Text(
            '× ${item.qty}',
            style: dm(
              14,
              weight: FontWeight.w700,
              color: kMuted,
              tabular: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _Dashed extends StatelessWidget {
  const _Dashed();

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, c) {
      final n = (c.maxWidth / 10).floor();
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (var i = 0; i < n; i++)
            Container(width: 5, height: 1.5, color: kBorder),
        ],
      );
    },
  );
}

class _Row extends StatelessWidget {
  const _Row(this.icon, this.k, this.v);
  final IconData icon;
  final String k;
  final String v;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: Sp.x2),
    child: Row(
      children: [
        Icon(icon, size: 18, color: kMuted),
        const SizedBox(width: Sp.x2),
        Text(k, style: dm(14, color: kMuted)),
        const SizedBox(width: Sp.x4),
        Expanded(
          child: Text(
            v,
            textAlign: TextAlign.right,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: dm(14, weight: FontWeight.w600, color: kInk),
          ),
        ),
      ],
    ),
  );
}
