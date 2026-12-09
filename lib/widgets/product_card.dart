import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_state.dart';
import '../core/models.dart';
import '../core/theme.dart';
import '../pages/product_detail_page.dart';
import 'common.dart';

/// Product tile: soft tinted image stage with discount + favourite overlays,
/// then category, name, price per unit and a quick-add button.
class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product});
  final Product product;

  @override
  Widget build(BuildContext context) {
    final p = product;
    final onSale = p.oldPrice != null;
    final stage = p.photo ? kSurfaceMuted : p.tint.withValues(alpha: 0.6);
    return Semantics(
      button: true,
      label: '${p.name}, ${app.priceText(p)} per ${p.unit}',
      child: SurfaceCard(
        radius: Rd.xl,
        padding: const EdgeInsets.all(6),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => ProductDetailPage(product: p),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Container(
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        color: stage,
                        borderRadius: BorderRadius.circular(Rd.lg + 2),
                      ),
                      child: ProductImage.of(
                        p,
                        background: p.photo ? kSurfaceMuted : kSurface,
                      ),
                    ),
                  ),
                  if (p.savingPercent != null)
                    Positioned(
                      left: Sp.x2,
                      top: Sp.x2,
                      child: _Tag(
                        '-${p.savingPercent}%',
                        color: kBrandGreen,
                        textColor: Colors.white,
                      ),
                    ),
                  if (p.demo)
                    const Positioned(
                      left: Sp.x2,
                      bottom: Sp.x2,
                      child: _Tag('Est. price'),
                    ),
                  Positioned(
                    right: Sp.x1,
                    top: Sp.x1,
                    child: ListenableBuilder(
                      listenable: app,
                      builder: (_, _) {
                        final fav = app.isFavorite(p.id);
                        return Semantics(
                          button: true,
                          label: fav
                              ? 'Remove from favorites'
                              : 'Add to favorites',
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {
                              HapticFeedback.selectionClick();
                              app.toggleFavorite(p.id);
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(4),
                              child: GlassPanel(
                                radius: 17,
                                blur: 12,
                                opacity: 0.78,
                                shadow: false,
                                child: SizedBox(
                                  width: 34,
                                  height: 34,
                                  child: AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 180),
                                    transitionBuilder: (c, a) =>
                                        ScaleTransition(scale: a, child: c),
                                    child: Icon(
                                      fav
                                          ? Icons.favorite_rounded
                                          : Icons.favorite_border_rounded,
                                      key: ValueKey(fav),
                                      size: 18,
                                      color: fav ? kFavorite : kInk,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  Positioned(
                    right: Sp.x2,
                    bottom: Sp.x2,
                    child: _AddButton(product: p),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(Sp.x2, Sp.x3, Sp.x1, Sp.x1),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.category,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: dm(12, weight: FontWeight.w500, color: kSubtle),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    p.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: urbanist(16, weight: FontWeight.w600, color: kInk),
                  ),
                  const SizedBox(height: Sp.x2),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (onSale)
                              Text(
                                moneyRange(p.oldPrice! - p.markup, p.oldPrice!),
                                maxLines: 1,
                                style: dm(11, color: kSubtle, tabular: true)
                                    .copyWith(
                                      decoration: TextDecoration.lineThrough,
                                    ),
                              ),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.baseline,
                                textBaseline: TextBaseline.alphabetic,
                                children: [
                                  ListenableBuilder(
                                    listenable: app,
                                    builder: (_, _) => Text(
                                      app.priceText(p),
                                      style: AppText.price(
                                        18,
                                        color: onSale ? kBrandGreen : kInk,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    ' /${p.unit}',
                                    style: dm(
                                      12,
                                      weight: FontWeight.w500,
                                      color: kSubtle,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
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

/// Clear liquid-glass quick-add button that floats on the product photo,
/// so the picture shows through it.
class _AddButton extends StatelessWidget {
  const _AddButton({required this.product});
  final Product product;

  @override
  Widget build(BuildContext context) {
    final p = product;
    return ListenableBuilder(
      listenable: app,
      builder: (btnCtx, _) {
        final inCart = app.cart[p.id] ?? 0;
        return Semantics(
          button: true,
          label: 'Quick add ${p.name} to cart',
          child: Tappable(
            pressedScale: 0.88,
            onTap: () {
              app.addToCart(p.id, 1);
              flyToCart(btnCtx, p.image);
            },
            // Frosted glass pill: light rim, soft depth.
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(Rd.pill),
                boxShadow: [
                  BoxShadow(
                    color: kInk.withValues(alpha: 0.12),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: LiquidGlass(
                radius: 18,
                blur: 8,
                opacity: 0.18,
                shadow: false,
                child: DecoratedBox(
                  // Extra top light, like a glass lens.
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.white.withValues(alpha: 0.10),
                        Colors.transparent,
                      ],
                    ),
                  ),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOutCubic,
                    height: 36,
                    constraints: const BoxConstraints(minWidth: 36),
                    padding: EdgeInsets.symmetric(
                      horizontal: inCart > 0 ? 11 : 0,
                    ),
                    child: Center(
                      child: inCart > 0
                          ? Text(
                              '$inCart',
                              style: dm(
                                13,
                                weight: FontWeight.w700,
                                color: kInk,
                                tabular: true,
                              ),
                            )
                          : const Icon(
                              Icons.add_rounded,
                              size: 20,
                              color: kInk,
                            ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.text, {this.color, this.textColor = kMuted});
  final String text;
  final Color? color;
  final Color textColor;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: color ?? Colors.white.withValues(alpha: 0.92),
      borderRadius: BorderRadius.circular(Rd.pill),
    ),
    child: Text(
      text,
      style: dm(11, weight: FontWeight.w700, color: textColor, tabular: true),
    ),
  );
}

/// Responsive grid of product cards, used by Home and Favourites.
class ProductGrid extends StatelessWidget {
  const ProductGrid({super.key, required this.items});
  final List<Product> items;

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: Sp.page),
      sliver: SliverGrid.builder(
        // 2 columns on phones, more on tablets.
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 240,
          crossAxisSpacing: Sp.x3,
          mainAxisSpacing: Sp.x3,
          childAspectRatio: 0.64,
        ),
        itemCount: items.length,
        itemBuilder: (_, i) => _Reveal(
          index: i,
          child: ProductCard(product: items[i]),
        ),
      ),
    );
  }
}

/// Fades and lifts a card in, staggered by its position in the grid.
class _Reveal extends StatelessWidget {
  const _Reveal({required this.index, required this.child});
  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 280 + 60 * (index > 5 ? 5 : index)),
      curve: Curves.easeOutCubic,
      builder: (_, v, child) => Opacity(
        opacity: v,
        child: Transform.translate(
          offset: Offset(0, 14 * (1 - v)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}
