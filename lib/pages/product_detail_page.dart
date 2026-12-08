import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_state.dart';
import '../core/models.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import 'reviews_page.dart';

class ProductDetailPage extends StatefulWidget {
  const ProductDetailPage({
    super.key,
    required this.product,
    this.sheetController,
  });
  final Product product;

  /// Scroll controller from the sheet route so dragging down closes it.
  final ScrollController? sheetController;

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  late Product _p = widget.product;
  int _qty = 1;
  int _idx = 0;
  var _pages = PageController();
  late final _scroll = widget.sheetController ?? ScrollController();

  List<Product> get _siblings =>
      products.where((p) => p.brandId == _p.brandId).toList();

  void _select(Product p) {
    setState(() {
      _p = p;
      _qty = 1;
      _idx = 0;
      _pages.dispose();
      _pages = PageController();
    });
    if (_scroll.hasClients) {
      _scroll.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _step(int d) {
    final list = _siblings;
    final i = (list.indexOf(_p) + d) % list.length;
    _select(list[i < 0 ? i + list.length : i]);
  }

  void _addToCart() {
    app.addToCart(_p.id, _qty);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('$_qty × ${_p.name} added to cart'),
          duration: const Duration(milliseconds: 1600),
          margin: EdgeInsets.fromLTRB(
            Sp.page,
            0,
            Sp.page,
            MediaQuery.paddingOf(context).bottom + 100,
          ),
        ),
      );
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
    if (widget.sheetController == null) _scroll.dispose();
    super.dispose();
  }

