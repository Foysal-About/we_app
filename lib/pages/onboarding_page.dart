import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../widgets/common.dart';
import 'auth_page.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _controller = PageController();
  int _page = 0;

  static const _slides = [
    _Slide(
      kind: _Art.catalog,
      eyebrow: '01 · VERIFIED MATERIALS',
      title: 'Quality cement\nand bricks',
      body:
          'Browse trusted Tiger Cement, Tiger Concrete and SJIL products in one streamlined catalog.',
    ),
    _Slide(
      kind: _Art.order,
      eyebrow: '02 · FAST CHECKOUT',
      title: 'Order in\na few taps',
      body:
          'Add to cart, apply a promo code and pay your way — card, mobile wallet, cash or bank.',
    ),
    _Slide(
      kind: _Art.track,
      eyebrow: '03 · LIVE UPDATES',
      title: 'Track every\ndelivery',
      body:
          'Follow each order from confirmation to your site or doorstep, all inside My Orders.',
    ),
  ];

  void _finish() {
    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (_) => const AuthPage()));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final last = _page == _slides.length - 1;
    final top = MediaQuery.paddingOf(context).top;
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(Sp.page, top + Sp.x3, Sp.page, 0),
            child: Row(
              children: [
                const WeLogo(width: 64),
                const Spacer(),
                TextButton(
                  onPressed: _finish,
                  child: Text(
                    'Skip',
                    style: dm(14, weight: FontWeight.w700, color: kMuted),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: PageView.builder(
              controller: _controller,
              itemCount: _slides.length,
              onPageChanged: (i) => setState(() => _page = i),
              itemBuilder: (_, i) => _SlideView(slide: _slides[i]),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(Sp.page, Sp.x2, Sp.page, bottom + 24),
            child: Row(
              children: [
                Row(
                  children: [
                    for (var i = 0; i < _slides.length; i++)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 240),
                        curve: Curves.easeOutCubic,
                        margin: const EdgeInsets.only(right: 6),
                        width: i == _page ? 28 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: i == _page ? kBrandGreen : kBorder,
                          borderRadius: BorderRadius.circular(Rd.pill),
                        ),
                      ),
                  ],
                ),
                const Spacer(),
                PrimaryButton(
                  label: last ? 'Get started' : 'Next',
                  icon: last ? Icons.arrow_forward_rounded : null,
                  color: kBrandGreen,
                  onTap: last
                      ? _finish
                      : () => _controller.nextPage(
                          duration: const Duration(milliseconds: 350),
                          curve: Curves.easeOutCubic,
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

enum _Art { catalog, order, track }

class _Slide {
  const _Slide({
    required this.kind,
    required this.eyebrow,
    required this.title,
    required this.body,
  });
  final _Art kind;
  final String eyebrow;
  final String title;
  final String body;
}

class _SlideView extends StatelessWidget {
  const _SlideView({required this.slide});
  final _Slide slide;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          flex: 6,
          child: Center(child: _Illustration(kind: slide.kind)),
        ),
        Expanded(
          flex: 4,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(Sp.page, Sp.x2, Sp.page, 0),
            child: SizedBox(
              width: double.infinity,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: Sp.x3,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: kSoftGreen,
                      borderRadius: BorderRadius.circular(Rd.pill),
                    ),
                    child: Text(
                      slide.eyebrow,
                      style: dm(
                        11,
                        weight: FontWeight.w800,
                        color: kBuyGreen,
                        spacing: 0.6,
                      ),
                    ),
                  ),
                  const SizedBox(height: Sp.x3),
                  Text(
                    slide.title,
                    style: urbanist(
                      30,
                      weight: FontWeight.w800,
                      height: 1.12,
                      color: kInk,
                    ),
                  ),
                  const SizedBox(height: Sp.x3),
                  Text(
                    slide.body,
                    style: dm(15, color: kMuted, height: 1.5),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Crisp layered card-and-badge illustration.
class _Illustration extends StatefulWidget {
  const _Illustration({required this.kind});
  final _Art kind;

  @override
  State<_Illustration> createState() => _IllustrationState();
}

class _IllustrationState extends State<_Illustration>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Widget _float(double phase, Widget child) => AnimatedBuilder(
    animation: _c,
    builder: (_, c) => Transform.translate(
      offset: Offset(
        0,
        5 * (Curves.easeInOut.transform((_c.value + phase) % 1) - 0.5) * 2,
      ),
      child: c,
    ),
    child: child,
  );

  Widget _chip(IconData icon, String label, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: Sp.x3, vertical: Sp.x2),
    decoration: BoxDecoration(
      color: kSurface,
      borderRadius: BorderRadius.circular(Rd.pill),
      border: Border.all(color: kBorder),
      boxShadow: Elev.card,
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 17, color: color),
        const SizedBox(width: Sp.x2),
        Text(
          label,
          style: dm(13, weight: FontWeight.w700, color: kInk),
        ),
      ],
    ),
  );

  Widget _badge(IconData icon, Color color, {double size = 44}) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(size * 0.3),
    ),
    child: Icon(icon, color: color, size: size * 0.52),
  );

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 316,
      height: 320,
      child: switch (widget.kind) {
        _Art.catalog => _catalog(),
        _Art.order => _order(),
        _Art.track => _track(),
      },
    );
  }

  Widget _catalog() => Stack(
    alignment: Alignment.center,
    children: [
      Container(
        width: 260,
        height: 260,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              kBrandGreen.withValues(alpha: 0.12),
              kBrandGreen.withValues(alpha: 0.02),
            ],
          ),
          border: Border.all(color: kBrandGreen.withValues(alpha: 0.12)),
        ),
      ),
      _float(
        0,
        SurfaceCard(
          radius: Rd.xxl,
          padding: const EdgeInsets.all(Sp.x6),
          child: _badge(Icons.domain_rounded, kBrandGreen, size: 104),
        ),
      ),
      Positioned(
        top: 28,
        left: 0,
        child: _float(
          0.3,
          _chip(Icons.verified_rounded, 'Trusted', kBrandGreen),
        ),
      ),
      Positioned(
        top: 88,
        right: 0,
        child: _float(0.6, _chip(Icons.layers_rounded, 'Cement', kAccent)),
      ),
      Positioned(
        bottom: 40,
        left: 8,
        child: _float(0.15, _chip(Icons.grid_view_rounded, 'Bricks', kBrown)),
      ),
      Positioned(
        bottom: 16,
        right: 22,
        child: _float(0.8, _chip(Icons.foundation_rounded, 'Blocks', kInk)),
      ),
    ],
  );

  Widget _order() => Stack(
    alignment: Alignment.center,
    children: [
      _float(
        0,
        SizedBox(
          width: 204,
          height: 296,
          child: SurfaceCard(
            radius: Rd.xxl,
            padding: const EdgeInsets.all(Sp.x4),
            child: Column(
              children: [
                Container(
                  height: 36,
                  decoration: BoxDecoration(
                    color: kSurfaceMuted,
                    borderRadius: BorderRadius.circular(Rd.pill),
                    border: Border.all(color: kBorder),
                  ),
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.symmetric(horizontal: Sp.x3),
                  child: const Icon(
                    Icons.search_rounded,
                    size: 18,
                    color: kMuted,
                  ),
                ),
                const SizedBox(height: Sp.x4),
                for (var i = 0; i < 2; i++) ...[
                  Row(
                    children: [
                      _badge(
                        i == 0
                            ? Icons.layers_rounded
                            : Icons.grid_view_rounded,
                        i == 0 ? kAccent : kBrandGreen,
                        size: 44,
                      ),
                      const SizedBox(width: Sp.x3),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              height: 8,
                              decoration: BoxDecoration(
                                color: kSurfaceMuted,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            const SizedBox(height: 6),
                            FractionallySizedBox(
                              widthFactor: 0.6,
                              child: Container(
                                height: 8,
                                decoration: BoxDecoration(
                                  color: kSurfaceMuted,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: Sp.x3),
                ],
                const Spacer(),
                Container(
                  height: 40,
                  decoration: BoxDecoration(
                    color: kBrandGreen,
                    borderRadius: BorderRadius.circular(Rd.pill),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    'Place order',
                    style: dm(
                      13,
                      weight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      Positioned(
        top: 22,
        right: 0,
        child: _float(
          0.4,
          _chip(Icons.add_shopping_cart_rounded, 'Added', kBrandGreen),
        ),
      ),
      Positioned(
        bottom: 48,
        left: 0,
        child: _float(
          0.7,
          _chip(Icons.local_offer_rounded, 'WELCOME10', kAccent),
        ),
      ),
    ],
  );

  Widget _track() {
    const steps = [
      ('Confirmed', Icons.check_circle_rounded, true),
      ('Packed', Icons.inventory_2_rounded, true),
      ('On the way', Icons.local_shipping_rounded, true),
      ('Delivered', Icons.home_rounded, false),
    ];
    return Stack(
      alignment: Alignment.center,
      children: [
        _float(
          0,
          SizedBox(
            width: 248,
            child: SurfaceCard(
              radius: Rd.xxl,
              padding: const EdgeInsets.all(Sp.x5),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < steps.length; i++)
                    Row(
                      children: [
                        Column(
                          children: [
                            _badge(
                              steps[i].$2,
                              steps[i].$3 ? kBrandGreen : kSubtle,
                              size: 38,
                            ),
                            if (i < steps.length - 1)
                              Container(
                                width: 3,
                                height: 20,
                                color: steps[i + 1].$3 ? kBrandGreen : kBorder,
                              ),
                          ],
                        ),
                        const SizedBox(width: Sp.x3),
                        Padding(
                          padding: EdgeInsets.only(
                            bottom: i < steps.length - 1 ? 20 : 0,
                          ),
                          child: Text(
                            steps[i].$1,
                            style: dm(
                              15,
                              weight: steps[i].$3
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: steps[i].$3 ? kInk : kSubtle,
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
        Positioned(
          top: 6,
          right: 0,
          child: _float(
            0.5,
            _chip(Icons.schedule_rounded, 'Est. 5 days', kBrandGreen),
          ),
        ),
      ],
    );
  }
}
