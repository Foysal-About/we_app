import 'dart:ui' show ImageFilter;

import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_state.dart';
import '../core/models.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import '../widgets/product_card.dart';
import '../widgets/sheets.dart';
import 'help_page.dart';
import 'notifications_page.dart';
import 'orders_page.dart';
import 'product_detail_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  /// Null means "All brands".
  int? _brand;
  bool _dealsOnly = false;
  final _scroll = ScrollController();
  final _offset = ValueNotifier<double>(0);
  final _query = TextEditingController();
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() => _offset.value = _scroll.offset);
    _query.addListener(() => setState(() {}));
    _focus.addListener(_onFocus);
    searchRequest.addListener(_focusSearch);
  }

  void _onFocus() {
    searchFocused.value = _focus.hasFocus;
    setState(() {});
  }

  void _cancelSearch() {
    _query.clear();
    _focus.unfocus();
  }

  void _focusSearch() {
    if (_scroll.hasClients) {
      _scroll.animateTo(
        0,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
      );
    }
    _focus.requestFocus();
  }

  void _pickSuggestion(String v) {
    app.addRecentSearch(v);
    _query.value = TextEditingValue(
      text: v,
      selection: TextSelection.collapsed(offset: v.length),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    precacheProductImages(context);
  }

  @override
  void dispose() {
    searchRequest.removeListener(_focusSearch);
    searchFocused.value = false;
    _query.dispose();
    _focus.dispose();
    _scroll.dispose();
    _offset.dispose();
    super.dispose();
  }

  List<Product> _filteredItems() {
    var list = _brand == null
        ? products
        : products.where((p) => p.brandId == brands[_brand!].id).toList();
    if (_dealsOnly) {
      list = list.where((p) => p.oldPrice != null).toList();
    }
    return list;
  }

  void _openQuickBrowseSheet() {
    showCloseSheet<void>(
      context,
      title: 'Browse & Quick Actions',
      subtitle: 'Filter catalog or jump straight to your orders',
      builder: (sheetCtx) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: ActionGridTile(
                  icon: Icons.grid_view_rounded,
                  title: 'All Materials',
                  subtitle: '${products.length} construction supplies',
                  color: kBrandGreen,
                  selected: _brand == null && !_dealsOnly,
                  onTap: () => closeSheetThen(sheetCtx, () {
                    setState(() {
                      _brand = null;
                      _dealsOnly = false;
                    });
                  }),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ActionGridTile(
                  icon: Icons.local_offer_outlined,
                  title: 'Special Deals',
                  subtitle: 'Price drops & promo packs',
                  color: kAccent,
                  selected: _dealsOnly,
                  onTap: () => closeSheetThen(sheetCtx, () {
                    setState(() {
                      _brand = null;
                      _dealsOnly = true;
                    });
                  }),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ActionGridTile(
                  icon: Icons.foundation_rounded,
                  title: 'Tiger Cement',
                  subtitle: 'OPC & PCC 50kg bags',
                  color: kDarkGreen,
                  selected: _brand == 0,
                  onTap: () => closeSheetThen(sheetCtx, () {
                    setState(() {
                      _dealsOnly = false;
                      _brand = 0;
                    });
                  }),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ActionGridTile(
                  icon: Icons.layers_outlined,
                  title: 'Geosynthetics',
                  subtitle: 'Geo bags, sheets & rolls',
                  color: kInfo,
                  selected: _brand == 2,
                  onTap: () => closeSheetThen(sheetCtx, () {
                    setState(() {
                      _dealsOnly = false;
                      _brand = 2;
                    });
                  }),
                ),
              ),
            ],
          ),
          const SizedBox(height: Sp.x5),
          Text('POPULAR', style: AppText.sectionHeader(kMuted)),
          const SizedBox(height: Sp.x3),
          SizedBox(
            height: 94,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: 6,
              separatorBuilder: (_, _) => const SizedBox(width: Sp.x3),
              itemBuilder: (_, i) {
                final p = products[i];
                return QuickStripItem(
                  label: p.name,
                  visual: ProductImage.of(p, background: p.tint),
                  onTap: () => closeSheetThen(sheetCtx, () {
                    showModalBottomSheet<void>(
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
                    );
                  }),
                );
              },
            ),
          ),
          const SizedBox(height: Sp.x4),
          SheetLinkRow(
            icon: Icons.receipt_long_outlined,
            label: 'Track my orders',
            subtitle: '${app.orders.length} orders on file',
            iconColor: kBrandGreen,
            onTap: () => closeSheetThen(sheetCtx, () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const OrdersPage()),
              );
            }),
          ),
          const SizedBox(height: Sp.x2),
          SheetLinkRow(
            icon: Icons.favorite_border_rounded,
            label: 'Saved materials',
            subtitle: '${app.favorites.length} favourites',
            iconColor: kFavorite,
            onTap: () => closeSheetThen(sheetCtx, () => shellIndex.value = 3),
          ),
          const SizedBox(height: Sp.x2),
          SheetLinkRow(
            icon: Icons.help_outline_rounded,
            label: 'Help & site delivery info',
            iconColor: kInfo,
            onTap: () => closeSheetThen(sheetCtx, () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const HelpPage()),
              );
            }),
          ),
        ],
      ),
    );
  }

  void _openPromoHeroSheet() {
    showHeroSheet<void>(
      context,
      glowColor: kBrandGreen,
      visual: Container(
        width: 156,
        height: 156,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [kDarkGreen, kBrandGreen],
          ),
          shape: BoxShape.circle,
          boxShadow: Elev.raised,
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.verified_rounded, size: 48, color: Colors.white),
            SizedBox(height: 6),
            Text(
              '15% OFF',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.4,
              ),
            ),
          ],
        ),
      ),
      title: 'Unlock WELCOME10',
      subtitle:
          'Save an extra 10% (15% total) across Tiger Cement, Tiger Concrete bricks, and SJIL geosynthetics.',
      ctaLabel: 'Apply WELCOME10 & Shop',
      onCta: (ctx) {
        app.applyPromo('WELCOME10');
        Navigator.of(ctx).pop();
        toast(context, 'WELCOME10 applied to your cart!');
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = _filteredItems();
    final q = _query.text.trim().toLowerCase();
    final searching = _focus.hasFocus || q.isNotEmpty;
    final results = q.isEmpty
        ? const <Product>[]
        : products.where((p) {
            final b = brands.firstWhere((b) => b.id == p.brandId).title;
            return p.name.toLowerCase().contains(q) ||
                p.category.toLowerCase().contains(q) ||
                b.toLowerCase().contains(q);
          }).toList();

    final sectionTitle = _dealsOnly
        ? 'Special Offers'
        : _brand == null
        ? 'All Products'
        : brands[_brand!].title;

    final pinnedTop = _PinnedHomeHeader.heightOf(context);

    final scrollView = CustomScrollView(
      controller: _scroll,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverToBoxAdapter(
          child: SizedBox(height: pinnedTop + Sp.x3),
        ),
        if (searching && q.isEmpty)
          SliverToBoxAdapter(
            child: _Suggestions(onPick: _pickSuggestion),
          )
        else if (q.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                Sp.page,
                Sp.x3,
                Sp.page,
                Sp.x3,
              ),
              child: Text(
                '${results.length} ${results.length == 1 ? 'result' : 'results'} for "${_query.text.trim()}"',
                style: dm(13, weight: FontWeight.w600, color: kMuted),
              ),
            ),
          ),
          if (results.isEmpty)
            const SliverToBoxAdapter(
              child: SizedBox(
                height: 240,
                child: EmptyState(
                  icon: Icons.search_off_rounded,
                  message: 'No products match your search.',
                ),
              ),
            )
          else
            ProductGrid(items: results),
        ] else ...[
          SliverToBoxAdapter(
            child: _PromoCarousel(
              onViewDeals: () => setState(() {
                _brand = null;
                _dealsOnly = true;
              }),
              onPromoTap: _openPromoHeroSheet,
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: Sp.x5, bottom: Sp.x3),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Sp.page),
                    child: Text('BRANDS', style: AppText.sectionHeader(kMuted)),
                  ),
                  const SizedBox(height: Sp.x3),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Sp.page),
                    child: Row(
                      children: [
                        for (var i = 0; i < brands.length; i++) ...[
                          if (i > 0) const SizedBox(width: Sp.x3),
                          Expanded(
                            child: _BrandTile(
                              brand: brands[i],
                              count: products
                                  .where((p) => p.brandId == brands[i].id)
                                  .length,
                              selected: _brand == i,
                              onTap: () => setState(() {
                                _dealsOnly = false;
                                _brand = _brand == i ? null : i;
                              }),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: Sp.x5),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Sp.page),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Expanded(child: Text(sectionTitle, style: _label)),
                        Text(
                          '${items.length} ${items.length == 1 ? 'product' : 'products'}',
                          style: dm(12, weight: FontWeight.w600, color: kMuted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (items.isEmpty)
            const SliverToBoxAdapter(
              child: SizedBox(
                height: 240,
                child: EmptyState(
                  icon: Icons.inventory_2_outlined,
                  message: 'No products match this filter yet.',
                ),
              ),
            )
          else
            ProductGrid(items: items),
        ],
        const SliverToBoxAdapter(child: SizedBox(height: 120)),
      ],
    );

    return Stack(
      children: [
        scrollView,
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: _PinnedHomeHeader(
            controller: _query,
            focus: _focus,
            searching: searching,
            onBrowse: _openQuickBrowseSheet,
            onCancel: _cancelSearch,
            onSubmit: app.addRecentSearch,
          ),
        ),
      ],
    );
  }
}

