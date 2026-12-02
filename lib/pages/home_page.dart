import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../core/app_state.dart';
import '../core/models.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import '../widgets/product_card.dart';
import 'notifications_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _brand = 0;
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

  List<Product> _items(Brand brand) =>
      products.where((p) => p.brandId == brand.id).toList();

  @override
  Widget build(BuildContext context) {
    final brand = brands[_brand];
    final items = _items(brand);
    const tint = Colors.transparent;
    final q = _query.text.trim().toLowerCase();
    final searching = _focus.hasFocus || q.isNotEmpty;
    final results = q.isEmpty
        ? const <Product>[]
        : products.where((p) {
            final b = brands.firstWhere((b) => b.id == p.brandId).title;
            return p.name.toLowerCase().contains(q) ||
                b.toLowerCase().contains(q);
          }).toList();

    final scrollView = CustomScrollView(
      controller: _scroll,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverToBoxAdapter(
          child: _Header(
            controller: _query,
            focus: _focus,
            searching: searching,
            onCancel: _cancelSearch,
          ),
        ),
        if (searching && q.isEmpty)
          SliverToBoxAdapter(
            child: _Suggestions(
              onPick: (v) => _query.value = TextEditingValue(
                text: v,
                selection: TextSelection.collapsed(offset: v.length),
              ),
            ),
          )
        else if (q.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                Sp.page,
                Sp.x4,
                Sp.page,
                Sp.x3,
              ),
              child: Text(
                '${results.length} ${results.length == 1 ? 'result' : 'results'}',
                style: dm(13, color: kMuted),
              ),
            ),
          ),
          if (results.isEmpty)
            const SliverToBoxAdapter(
              child: SizedBox(
                height: 240,
                child: EmptyState(
                  icon: Icons.search_off,
                  message: 'No products match your search.',
                ),
              ),
            )
          else
            ProductGrid(items: results),
        ] else ...[
          SliverToBoxAdapter(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              decoration: BoxDecoration(
                color: tint,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(Rd.xxl),
                ),
              ),
              padding: const EdgeInsets.only(top: Sp.x6, bottom: Sp.x2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: Sp.page),
                    child: Text('Choose brand', style: _label),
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
                              selected: i == _brand,
                              onTap: () => setState(() => _brand = i),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: Sp.x6),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Sp.page),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Expanded(child: Text(brand.title, style: _label)),
                        Text(
                          '${items.length} ${items.length == 1 ? 'product' : 'products'}',
                          style: dm(12, color: kMuted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (items.isEmpty)
            SliverToBoxAdapter(
              child: Container(
                color: tint,
                height: 240,
                child: const EmptyState(
                  icon: Icons.inventory_2_outlined,
                  message: 'No products from this brand yet.',
                ),
              ),
            )
          else
            DecoratedSliver(
              decoration: BoxDecoration(color: tint),
              sliver: SliverPadding(
                padding: const EdgeInsets.only(top: Sp.x3),
                sliver: ProductGrid(items: items),
              ),
            ),
        ],
        // Room for the floating tab bar.
        SliverFillRemaining(
          hasScrollBody: false,
          child: Container(
            color: tint,
            constraints: const BoxConstraints(minHeight: 130),
          ),
        ),
      ],
    );
    return Stack(
      children: [
        scrollView,
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: ValueListenableBuilder<double>(
            valueListenable: _offset,
            builder: (_, y, child) {
              // Fades in once the big header's search field has scrolled off.
              final t = ((y - 80) / 60).clamp(0.0, 1.0);
              return IgnorePointer(
                ignoring: t == 0,
                child: Opacity(
                  opacity: t,
                  child: Transform.translate(
                    offset: Offset(0, -12 * (1 - t)),
                    child: child,
                  ),
                ),
              );
            },
            child: _StickyBar(
              onSearch: () => searchRequest.value++,
              query: _query.text,
            ),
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

/// Popular-search chips shown the moment the search field is focused.
class _Suggestions extends StatelessWidget {
  const _Suggestions({required this.onPick});
  final ValueChanged<String> onPick;

  static const _popular = ['Cement', 'OPC', 'PPC', 'Brick', 'Hollow', 'Paver'];

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
      builder: (_, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, 16 * (1 - t)),
          child: child,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Sp.page, Sp.x5, Sp.page, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Popular searches', style: _label),
            const SizedBox(height: Sp.x3),
            Wrap(
              spacing: Sp.x2,
              runSpacing: Sp.x2,
              children: [
                for (final v in _popular)
                  Tappable(
                    onTap: () => onPick(v),
                    child: GlassBox(
                      radius: Rd.pill,
                      opacity: 0.5,
                      padding: const EdgeInsets.symmetric(
                        horizontal: Sp.x4,
                        vertical: Sp.x2,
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
                          Text(v, style: dm(14, color: kInk)),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.controller,
    required this.focus,
    required this.searching,
    required this.onCancel,
  });
  final TextEditingController controller;
  final FocusNode focus;
  final bool searching;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    const fast = Duration(milliseconds: 280);
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final name = app.name.isNotEmpty ? app.name : 'Guest';
        return Padding(
          padding: EdgeInsets.fromLTRB(Sp.page, top + Sp.x2, Sp.page, Sp.x4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Greeting row folds away while searching.
              AnimatedSize(
                duration: fast,
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                child: searching
                    ? const SizedBox(width: double.infinity)
                    : Padding(
                        padding: const EdgeInsets.only(bottom: Sp.x4),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    greetingFor(),
                                    style: dm(13, color: kMuted),
                                  ),
                                  Text(
                                    name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: urbanist(
                                      22,
                                      weight: FontWeight.w700,
                                      color: kInk,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const _BellButton(),
                          ],
                        ),
                      ),
              ),
              // Search field + iOS-style Cancel that slides in.
              Row(
                children: [
                  Expanded(
                    child: AnimatedContainer(
                      duration: fast,
                      curve: Curves.easeOutCubic,
                      height: 44,
                      padding: const EdgeInsets.only(left: Sp.x4, right: Sp.x1),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(
                          alpha: searching ? 0.8 : 0.5,
                        ),
                        border: Border.all(
                          color: searching
                              ? kBrandGreen
                              : Colors.white.withValues(alpha: 0.9),
                          width: searching ? 1.6 : 1,
                        ),
                        borderRadius: BorderRadius.circular(Rd.pill),
                        boxShadow: searching
                            ? [
                                BoxShadow(
                                  color: kBrandGreen.withValues(alpha: 0.18),
                                  blurRadius: 16,
                                  offset: const Offset(0, 4),
                                ),
                              ]
                            : null,
                      ),
                      child: Row(
                        children: [
                          SvgPicture.asset(
                            'assets/icons/search_field.svg',
                            colorFilter: searching
                                ? const ColorFilter.mode(
                                    kBrandGreen,
                                    BlendMode.srcIn,
                                  )
                                : null,
                          ),
                          const SizedBox(width: Sp.x3),
                          Expanded(
                            child: TextField(
                              controller: controller,
                              focusNode: focus,
                              textInputAction: TextInputAction.search,
                              cursorColor: kBrandGreen,
                              style: dm(14, color: kInk),
                              decoration: InputDecoration.collapsed(
                                hintText: 'Search cement, bricks…',
                                hintStyle: dm(14, color: kMuted),
                              ),
                            ),
                          ),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 160),
                            transitionBuilder: (c, a) =>
                                ScaleTransition(scale: a, child: c),
                            child: controller.text.isEmpty
                                ? const SizedBox(key: ValueKey('e'), width: 8)
                                : IconButton(
                                    key: const ValueKey('c'),
                                    tooltip: 'Clear',
                                    visualDensity: VisualDensity.compact,
                                    onPressed: controller.clear,
                                    icon: const Icon(
                                      Icons.cancel,
                                      size: 18,
                                      color: kSubtle,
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
                                15,
                                weight: FontWeight.w600,
                                color: kBrandGreen,
                              ),
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Notification bell with an unread dot. Shared by the header and sticky bar.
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
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              app.markNotificationsSeen();
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const NotificationsPage()),
              );
            },
            child: GlassCircle(
              size: 40,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  const Icon(CupertinoIcons.bell, size: 21, color: kInk),
                  if (unread)
                    Positioned(
                      right: -1,
                      top: 0,
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: kFavorite,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 1.5),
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

/// Floating glass search pill + bell, pinned to the top of Home once you
/// scroll. No full-width bar: content shows around the capsule.
class _StickyBar extends StatelessWidget {
  const _StickyBar({required this.onSearch, required this.query});
  final VoidCallback onSearch;
  final String query;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Padding(
      padding: EdgeInsets.fromLTRB(Sp.page, top + Sp.x2, Sp.page, 0),
      child: Row(
        children: [
          Expanded(
            child: Tappable(
              onTap: onSearch,
              child: SizedBox(
                height: 40,
                child: GlassPanel(
                  radius: Rd.pill,
                  blur: 24,
                  opacity: 0.6,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Sp.x4),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.search_rounded,
                          size: 20,
                          color: kBrandGreen,
                        ),
                        const SizedBox(width: Sp.x2),
                        Expanded(
                          child: Text(
                            query.isEmpty ? 'Search cement, bricks…' : query,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: dm(14, color: kMuted),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: Sp.x2),
          const _BellButton(),
        ],
      ),
    );
  }
}

class _BrandTile extends StatelessWidget {
  const _BrandTile({
    required this.brand,
    required this.selected,
    required this.onTap,
  });
  final Brand brand;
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
    return Tappable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 72,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: selected ? 0.95 : 0.6),
          borderRadius: BorderRadius.circular(Rd.lg),
          border: Border.all(
            color: selected ? kBrandGreen : Colors.white,
            width: selected ? 2 : 1.2,
          ),
          boxShadow: selected ? Elev.card : null,
        ),
        // Logos are laid out for a 118x70 box; scale that box to the tile.
        child: FittedBox(
          fit: BoxFit.cover,
          clipBehavior: Clip.hardEdge,
          child: SizedBox(width: 118, height: 70, child: _logo()),
        ),
      ),
    );
  }
}
