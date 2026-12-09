import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_state.dart';
import '../core/models.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import 'reviews_page.dart';

class ProductDetailPage extends StatefulWidget {
  const ProductDetailPage({super.key, required this.product});
  final Product product;

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  late final Product _p = widget.product;
  int _qty = 1;
  int _idx = 0;
  final _pages = PageController();
  final _scroll = ScrollController();
  final _promo = TextEditingController();

  void _applyPromo() {
    final ok = app.applyPromo(_promo.text);
    _promo.clear();
    FocusScope.of(context).unfocus();
    toast(context, ok ? 'Promo code applied' : 'That code is not recognised.');
  }

  /// Header cart button: where the add-to-cart flight lands on this page.
  final _cartKey = GlobalKey();

  void _addToCart(BuildContext button) {
    app.addToCart(_p.id, _qty);
    flyToCart(button, _p.image, target: _cartKey);
  }

  void _zoom() {
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog.fullscreen(
        backgroundColor: _p.tint,
        child: Stack(
          children: [
            Positioned.fill(
              child: InteractiveViewer(
                minScale: 1,
                maxScale: 5,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(Sp.x6),
                    child: ProductImage(_p.images[_idx], background: _p.tint),
                  ),
                ),
              ),
            ),
            Positioned(
              top: MediaQuery.paddingOf(ctx).top + Sp.x2,
              right: Sp.x3,
              child: IconButton.filled(
                tooltip: 'Close',
                onPressed: () => Navigator.of(ctx).pop(),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white.withValues(alpha: 0.9),
                  foregroundColor: kInk,
                ),
                icon: const Icon(Icons.close_rounded),
              ),
            ),
            Positioned(
              bottom: MediaQuery.paddingOf(ctx).bottom + Sp.x4,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: Sp.x4,
                    vertical: Sp.x2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(Rd.pill),
                  ),
                  child: Text(
                    'Pinch to zoom',
                    style: dm(12, weight: FontWeight.w600, color: kInk),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _pages.dispose();
    _scroll.dispose();
    _promo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = _p;
    final top = MediaQuery.paddingOf(context).top;
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      backgroundColor: p.tint,
      body: ListenableBuilder(
        listenable: app,
        builder: (context, _) {
          final reviews = [
            ...app.reviews.where((r) => r.productId == p.id),
            for (final c in customerReviews)
              if (c.review.productId == p.id) c.review,
          ];
          final avg = reviews.isEmpty
              ? 0.0
              : reviews.fold<int>(0, (a, r) => a + r.rating) / reviews.length;
          return Stack(
            children: [
              ListView(
                controller: _scroll,
                padding: EdgeInsets.zero,
                children: [_hero(p, top), _panel(p, reviews, avg, bottom)],
              ),
              Positioned(
                top: top + Sp.x2,
                left: Sp.page,
                right: Sp.page,
                child: _topBar(p),
              ),
              Positioned(
                left: Sp.x4,
                right: Sp.x4,
                bottom: bottom < 12 ? 12 : bottom,
                child: _actionBar(p),
              ),
            ],
          );
        },
      ),
    );
  }

  // ------------------------------------------------------------------ hero