TextStyle get _label => urbanist(18, weight: FontWeight.w800, color: kInk);

/// Time-of-day greeting for the Home header.
String greetingFor([DateTime? now]) {
  final h = (now ?? DateTime.now()).hour;
  if (h >= 5 && h < 12) return 'Good morning';
  if (h >= 12 && h < 17) return 'Good afternoon';
  if (h >= 17 && h < 21) return 'Good evening';
  return 'Good night';
}

class _PromoCarousel extends StatefulWidget {
  const _PromoCarousel({
    required this.onViewDeals,
    required this.onPromoTap,
  });
  final VoidCallback onViewDeals;
  final VoidCallback onPromoTap;

  @override
  State<_PromoCarousel> createState() => _PromoCarouselState();
}

class _PromoCarouselState extends State<_PromoCarousel> {
  final _ctrl = PageController(viewportFraction: 0.91);
  int _page = 0;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 164,
          child: PageView(
            controller: _ctrl,
            onPageChanged: (i) => setState(() => _page = i),
            children: [
              Padding(
                padding: const EdgeInsets.only(right: Sp.x3),
                child: GestureDetector(
                  onTap: widget.onPromoTap,
                  child: Container(
                    padding: const EdgeInsets.all(Sp.x4),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(Rd.xl),
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [kDarkGreen, kBrandGreen],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: kBrandGreen.withValues(alpha: 0.22),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          right: -24,
                          bottom: -36,
                          width: 130,
                          height: 130,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withValues(alpha: 0.1),
                            ),
                          ),
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: [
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
                                      'PROMO · WELCOME10',
                                      style: dm(
                                        10,
                                        weight: FontWeight.w800,
                                        color: Colors.white,
                                        spacing: 0.5,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: Sp.x2),
                                  Text(
                                    'Save up to 15%\non your site order',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: urbanist(
                                      18,
                                      weight: FontWeight.w800,
                                      color: Colors.white,
                                      height: 1.18,
                                    ),
                                  ),
                                  const SizedBox(height: Sp.x1),
                                  Text(
                                    'Free delivery on cement, bricks & geo.',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: dm(
                                      12,
                                      color: Colors.white.withValues(alpha: 0.85),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: Sp.x3),
                            Tappable(
                              onTap: () {
                                Clipboard.setData(
                                  const ClipboardData(text: 'WELCOME10'),
                                );
                                toast(
                                  context,
                                  'WELCOME10 copied — apply in Cart!',
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: Sp.x4,
                                  vertical: Sp.x2 + 2,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(Rd.pill),
                                ),
                                child: Text(
                                  'Copy code',
                                  style: dm(
                                    12,
                                    weight: FontWeight.w800,
                                    color: kBuyGreen,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: Sp.x3),
                child: Container(
                  padding: const EdgeInsets.all(Sp.x4),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(Rd.xl),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFFC44F1E), kAccent],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: kAccent.withValues(alpha: 0.22),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: Sp.x2,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(Rd.pill),
                              ),
                              child: Text(
                                'FEATURED DEALS',
                                style: dm(
                                  10,
                                  weight: FontWeight.w800,
                                  color: Colors.white,
                                  spacing: 0.5,
                                ),
                              ),
                            ),
                            const SizedBox(height: Sp.x2),
                            Text(
                              'Geosynthetics\nprice drops',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: urbanist(
                                18,
                                weight: FontWeight.w800,
                                color: Colors.white,
                                height: 1.18,
                              ),
                            ),
                            const SizedBox(height: Sp.x1),
                            Text(
                              'Save 12% on Geo Bag & Padding.',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: dm(
                                12,
                                color: Colors.white.withValues(alpha: 0.9),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: Sp.x3),
                      Tappable(
                        onTap: widget.onViewDeals,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: Sp.x4,
                            vertical: Sp.x2 + 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(Rd.pill),
                          ),
                          child: Text(
                            'View deals',
                            style: dm(
                              12,
                              weight: FontWeight.w800,
                              color: kBrown,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: Sp.x2),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < 2; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: i == _page ? 18 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: i == _page ? kBrandGreen : kBorder,
                  borderRadius: BorderRadius.circular(Rd.pill),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// Recent & popular search chips shown when the search field is focused.
class _Suggestions extends StatelessWidget {
  const _Suggestions({required this.onPick});
  final ValueChanged<String> onPick;

  static const _popular = [
    'Cement',
    'OPC',
    'PPC',
    'Brick',
    'Hollow',
    'Paver',
    'Geo',
  ];

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
        builder: (_, t, child) => Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, 14 * (1 - t)),
            child: child,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Sp.page, Sp.x4, Sp.page, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (app.recentSearches.isNotEmpty) ...[
                Row(
                  children: [
                    Text('Recent searches', style: _label),
                    const Spacer(),
                    TextButton(
                      onPressed: app.clearRecentSearches,
                      child: Text(
                        'Clear',
                        style: dm(13, weight: FontWeight.w600, color: kMuted),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: Sp.x2),
                Wrap(
                  spacing: Sp.x2,
                  runSpacing: Sp.x2,
                  children: [
                    for (final v in app.recentSearches)
                      Tappable(
                        onTap: () => onPick(v),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: Sp.x4,
                            vertical: Sp.x2,
                          ),
                          decoration: BoxDecoration(
                            color: kSurface,
                            borderRadius: BorderRadius.circular(Rd.pill),
                            border: Border.all(color: kBorder),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.history_rounded,
                                size: 15,
                                color: kMuted,
                              ),
                              const SizedBox(width: Sp.x2),
                              Text(v, style: dm(13, weight: FontWeight.w600)),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: Sp.x6),
              ],
              Text('Popular searches', style: _label),
              const SizedBox(height: Sp.x3),
              Wrap(
                spacing: Sp.x2,
                runSpacing: Sp.x2,
                children: [
                  for (final v in _popular)
                    Tappable(
                      onTap: () => onPick(v),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: Sp.x4,
                          vertical: Sp.x2,
                        ),
                        decoration: BoxDecoration(
                          color: kSurface,
                          borderRadius: BorderRadius.circular(Rd.pill),
                          border: Border.all(color: kBorder),
                          boxShadow: Elev.card,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.trending_up_rounded,
                              size: 16,
                              color: kBrandGreen,
                            ),
                            const SizedBox(width: Sp.x2),
                            Text(
                              v,
                              style: dm(
                                13,
                                weight: FontWeight.w600,
                                color: kInk,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Notification bell with an unread dot on dark frosted glass.
class _BellButton extends StatelessWidget {
  const _BellButton();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final unread = !app.notificationsSeen && app.orders.isNotEmpty;
        return Semantics(
          button: true,
          label: 'Notifications',
          child: Tappable(
            pressedScale: 0.90,
            onTap: () {
              app.markNotificationsSeen();
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const NotificationsPage()),
              );
            },
            child: GlassCircle(
              size: 38,
              onDark: true,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  const Icon(
                    CupertinoIcons.bell,
                    size: 18,
                    color: Colors.white,
                  ),
                  if (unread)
                    Positioned(
                      right: -1,
                      top: -1,
                      child: Container(
                        width: 9,
                        height: 9,
                        decoration: BoxDecoration(
                          color: kFavorite,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: kDarkGreen,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Pattern B: Home Pinned Frosted Dashboard TopBar with avatar/greeting,
/// 38px GlassCircle actions, and integrated frosted search bar.
class _PinnedHomeHeader extends StatelessWidget {
  const _PinnedHomeHeader({
    required this.controller,
    required this.focus,
    required this.searching,
    required this.onBrowse,
    required this.onCancel,
    required this.onSubmit,
  });

  final TextEditingController controller;
  final FocusNode focus;
  final bool searching;
  final VoidCallback onBrowse;
  final VoidCallback onCancel;
  final ValueChanged<String> onSubmit;

  static double heightOf(BuildContext context) =>
      MediaQuery.paddingOf(context).top + 6 + 46 + 10 + 42 + 10;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    const fast = Duration(milliseconds: 240);
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final name = app.name.isNotEmpty ? app.name : 'Guest';
        return ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              padding: EdgeInsets.fromLTRB(Sp.page, top + 6, Sp.page, 10),
              decoration: BoxDecoration(
                color: const Color(0xFF0E2A19).withValues(alpha: 0.82),
                border: Border(
                  bottom: BorderSide(
                    color: Colors.white.withValues(alpha: 0.12),
                  ),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedSize(
                    duration: fast,
                    curve: Curves.easeOutCubic,
                    alignment: Alignment.topCenter,
                    child: searching
                        ? const SizedBox(width: double.infinity)
                        : Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: SizedBox(
                              height: 46,
                              child: Row(
                                children: [
                                  Container(
                                    width: 32,
                                    height: 32,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.white.withValues(alpha: 0.14),
                                      border: Border.all(
                                        color: Colors.white.withValues(
                                          alpha: 0.25,
                                        ),
                                      ),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      name[0].toUpperCase(),
                                      style: urbanist(
                                        14,
                                        weight: FontWeight.w800,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: Sp.x3),
                                  Expanded(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          greetingFor(),
                                          style: dm(
                                            13,
                                            weight: FontWeight.w500,
                                            color: Colors.white.withValues(
                                              alpha: 0.58,
                                            ),
                                            height: 1.15,
                                          ),
                                        ),
                                        Text(
                                          name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: urbanist(
                                            16,
                                            weight: FontWeight.w600,
                                            color: Colors.white,
                                            height: 1.18,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Semantics(
                                    button: true,
                                    label: 'Quick browse and filters',
                                    child: Tappable(
                                      pressedScale: 0.90,
                                      onTap: onBrowse,
                                      child: const GlassCircle(
                                        size: 38,
                                        onDark: true,
                                        child: Icon(
                                          Icons.tune_rounded,
                                          size: 18,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: Sp.x2),
                                  const _BellButton(),
                                ],
                              ),
                            ),
                          ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 42,
                          padding: const EdgeInsets.only(
                            left: 14,
                            right: Sp.x1,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(
                              alpha: searching ? 0.16 : 0.11,
                            ),
                            borderRadius: BorderRadius.circular(Rd.pill),
                            border: Border.all(
                              color: Colors.white.withValues(
                                alpha: searching ? 0.34 : 0.19,
                              ),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.search_rounded,
                                size: 19,
                                color: Colors.white.withValues(alpha: 0.85),
                              ),
                              const SizedBox(width: Sp.x2 + 2),
                              Expanded(
                                child: TextField(
                                  controller: controller,
                                  focusNode: focus,
                                  textInputAction: TextInputAction.search,
                                  onSubmitted: onSubmit,
                                  cursorColor: Colors.white,
                                  style: dm(
                                    14,
                                    weight: FontWeight.w500,
                                    color: Colors.white,
                                  ),
                                  decoration: InputDecoration.collapsed(
                                    hintText: 'Search cement, bricks, pavers…',
                                    hintStyle: dm(
                                      14,
                                      color: Colors.white.withValues(
                                        alpha: 0.58,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 160),
                                transitionBuilder: (c, a) =>
                                    ScaleTransition(scale: a, child: c),
                                child: controller.text.isEmpty
                                    ? const SizedBox(
                                        key: ValueKey('e'),
                                        width: 8,
                                      )
                                    : IconButton(
                                        key: const ValueKey('c'),
                                        tooltip: 'Clear',
                                        visualDensity: VisualDensity.compact,
                                        onPressed: controller.clear,
                                        icon: Icon(
                                          Icons.cancel_rounded,
                                          size: 18,
                                          color: Colors.white.withValues(
                                            alpha: 0.72,
                                          ),
                                        ),
                                      ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      AnimatedSize(
                        duration: fast,
                        curve: Curves.easeOutCubic,
                        alignment: Alignment.centerLeft,
                        child: searching
                            ? TextButton(
                                onPressed: onCancel,
                                child: Text(
                                  'Cancel',
                                  style: dm(
                                    14,
                                    weight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _BrandTile extends StatelessWidget {
  const _BrandTile({
    required this.brand,
    required this.count,
    required this.selected,
    required this.onTap,
  });
  final Brand brand;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  Widget _logo() {
    switch (brand.id) {
      case 'concrete':
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: -28,
              top: -78,
              width: 174,
              height: 238.77,
              child: Image.asset(brand.logo, fit: BoxFit.fill),
            ),
          ],
        );
      case 'sjil':
        return Padding(
          padding: const EdgeInsets.fromLTRB(Sp.x1, 5, 0, 0),
          child: Image.asset(
            brand.logo,
            width: 114,
            height: 60,
            fit: BoxFit.cover,
          ),
        );
      default:
        return Image.asset(brand.logo, fit: BoxFit.cover);
    }
  }

  @override
  Widget build(BuildContext context) {
    final shortName = brand.title.replaceAll(' Products', '');
    return Tappable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.fromLTRB(Sp.x2, Sp.x2, Sp.x2, Sp.x2 + 2),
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
          children: [
            Container(
              height: 50,
              width: double.infinity,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: kSurface,
                borderRadius: BorderRadius.circular(Rd.md),
              ),
              child: FittedBox(
                fit: BoxFit.cover,
                clipBehavior: Clip.hardEdge,
                child: SizedBox(width: 118, height: 70, child: _logo()),
              ),
            ),
            const SizedBox(height: Sp.x2),
            Text(
              shortName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: dm(
                11,
                weight: FontWeight.w700,
                color: selected ? kBuyGreen : kInk,
              ),
            ),
            Text(
              '$count items',
              style: dm(10, color: kMuted, tabular: true),
            ),
          ],
        ),
      ),
    );
  }
}
