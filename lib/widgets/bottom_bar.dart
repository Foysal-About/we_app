import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../core/app_state.dart';
import '../core/theme.dart';
import 'common.dart';

/// Floating frosted-glass tab dock with a sliding active pill and separate
/// quick-search button; content scrolls cleanly beneath (Scaffold.extendBody).
class WeBottomBar extends StatefulWidget {
  const WeBottomBar({super.key, required this.index, required this.onChanged});
  final int index;
  final ValueChanged<int> onChanged;

  // Tab indexes shown in the capsule; Search (1) is its own round button.
  static const _tabs = [0, 2, 3, 4];
  static const _icons = {
    0: 'assets/icons/nav_home.svg',
    1: 'assets/icons/nav_search.svg',
    2: 'assets/icons/nav_cart.svg',
    3: 'assets/icons/nav_heart.svg',
    4: 'assets/icons/nav_user.svg',
  };
  static const _labels = {0: 'Home', 2: 'Cart', 3: 'Saved', 4: 'Profile'};
  static const _height = 64.0;

  @override
  State<WeBottomBar> createState() => _WeBottomBarState();
}

class _WeBottomBarState extends State<WeBottomBar> {
  static const _tabs = WeBottomBar._tabs;
  static const _icons = WeBottomBar._icons;
  static const _labels = WeBottomBar._labels;
  static const _height = WeBottomBar._height;
  static const _pad = 6.0;

  bool _held = false;
  double _slot = 0;
  double _lensLeft = 0;
  int _hover = -1;

  void _start(double x) {
    HapticFeedback.mediumImpact();
    setState(() => _held = true);
    _move(x);
  }

  void _move(double x) {
    final max = _slot * (_tabs.length - 1);
    final left = (x - _pad - _slot / 2).clamp(0.0, max);
    final hover = (left / _slot).round().clamp(0, _tabs.length - 1);
    if (hover != _hover) HapticFeedback.selectionClick();
    setState(() {
      _lensLeft = left;
      _hover = hover;
    });
  }

  void _end() {
    final t = _hover < 0 ? null : _tabs[_hover];
    setState(() {
      _held = false;
      _hover = -1;
    });
    if (t != null && t != widget.index) widget.onChanged(t);
  }