  Widget _hero(Product p, double top) {
    final thumbs = p.images.length > 1;
    final base = thumbs ? 104.0 : 28.0;
    return SizedBox(
      height: top + (thumbs ? 430 : 350),
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (!p.photo)
            Container(
              width: 280,
              height: 280,
              margin: EdgeInsets.only(top: top + 10),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.65),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 30,
                  ),
                ],
              ),
            ),
          AnimatedBuilder(
            animation: _scroll,
            builder: (context, child) {
              final off = _scroll.hasClients
                  ? _scroll.offset.clamp(0.0, 320.0)
                  : 0.0;
              return Transform.translate(
                offset: Offset(0, off * 0.35),
                child: Opacity(
                  opacity: (1 - off / 460).clamp(0.0, 1.0),
                  child: child,
                ),
              );
            },
            child: PageView.builder(
              key: ValueKey(p.id),
              controller: _pages,
              itemCount: p.images.length,
              onPageChanged: (i) => setState(() => _idx = i),
              itemBuilder: (_, i) {
                final path = p.images[i];
                final photo = path.toLowerCase().endsWith('.jpg');
                return GestureDetector(
                  onTap: _zoom,
                  child: Padding(
                    padding: photo
                        ? EdgeInsets.fromLTRB(
                            Sp.page,
                            top + 68,
                            Sp.page,
                            thumbs ? 104 : 52,
                          )
                        : EdgeInsets.fromLTRB(
                            Sp.x12 + Sp.x3,
                            top + 60,
                            Sp.x12 + Sp.x3,
                            thumbs ? 96 : 44,
                          ),
                    child: photo
                        ? DecoratedBox(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(Rd.xl),
                              boxShadow: Elev.raised,
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(Rd.xl),
                              child: SizedBox.expand(
                                child: ProductImage(
                                  path,
                                  background: p.tint,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          )
                        : ProductImage(path, background: p.tint),
                  ),
                );
              },
            ),
          ),
          if (thumbs)
            Positioned(
              left: 0,
              right: 0,
              bottom: 14,
              child: _Thumbs(
                images: p.images,
                index: _idx,
                onPick: (i) => _pages.animateToPage(
                  i,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOutCubic,
                ),
              ),
            ),
          if (p.savingPercent != null)
            Positioned(
              left: Sp.page,
              bottom: base,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: Sp.x3,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: kBrandGreen,
                  borderRadius: BorderRadius.circular(Rd.pill),
                  boxShadow: Elev.card,
                ),
                child: Text(
                  '${p.savingPercent}% OFF',
                  style: dm(
                    12,
                    weight: FontWeight.w800,
                    color: Colors.white,
                    tabular: true,
                  ),
                ),
              ),
            ),
          Positioned(
            right: Sp.page,
            bottom: base,
            child: GestureDetector(
              onTap: _zoom,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: Sp.x3,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.88),
                  borderRadius: BorderRadius.circular(Rd.pill),
                  border: Border.all(color: kBorder),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.zoom_in_rounded, size: 16, color: kInk),
                    const SizedBox(width: 4),
                    Text(
                      thumbs ? '${_idx + 1}/${p.images.length}' : 'Zoom',
                      style: dm(
                        11,
                        weight: FontWeight.w700,
                        color: kInk,
                        tabular: true,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _topBar(Product p) {
    return Row(
      children: [
        _GlassButton(
          icon: Icons.arrow_back_rounded,
          label: 'Back',
          onTap: () => Navigator.of(context).pop(),
        ),
        const Spacer(),
        _GlassButton(
          icon: app.isFavorite(p.id)
              ? Icons.favorite_rounded
              : Icons.favorite_border_rounded,
          iconColor: app.isFavorite(p.id) ? kFavorite : kInk,
          label: 'Favourite',
          onTap: () {
            HapticFeedback.selectionClick();
            app.toggleFavorite(p.id);
          },
        ),
        const SizedBox(width: Sp.x2),
        CartBump(
          key: _cartKey,
          child: _GlassButton(
            icon: Icons.shopping_bag_outlined,
            label: 'Cart',
            badge: app.cartCount,
            onTap: () {
              shellIndex.value = 2;
              Navigator.of(context).popUntil((r) => r.isFirst);
            },
          ),
        ),
      ],
    );
  }

  // ----------------------------------------------------------------- panel

  Widget _panel(Product p, List<Review> reviews, double avg, double bottom) {
    final disc = app.unitDiscount(p);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(Sp.page, Sp.x6, Sp.page, 128 + bottom),
      decoration: const BoxDecoration(
        color: kSurface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(Rd.xxl)),
        boxShadow: [
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 24,
            offset: Offset(0, -6),
          ),
        ],
      ),
      child: ContentWidth(
        maxWidth: 640,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${brands.firstWhere((b) => b.id == p.brandId).title.replaceAll(' Products', '')} · ${p.category}',
              style: dm(13, weight: FontWeight.w600, color: kSubtle),
            ),
            const SizedBox(height: Sp.x1),
            Text(p.name, style: AppText.formTitle(kInk)),
            const SizedBox(height: Sp.x2),
            Row(
              children: [
                if (reviews.isNotEmpty) ...[
                  StarRating(value: avg.round(), size: 18),
                  const SizedBox(width: Sp.x2),
                ],
                Text(
                  reviews.isEmpty
                      ? 'No reviews yet'
                      : '${avg.toStringAsFixed(1)} · ${reviews.length} ${reviews.length == 1 ? 'review' : 'reviews'}',
                  style: dm(13, weight: FontWeight.w500, color: kMuted),
                ),
              ],
            ),
            const SizedBox(height: Sp.x4),
            Container(
              padding: const EdgeInsets.all(Sp.x4),
              decoration: BoxDecoration(
                color: kSurfaceMuted,
                borderRadius: BorderRadius.circular(Rd.xl),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              app.priceText(p),
                              style: AppText.price(
                                26,
                                color: p.oldPrice != null || disc > 0
                                    ? kBrandGreen
                                    : kInk,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(left: Sp.x1),
                              child: Text(
                                '/ ${p.unit}',
                                style: dm(
                                  13,
                                  weight: FontWeight.w600,
                                  color: kMuted,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (disc > 0) ...[
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: kSoftGreen,
                                  borderRadius: BorderRadius.circular(Rd.pill),
                                ),
                                child: Text(
                                  '${app.promoCode} applied',
                                  style: dm(
                                    11,
                                    weight: FontWeight.w800,
                                    color: kBuyGreen,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ] else if (p.oldPrice != null) ...[
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Text(
                                moneyRange(p.oldPrice! - p.markup, p.oldPrice!),
                                style: dm(13, color: kSubtle, tabular: true)
                                    .copyWith(
                                      decoration: TextDecoration.lineThrough,
                                    ),
                              ),
                              const SizedBox(width: Sp.x2),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: kSoftGreen,
                                  borderRadius: BorderRadius.circular(Rd.pill),
                                ),
                                child: Text(
                                  'Save ${p.savingPercent}%',
                                  style: dm(
                                    11,
                                    weight: FontWeight.w800,
                                    color: kBuyGreen,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (_qty > 1)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('Subtotal', style: dm(11, color: kMuted)),
                        Text(
                          app.priceText(p, _qty),
                          style: urbanist(
                            18,
                            weight: FontWeight.w800,
                            color: kBrandGreen,
                            tabular: true,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            if (p.demo) ...[
              const SizedBox(height: Sp.x2),
              Row(
                children: [
                  const Icon(Icons.info_outline, size: 15, color: kSubtle),
                  const SizedBox(width: Sp.x1),
                  Expanded(
                    child: Text(
                      'Estimated price. The final price is confirmed on order.',
                      style: dm(12, color: kSubtle),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: Sp.x3),
            _promoField(),
            const SizedBox(height: Sp.x4),
            _deliveryCard(),
            const SizedBox(height: Sp.x6),
            _title('Specifications'),
            _specs(p),
            const SizedBox(height: Sp.x6),
            _title('Features'),
            for (final f in p.features)
              Padding(
                padding: const EdgeInsets.only(bottom: Sp.x3),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 22,
                      height: 22,
                      margin: const EdgeInsets.only(top: 1, right: Sp.x3),
                      decoration: const BoxDecoration(
                        color: kSoftGreen,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        size: 14,
                        color: kBuyGreen,
                      ),
                    ),
                    Expanded(
                      child: Text(f, style: dm(14, color: kInk, height: 1.45)),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: Sp.x6),
            _reviews(p, reviews, avg),
          ],
        ),
      ),
    );
  }

  Widget _promoField() {
    if (app.promoCode != null) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: Sp.x4, vertical: Sp.x2),
        decoration: BoxDecoration(
          color: kSoftGreen.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(Rd.lg),
          border: Border.all(color: kBrandGreen.withValues(alpha: 0.2)),
        ),
        child: Row(
          children: [
            const Icon(Icons.local_offer_rounded, size: 18, color: kBuyGreen),
            const SizedBox(width: Sp.x2),
            Expanded(
              child: Text(
                '${app.promoCode} applied',
                style: dm(14, weight: FontWeight.w700, color: kBuyGreen),
              ),
            ),
            TextButton(
              onPressed: app.clearPromo,
              child: Text(
                'Remove',
                style: dm(13, weight: FontWeight.w700, color: kBuyGreen),
              ),
            ),
          ],
        ),
      );
    }
    return Container(
      height: 52,
      padding: const EdgeInsets.only(left: Sp.x4, right: 6),
      decoration: BoxDecoration(
        color: kSurface,
        borderRadius: BorderRadius.circular(Rd.pill),
        border: Border.all(color: kBorder),
      ),
      child: Row(
        children: [
          const Icon(Icons.local_offer_outlined, size: 18, color: kMuted),
          const SizedBox(width: Sp.x2),
          Expanded(
            child: TextField(
              controller: _promo,
              textCapitalization: TextCapitalization.characters,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _applyPromo(),
              cursorColor: kBrandGreen,
              style: dm(14, weight: FontWeight.w600, color: kInk),
              decoration: InputDecoration.collapsed(
                hintText: 'Have a promo code?',
                hintStyle: dm(14, color: kSubtle),
              ),
            ),
          ),
          Tappable(
            onTap: _applyPromo,
            child: Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: Sp.x4),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: kInk,
                borderRadius: BorderRadius.circular(Rd.pill),
              ),
              child: Text(
                'Apply',
                style: dm(13, weight: FontWeight.w600, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _deliveryCard() {
    Widget row(IconData icon, String title, String sub) => Padding(
      padding: const EdgeInsets.symmetric(vertical: Sp.x2),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: kSurfaceMuted,
              borderRadius: BorderRadius.circular(Rd.md),
            ),
            child: Icon(icon, size: 20, color: kInk),
          ),
          const SizedBox(width: Sp.x3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: dm(14, weight: FontWeight.w600)),
                Text(sub, style: dm(12, color: kMuted)),
              ],
            ),
          ),
        ],
      ),
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Sp.x4, vertical: Sp.x2),
      decoration: BoxDecoration(
        color: kSurface,
        borderRadius: BorderRadius.circular(Rd.xl),
        border: Border.all(color: kBorder),
      ),
      child: Column(
        children: [
          row(
            Icons.local_shipping_outlined,
            'Free factory-direct delivery',
            'Estimated arrival by ${deliveryEta()}',
          ),
          const Divider(height: 1),
          row(
            Icons.verified_outlined,
            'Genuine manufacturer stock',
            'Sourced directly from the manufacturer',
          ),
          const Divider(height: 1),
          row(
            Icons.payments_outlined,
            'Cash on delivery available',
            'Or pay with bKash, Nagad or card',
          ),
        ],
      ),
    );
  }

  Widget _specs(Product p) {
    final rows = <(String, String)>[
      ('Brand', brands.firstWhere((b) => b.id == p.brandId).title),
      ('Category', p.category),
      ('Sold per', p.unit),
      if (p.size != null) ('Size', p.size!),
    ];
    return Container(
      decoration: BoxDecoration(
        color: kSurfaceMuted,
        borderRadius: BorderRadius.circular(Rd.xl),
      ),
      padding: const EdgeInsets.symmetric(horizontal: Sp.x4, vertical: Sp.x1),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) Divider(height: 1, color: kInk.withValues(alpha: 0.06)),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: Sp.x3),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 96,
                    child: Text(rows[i].$1, style: dm(14, color: kMuted)),
                  ),
                  Expanded(
                    child: Text(
                      rows[i].$2,
                      style: dm(14, weight: FontWeight.w600, color: kInk),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _reviews(Product p, List<Review> reviews, double avg) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: _title('Reviews', bottom: 0)),
            TextButton(
              onPressed: () => Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const ReviewsPage())),
              child: Text(
                'Write a review',
                style: dm(13, weight: FontWeight.w700, color: kBrandGreen),
              ),
            ),
          ],
        ),
        const SizedBox(height: Sp.x2),
        if (reviews.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(Sp.x4),
            decoration: BoxDecoration(
              color: kSurfaceMuted,
              borderRadius: BorderRadius.circular(Rd.lg),
              border: Border.all(color: kBorder),
            ),
            child: Text(
              'No reviews yet. Be the first to share what you think.',
              style: dm(14, color: kMuted),
            ),
          )
        else ...[
          Row(
            children: [
              Text(
                avg.toStringAsFixed(1),
                style: urbanist(34, weight: FontWeight.w800, tabular: true),
              ),
              const SizedBox(width: Sp.x3),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  StarRating(value: avg.round(), size: 18),
                  Text(
                    '${reviews.length} ${reviews.length == 1 ? 'review' : 'reviews'}',
                    style: dm(12, color: kMuted),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: Sp.x3),
          for (final r in reviews)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: Sp.x3),
              padding: const EdgeInsets.all(Sp.x4),
              decoration: BoxDecoration(
                color: kSurface,
                borderRadius: BorderRadius.circular(Rd.lg),
                border: Border.all(color: kBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        _reviewer(r),
                        style: dm(14, weight: FontWeight.w600, color: kInk),
                      ),
                      const SizedBox(width: Sp.x2),
                      StarRating(value: r.rating, size: 14),
                      const Spacer(),
                      Text(r.date, style: dm(12, color: kSubtle)),
                    ],
                  ),
                  if (r.text.isNotEmpty) ...[
                    const SizedBox(height: Sp.x2),
                    Text(r.text, style: dm(14, color: kInk, height: 1.4)),
                  ],
                ],
              ),
            ),
        ],
      ],
    );
  }

  String _reviewer(Review r) {
    for (final c in customerReviews) {
      if (identical(c.review, r)) return c.name;
    }
    return 'You';
  }

  Widget _title(String t, {double bottom = Sp.x3}) => Padding(
    padding: EdgeInsets.only(bottom: bottom),
    child: Text(
      t,
      style: urbanist(18, weight: FontWeight.w700, color: kInk),
    ),
  );

  // ------------------------------------------------------------ action bar

  Widget _actionBar(Product p) {
    return GlassPanel(
      radius: Rd.xxl,
      opacity: 0.82,
      child: Padding(
        padding: const EdgeInsets.all(Sp.x3),
        child: Row(
          children: [
            _QtyPill(value: _qty, onChanged: (v) => setState(() => _qty = v)),
            const SizedBox(width: Sp.x3),
            Expanded(
              child: Builder(
                builder: (button) => _ActionButton(
                  color: kBrandGreen,
                  onTap: () => _addToCart(button),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.add_shopping_cart_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                        const SizedBox(width: Sp.x2),
                        Text(
                          'Add to cart',
                          style: dm(
                            15,
                            weight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: Sp.x2),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: Sp.x2,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(Rd.pill),
                          ),
                          child: Text(
                            app.priceText(p, _qty),
                            style: dm(
                              12,
                              weight: FontWeight.w800,
                              color: Colors.white,
                              tabular: true,
                            ),
                          ),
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
    );
  }
}

// ---------------------------------------------------------------- widgets

class _GlassButton extends StatelessWidget {
  const _GlassButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.iconColor = kInk,
    this.badge = 0,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color iconColor;
  final int badge;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Tappable(
        pressedScale: 0.90,
        onTap: onTap,
        child: SizedBox(
          width: 38,
          height: 38,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.90),
                  shape: BoxShape.circle,
                  border: Border.all(color: kInk.withValues(alpha: 0.12)),
                  boxShadow: Elev.card,
                ),
                child: Icon(icon, size: 20, color: iconColor),
              ),
              if (badge > 0)
                Positioned(
                  right: -2,
                  top: -2,
                  child: Container(
                    height: 18,
                    constraints: const BoxConstraints(minWidth: 18),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: kBrandGreen,
                      borderRadius: BorderRadius.circular(Rd.pill),
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                    child: Text(
                      badge > 99 ? '99+' : '$badge',
                      style: dm(
                        10,
                        weight: FontWeight.w800,
                        color: Colors.white,
                        tabular: true,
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
}

class _QtyPill extends StatelessWidget {
  const _QtyPill({required this.value, required this.onChanged});
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget btn(IconData i, String tip, VoidCallback f) => IconButton(
      tooltip: tip,
      onPressed: f,
      visualDensity: VisualDensity.compact,
      constraints: const BoxConstraints(minWidth: 36, minHeight: 44),
      padding: EdgeInsets.zero,
      icon: Icon(i, size: 18, color: kInk),
    );
    return Container(
      height: 52,
      decoration: BoxDecoration(
        color: kSurface,
        borderRadius: BorderRadius.circular(Rd.pill),
        border: Border.all(color: kBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          btn(
            Icons.remove_rounded,
            'Decrease',
            () => value > 1 ? onChanged(value - 1) : null,
          ),
          SizedBox(
            width: 26,
            child: Center(
              child: Text(
                '$value',
                style: dm(
                  15,
                  weight: FontWeight.w800,
                  color: kInk,
                  tabular: true,
                ),
              ),
            ),
          ),
          btn(Icons.add_rounded, 'Increase', () => onChanged(value + 1)),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.color,
    required this.onTap,
    required this.child,
  });
  final Color color;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => Tappable(
    onTap: onTap,
    child: Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: Sp.x3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Rd.pill),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color.lerp(color, Colors.white, 0.08)!, color],
        ),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.24),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    ),
  );
}

class _Thumbs extends StatelessWidget {
  const _Thumbs({
    required this.images,
    required this.index,
    required this.onPick,
  });
  final List<String> images;
  final int index;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 58,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: Sp.page),
        itemCount: images.length,
        separatorBuilder: (_, _) => const SizedBox(width: Sp.x2),
        itemBuilder: (_, i) {
          final on = i == index;
          return Semantics(
            button: true,
            selected: on,
            label: 'Picture ${i + 1}',
            child: GestureDetector(
              onTap: () => onPick(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutCubic,
                width: 58,
                height: 58,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: on ? 0.98 : 0.7),
                  borderRadius: BorderRadius.circular(Rd.md),
                  border: Border.all(
                    color: on ? kBrandGreen : Colors.white,
                    width: on ? 2 : 1,
                  ),
                  boxShadow: on ? Elev.card : null,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(Rd.sm),
                  child: Image.asset(
                    images[i],
                    fit: images[i].toLowerCase().endsWith('.jpg')
                        ? BoxFit.cover
                        : BoxFit.contain,
                    filterQuality: FilterQuality.medium,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
