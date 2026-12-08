import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_state.dart';
import '../core/models.dart';
import '../core/theme.dart';
import '../pages/product_detail_page.dart';
import 'common.dart';

/// Product tile: tinted image stage, discount + favourite overlays, category
/// tag, title, rating/stock, price and quick-add to cart button.
class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product});
  final Product product;

  @override
  Widget build(BuildContext context) {
    final p = product;
    final onSale = p.oldPrice != null;
    final priceColor = onSale ? kBuyGreen : kInk;
    return Semantics(
      button: true,
      label: '${p.name}, ${money(p.price)} per ${p.unit}',
      child: SurfaceCard(
        radius: Rd.lg,
        padding: const EdgeInsets.all(Sp.x2),
        onTap: () => showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          sheetAnimationStyle: smoothSheetAnimation,
          builder: (_) => FractionallySizedBox(
            heightFactor: 0.94,
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(Rd.sheet),
              ),
              child: ProductDetailPage(product: p),
            ),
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
                        color: p.photo
                            ? kSurfaceMuted
                            : p.tint.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(Rd.md),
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
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: Sp.x2,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: kAccent,
                          borderRadius: BorderRadius.circular(Rd.pill),
                          boxShadow: [
                            BoxShadow(
                              color: kAccent.withValues(alpha: 0.3),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Text(
                          '-${p.savingPercent}%',
                          style: dm(
                            11,
                            weight: FontWeight.w800,
                            color: Colors.white,
                            tabular: true,
                          ),
                        ),
                      ),
                    ),
                  if (p.demo)
                    Positioned(
                      left: Sp.x2,
                      bottom: Sp.x2,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.92),
                          borderRadius: BorderRadius.circular(Rd.pill),
                          border: Border.all(color: kBorder),
                        ),
                        child: Text(
                          'EST.',
                          style: dm(10, weight: FontWeight.w800, color: kMuted),
                        ),
                      ),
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
                              child: Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.94),
                                  shape: BoxShape.circle,
                                  border: Border.all(color: kBorder),
                                  boxShadow: Elev.card,
                                ),
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 180),
                                  transitionBuilder: (c, a) =>
                                      ScaleTransition(scale: a, child: c),
                                  child: Icon(
                                    fav
                                        ? Icons.favorite_rounded
                                        : Icons.favorite_border_rounded,
                                    key: ValueKey(fav),
                                    size: 17,
                                    color: fav ? kFavorite : kMuted,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Sp.x1,
                Sp.x2 + 2,
                Sp.x1,
                Sp.x1,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          p.category.toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.sectionHeader(
                            kSubtle,
                          ).copyWith(fontSize: 10),
                        ),
                      ),
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          color: kGreen,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'In stock',
                        style: dm(11, weight: FontWeight.w600, color: kGreen),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    p.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: urbanist(15, weight: FontWeight.w700, color: kInk),
                  ),
                  const SizedBox(height: Sp.x2),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.baseline,
                                textBaseline: TextBaseline.alphabetic,
                                children: [
                                  Text(
                                    moneyCompact(p.price),
                                    style: AppText.price(
                                      18,
                                      color: priceColor,
                                    ),
                                  ),
                                  Text(
                                    ' /${p.unit}',
                                    style: dm(
                                      11,
                                      weight: FontWeight.w600,
                                      color: kMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (onSale)
                              Text(
                                moneyCompact(p.oldPrice!),
                                style: dm(
                                  11,
                                  color: kSubtle,
                                  tabular: true,
                                ).copyWith(
                                  decoration: TextDecoration.lineThrough,
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: Sp.x1),
                      ListenableBuilder(
                        listenable: app,
                        builder: (_, _) {
                          final inCart = app.cart[p.id] ?? 0;
                          return Semantics(
                            button: true,
                            label: 'Quick add ${p.name} to cart',
                            child: Tappable(
                              onTap: () {
                                app.addToCart(p.id, 1);
                                toast(context, '${p.name} added to cart');
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                height: 34,
                                constraints: const BoxConstraints(minWidth: 34),
                                padding: EdgeInsets.symmetric(
                                  horizontal: inCart > 0 ? 10 : 0,
                                ),
                                decoration: BoxDecoration(
                                  color: inCart > 0
                                      ? kBrandGreen
                                      : kSurfaceMuted,
                                  borderRadius: BorderRadius.circular(Rd.pill),
                                  border: Border.all(
                                    color: inCart > 0 ? kBrandGreen : kBorder,
                                  ),
                                ),
                                child: Center(
                                  child: inCart > 0
                                      ? Text(
                                          '$inCart',
                                          style: dm(
                                            13,
                                            weight: FontWeight.w800,
                                            color: Colors.white,
                                            tabular: true,
                                          ),
                                        )
                                      : const Icon(
                                          Icons.add_rounded,
                                          size: 19,
                                          color: kInk,
                                        ),
                                ),
                              ),
                            ),
                          );
                        },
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

/// Two-column grid of product cards, used by Home and Favourites.
class ProductGrid extends StatelessWidget {
  const ProductGrid({super.key, required this.items});
  final List<Product> items;

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: Sp.page),
      sliver: SliverGrid.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: Sp.x3,
          mainAxisSpacing: Sp.x3,
          childAspectRatio: 0.65,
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