  @override
  Widget build(BuildContext context) {
    final index = widget.index;
    final onChanged = widget.onChanged;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final pos = _tabs.indexOf(index);
    final lit = _held && _hover >= 0 ? _hover : pos;
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) => Padding(
        padding: EdgeInsets.fromLTRB(
          Sp.x4,
          0,
          Sp.x4,
          bottom < 12 ? 12 : bottom,
        ),
        child: Row(
          children: [
            Expanded(
              child: LiquidGlass(
                radius: 34,
                blur: 20,
                opacity: 0.84,
                child: SizedBox(
                  height: _height,
                  child: LayoutBuilder(
                    builder: (context, c) {
                      _slot = (c.maxWidth - _pad * 2) / _tabs.length;
                      final slot = _slot;
                      return GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onLongPressStart: (d) => _start(d.localPosition.dx),
                        onLongPressMoveUpdate: (d) => _move(d.localPosition.dx),
                        onLongPressEnd: (_) => _end(),
                        onHorizontalDragStart: (d) =>
                            _start(d.localPosition.dx),
                        onHorizontalDragUpdate: (d) =>
                            _move(d.localPosition.dx),
                        onHorizontalDragEnd: (_) => _end(),
                        onHorizontalDragCancel: _end,
                        child: Padding(
                          padding: const EdgeInsets.all(_pad),
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              AnimatedPositioned(
                                duration: _held
                                    ? Duration.zero
                                    : const Duration(milliseconds: 320),
                                curve: Curves.easeOutBack,
                                left: _held
                                    ? _lensLeft
                                    : slot * (pos < 0 ? 0 : pos),
                                top: 0,
                                bottom: 0,
                                width: slot,
                                child: AnimatedOpacity(
                                  duration: const Duration(milliseconds: 180),
                                  opacity: pos < 0 && !_held ? 0 : 1,
                                  child: AnimatedScale(
                                    scale: _held ? 1.08 : 1,
                                    duration: const Duration(milliseconds: 200),
                                    curve: Curves.easeOutBack,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: kBrandGreen.withValues(
                                          alpha: _held ? 0.18 : 0.12,
                                        ),
                                        borderRadius: BorderRadius.circular(28),
                                        border: Border.all(
                                          color: kBrandGreen.withValues(
                                            alpha: 0.18,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              Row(
                                children: [
                                  for (final t in _tabs)
                                    SizedBox(
                                      width: slot,
                                      child: _NavItem(
                                        icon: _icons[t]!,
                                        label: _labels[t]!,
                                        active: _tabs.indexOf(t) == lit,
                                        onTap: () {
                                          HapticFeedback.selectionClick();
                                          onChanged(t);
                                        },
                                        badge: t == 2
                                            ? app.cartCount
                                            : t == 3
                                            ? app.favorites.length
                                            : 0,
                                        badgeColor: t == 2
                                            ? kBrandGreen
                                            : kFavorite,
                                        badgeTextColor: Colors.white,
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            const SizedBox(width: Sp.x3),
            ValueListenableBuilder<bool>(
              valueListenable: searchFocused,
              builder: (context, active, _) => Semantics(
                button: true,
                selected: active,
                label: 'Search',
                child: Tappable(
                  onTap: () => onChanged(1),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 240),
                    curve: Curves.easeOutCubic,
                    width: _height,
                    height: _height,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: active
                          ? [
                              BoxShadow(
                                color: kBrandGreen.withValues(alpha: 0.35),
                                blurRadius: 20,
                                offset: const Offset(0, 6),
                              ),
                            ]
                          : Elev.raised,
                    ),
                    child: active
                        ? Container(
                            decoration: const BoxDecoration(
                              color: kBrandGreen,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: SvgPicture.asset(
                                _icons[1]!,
                                width: 24,
                                height: 24,
                                colorFilter: const ColorFilter.mode(
                                  Colors.white,
                                  BlendMode.srcIn,
                                ),
                              ),
                            ),
                          )
                        : LiquidGlass(
                            radius: _height / 2,
                            blur: 20,
                            opacity: 0.84,
                            shadow: false,
                            child: Center(
                              child: SvgPicture.asset(
                                _icons[1]!,
                                width: 24,
                                height: 24,
                                colorFilter: const ColorFilter.mode(
                                  kInk,
                                  BlendMode.srcIn,
                                ),
                              ),
                            ),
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

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
    required this.badge,
    required this.badgeColor,
    required this.badgeTextColor,
  });

  final String icon;
  final String label;
  final bool active;
  final VoidCallback onTap;
  final int badge;
  final Color badgeColor;
  final Color badgeTextColor;

  @override
  Widget build(BuildContext context) {
    final color = active ? kBrandGreen : kMuted;
    return Semantics(
      button: true,
      selected: active,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedScale(
                  scale: active ? 1.06 : 1,
                  duration: const Duration(milliseconds: 180),
                  child: SvgPicture.asset(
                    icon,
                    width: 22,
                    height: 22,
                    colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  label,
                  maxLines: 1,
                  style: dm(
                    11,
                    weight: active ? FontWeight.w700 : FontWeight.w600,
                    color: color,
                  ),
                ),
              ],
            ),
            if (badge > 0)
              Positioned(
                right: 10,
                top: 5,
                child: IgnorePointer(
                  child: Container(
                    height: 17,
                    constraints: const BoxConstraints(minWidth: 17),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: badgeColor,
                      borderRadius: BorderRadius.circular(Rd.pill),
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                    child: Text(
                      badge > 99 ? '99+' : '$badge',
                      style: dm(
                        9,
                        weight: FontWeight.w800,
                        color: badgeTextColor,
                        tabular: true,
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