  String _brandName(Product p) => brands
      .firstWhere((b) => b.id == p.brandId)
      .title
      .replaceAll(' Products', '');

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
          final reviews = app.reviews
              .where((r) => r.productId == p.id)
              .toList();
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
                top: top + 6,
                left: 0,
                right: 0,
                child: IgnorePointer(
                  child: Center(
                    child: Container(
                      width: 100,
                      height: 4,
                      decoration: BoxDecoration(
                        color: kMuted.withValues(alpha: 0.32),
                        borderRadius: BorderRadius.circular(Rd.pill),
                      ),
                    ),
                  ),
                ),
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
    final sibs = _siblings;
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
          if (sibs.length > 1) ...[
            Positioned(
              left: Sp.x2,
              child: _Arrow(Icons.chevron_left_rounded, () => _step(-1)),
            ),
            Positioned(
              right: Sp.x2,
              child: _Arrow(Icons.chevron_right_rounded, () => _step(1)),
            ),
          ],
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
                  color: kAccent,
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
        _GlassButton(
          icon: Icons.shopping_bag_outlined,
          label: 'Cart',
          badge: app.cartCount,
          onTap: () {
            shellIndex.value = 2;
            Navigator.of(context).popUntil((r) => r.isFirst);
          },
        ),
      ],
    );
  }

  // ----------------------------------------------------------------- panel

  Widget _panel(Product p, List<Review> reviews, double avg, double bottom) {
    final saving = p.oldPrice == null ? null : (p.oldPrice! - p.price);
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: Sp.x2,
            runSpacing: Sp.x2,
            children: [
              _Tag(
                Icons.verified_outlined,
                _brandName(p),
                kSurfaceMuted,
                kInk,
              ),
              const _Tag(
                Icons.check_circle_outline_rounded,
                'In stock',
                kSoftGreen,
                kBuyGreen,
              ),
              _Tag(Icons.category_outlined, p.category, kSurfaceMuted, kMuted),
            ],
          ),
          const SizedBox(height: Sp.x3),
          Text(p.name, style: AppText.formTitle(kInk)),
          const SizedBox(height: Sp.x2),
          Row(
            children: [
              StarRating(value: avg == 0 ? 5 : avg.round(), size: 18),
              const SizedBox(width: Sp.x2),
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
              borderRadius: BorderRadius.circular(Rd.lg),
              border: Border.all(color: kBorder),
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
                            money(p.price),
                            style: AppText.price(
                              26,
                              color: p.oldPrice != null ? kBuyGreen : kInk,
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
                      if (p.oldPrice != null) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Text(
                              money(p.oldPrice!),
                              style: dm(
                                13,
                                color: kSubtle,
                                tabular: true,
                              ).copyWith(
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
                                'Save ${moneyCompact(saving!)}',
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
                        moneyCompact(p.price * _qty),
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
          const SizedBox(height: Sp.x4),
          _deliveryCard(),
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
                    child: Text(
                      f,
                      style: dm(14, color: kInk, height: 1.45),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: Sp.x5),
          _title('Specifications'),
          LayoutBuilder(
            builder: (context, c) {
              final w = (c.maxWidth - Sp.x3) / 2;
              final specs = <(IconData, String, String)>[
                (Icons.business_outlined, 'Brand', _brandName(p)),
                (Icons.category_outlined, 'Category', p.category),
                if (p.size != null)
                  (Icons.straighten_rounded, 'Size', p.size!),
                (Icons.inventory_2_outlined, 'Sold per', p.unit),
              ];
              return Wrap(
                spacing: Sp.x3,
                runSpacing: Sp.x3,
                children: [
                  for (final s in specs)
                    _Spec(width: w, icon: s.$1, label: s.$2, value: s.$3),
                ],
              );
            },
          ),
          const SizedBox(height: Sp.x6),
          _reviews(p, reviews, avg),
          const SizedBox(height: Sp.x6),
          _title('You may also like'),
          SizedBox(
            height: 162,
            child: ListView(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              children: [
                for (final o in products.where((x) => x.id != p.id))
                  _Related(product: o, onTap: () => _select(o)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _deliveryCard() {
    return Container(
      padding: const EdgeInsets.all(Sp.x4),
      decoration: BoxDecoration(
        color: kSoftGreen.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(Rd.lg),
        border: Border.all(color: kBrandGreen.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: kSurface,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.local_shipping_outlined,
              color: kBrandGreen,
            ),
          ),
          const SizedBox(width: Sp.x3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Free factory-direct delivery',
                  style: dm(14, weight: FontWeight.w700, color: kInk),
                ),
                Text(
                  'Estimated arrival by ${deliveryEta()}',
                  style: dm(12, weight: FontWeight.w600, color: kBuyGreen),
                ),
              ],
            ),
          ),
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
                color: kSurfaceMuted,
                borderRadius: BorderRadius.circular(Rd.lg),
                border: Border.all(color: kBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      StarRating(value: r.rating, size: 16),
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

  Widget _title(String t, {double bottom = Sp.x3}) => Padding(
    padding: EdgeInsets.only(bottom: bottom),
    child: Text(
      t,
      style: urbanist(18, weight: FontWeight.w800, color: kInk),
    ),
  );

  // ------------------------------------------------------------ action bar

  Widget _actionBar(Product p) {
    return GlassPanel(
      radius: Rd.xl,
      opacity: 0.9,
      child: Padding(
        padding: const EdgeInsets.all(Sp.x3),
        child: Row(
          children: [
            _QtyPill(value: _qty, onChanged: (v) => setState(() => _qty = v)),
            const SizedBox(width: Sp.x3),
            Expanded(
              child: _ActionButton(
                color: kBrandGreen,
                onTap: _addToCart,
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
                          14,
                          weight: FontWeight.w700,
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
                          moneyCompact(p.price * _qty),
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

class _Tag extends StatelessWidget {
  const _Tag(this.icon, this.label, this.bg, this.fg);
  final IconData icon;
  final String label;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: Sp.x3, vertical: 6),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(Rd.pill),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: fg),
        const SizedBox(width: Sp.x1),
        Text(
          label,
          style: dm(12, weight: FontWeight.w700, color: fg),
        ),
      ],
    ),
  );
}

class _Spec extends StatelessWidget {
  const _Spec({
    required this.width,
    required this.icon,
    required this.label,
    required this.value,
  });
  final double width;
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    padding: const EdgeInsets.all(Sp.x3 + 2),
    decoration: BoxDecoration(
      color: kSurfaceMuted,
      borderRadius: BorderRadius.circular(Rd.lg),
      border: Border.all(color: kBorder),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 15, color: kMuted),
            const SizedBox(width: 5),
            Text(label, style: dm(12, color: kMuted)),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: dm(14, weight: FontWeight.w700, color: kInk),
        ),
      ],
    ),
  );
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
      height: Sp.control,
      decoration: BoxDecoration(
        color: kSurfaceMuted,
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
                style: dm(15, weight: FontWeight.w800, color: kInk, tabular: true),
              ),
            ),
          ),
          btn(Icons.add_rounded, 'Increase', () => onChanged(value + 1)),
        ],
      ),
    );
  }
}

class _Related extends StatelessWidget {
  const _Related({required this.product, required this.onTap});
  final Product product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: Sp.x3),
    child: SizedBox(
      width: 132,
      child: SurfaceCard(
        onTap: onTap,
        radius: Rd.lg,
        padding: const EdgeInsets.all(Sp.x2 + 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: product.photo
                      ? kSurfaceMuted
                      : product.tint.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(Rd.md),
                ),
                child: ProductImage.of(product),
              ),
            ),
            const SizedBox(height: Sp.x2),
            Text(
              product.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: dm(12, weight: FontWeight.w700, color: kInk),
            ),
            Text(
              moneyCompact(product.price),
              style: urbanist(
                14,
                weight: FontWeight.w800,
                color: kBuyGreen,
                tabular: true,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _Arrow extends StatelessWidget {
  const _Arrow(this.icon, this.onTap);
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tappable(
    onTap: onTap,
    child: SizedBox(
      width: Sp.control,
      height: Sp.control,
      child: Center(
        child: GlassCircle(size: 36, child: Icon(icon, size: 22, color: kInk)),
      ),
    ),
  );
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
      height: Sp.control,
      padding: const EdgeInsets.symmetric(horizontal: Sp.x3),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(Rd.pill),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.28),
            blurRadius: 12,
            offset: const Offset(0, 4),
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
