import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/models.dart';
import '../core/theme.dart';
import 'sheets.dart';

/// Which tab of the main shell is showing (0 home … 4 profile).
final shellIndex = ValueNotifier<int>(0);

/// One way to show any product picture, everywhere: centred, never cropped,
/// smooth scaling, a soft fade-in instead of popping, and a calm fallback if
/// the file is missing. Opaque JPGs get their white background blended into
/// the surface behind them so they sit naturally on a tinted panel.
class ProductImage extends StatelessWidget {
  const ProductImage(
    this.asset, {
    super.key,
    this.background = kSurface,
    this.fit = BoxFit.contain,
  });
  final String asset;
  final BoxFit fit;

  /// Colour of the surface behind the picture (used to blend opaque JPGs).
  final Color background;

  /// Fills the frame for every product. Scene photos cover it edge to edge
  /// (the parent clips the corners); transparent cut-outs scale up to the
  /// edges with only a thin margin and are never cropped. [contain] shows a
  /// photo whole instead (hero and zoom views).
  static Widget of(
    Product p, {
    Color background = kSurface,
    bool contain = false,
  }) {
    if (!p.photo) {
      return Padding(
        padding: const EdgeInsets.all(Sp.x2),
        child: ProductImage(p.image, background: background),
      );
    }
    if (contain) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(Rd.sm),
        child: ProductImage(p.image, background: background),
      );
    }
    return SizedBox.expand(
      child: ProductImage(p.image, background: background, fit: BoxFit.cover),
    );
  }

  @override
  Widget build(BuildContext context) {
    final opaque = asset.toLowerCase().endsWith('.jpg');
    final blendBg = background.a < 1 ? kSurface : background;
    return Image.asset(
      asset,
      fit: fit,
      alignment: Alignment.center,
      filterQuality: FilterQuality.high,
      isAntiAlias: true,
      gaplessPlayback: true,
      color: opaque ? blendBg : null,
      colorBlendMode: opaque ? BlendMode.multiply : null,
      frameBuilder: (_, child, frame, sync) => sync
          ? child
          : AnimatedOpacity(
              opacity: frame == null ? 0 : 1,
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeOut,
              child: child,
            ),
      errorBuilder: (_, _, _) => const Center(
        child: Icon(Icons.image_not_supported_outlined, color: kSubtle),
      ),
    );
  }
}

/// Loads every product picture into the image cache so screens open with the
/// image already there.
void precacheProductImages(BuildContext context) {
  for (final p in products) {
    for (final path in p.images) {
      precacheImage(AssetImage(path), context);
    }
  }
}

class WeLogo extends StatelessWidget {
  const WeLogo({super.key, this.width = 90});
  final double width;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/images/we_logo.png',
    width: width,
    fit: BoxFit.contain,
  );
}

/// Circular 38px glass back button: vertical white wash + 1px gradient rim on
/// dark/gradient bars, or 1px hairline ring (ink 12%) on light frosted bars.
class CircleBackButton extends StatelessWidget {
  const CircleBackButton({super.key, this.onTap, this.onDark = false});
  final VoidCallback? onTap;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    return Tappable(
      pressedScale: 0.90,
      onTap: onTap ?? () => Navigator.of(context).maybePop(),
      child: Container(
        width: 38,
        height: 38,
        decoration: onDark
            ? BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white.withValues(alpha: 0.14),
                    Colors.white.withValues(alpha: 0.03),
                  ],
                ),
                border: Border.all(color: Colors.white.withValues(alpha: 0.24)),
              )
            : BoxDecoration(
                color: Colors.white.withValues(alpha: 0.88),
                shape: BoxShape.circle,
                border: Border.all(color: kInk.withValues(alpha: 0.12)),
                boxShadow: Elev.card,
              ),
        child: Icon(
          Icons.arrow_back_rounded,
          size: 20,
          color: onDark ? Colors.white : kInk,
        ),
      ),
    );
  }
}

/// TopBar visual mode (Section 2 Pattern A).
enum TopBarStyle { light, gradient }

/// Compact 52px edge-to-edge TopBar with circular glass back button, 180ms
/// crossfading centered title + optional subtitle, and optional trailing slot.
class AppTopBar extends StatelessWidget {
  const AppTopBar({
    super.key,
    this.title,
    this.subtitle,
    this.onBack,
    this.showBack = true,
    this.showLogo = false,
    this.trailing,
    this.style = TopBarStyle.light,
  });

  final String? title;
  final String? subtitle;
  final VoidCallback? onBack;
  final bool showBack;
  final bool showLogo;
  final Widget? trailing;
  final TopBarStyle style;

  static double heightOf(BuildContext context, {bool gradient = false}) =>
      MediaQuery.paddingOf(context).top + Sp.topBar + (gradient ? 10.0 : 0.0);

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final isGrad = style == TopBarStyle.gradient;
    final fg = isGrad ? Colors.white : kInk;

    final row = Padding(
      padding: EdgeInsets.fromLTRB(Sp.x4, top, Sp.x4, isGrad ? 10.0 : 0.0),
      child: SizedBox(
        height: Sp.topBar,
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (showBack)
              Align(
                alignment: Alignment.centerLeft,
                child: CircleBackButton(onTap: onBack, onDark: isGrad),
              ),
            if (showLogo) const WeLogo(width: 72),
            if (title != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 52),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  child: Column(
                    key: ValueKey('$title|$subtitle'),
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.topBarTitle(fg).copyWith(
                          fontSize: subtitle != null ? 18 : 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: dm(13, color: fg.withValues(alpha: 0.75)),
                        ),
                    ],
                  ),
                ),
              ),
            if (trailing != null)
              Align(alignment: Alignment.centerRight, child: trailing!),
          ],
        ),
      ),
    );

    if (isGrad) {
      return ClipRect(
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [kDarkGreen, kBrandGreen],
            ),
          ),
          child: row,
        ),
      );
    }

    return _InGlass.of(context) ? row : GlassBar(child: row);
  }
}

/// Section 3 "Big Lower Title" header placed at the top of a scroll body below
/// a compact 52px TopBar: 28px Bold title + 6px gap + 14px subtitle + 20px
/// bottom margin.
class FormSectionHeader extends StatelessWidget {
  const FormSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.horizontalPadding = 0,
    this.topSpacing = Sp.x4,
    this.bottomSpacing = Sp.x5,
  });

  final String title;
  final String? subtitle;
  final double horizontalPadding;
  final double topSpacing;
  final double bottomSpacing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        horizontalPadding,
        topSpacing,
        horizontalPadding,
        bottomSpacing,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppText.formTitle(kInk)),
          if (subtitle != null && subtitle!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(subtitle!, style: AppText.body(kMuted)),
          ],
        ],
      ),
    );
  }
}

/// The app's standard elevated card: crisp white surface, 1px hairline border,
/// and soft shadow. Pass [onTap] to make the whole card interactive.
class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(Sp.x4),
    this.radius = Rd.lg,
    this.onTap,
    this.color = kSurface,
    this.borderColor = kBorder,
  });
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final VoidCallback? onTap;
  final Color color;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(radius);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: r,
        border: Border.all(color: borderColor),
        boxShadow: Elev.card,
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: r,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: r,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// Subtle architectural neutral canvas with soft ambient sage & sandstone glows
/// behind every page.
class AuroraBackground extends StatelessWidget {
  const AuroraBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AuroraBackdrop(
      backgroundColor: kCanvas,
      primaryGlow: kBrandGreen,
      accentGlow: kAccent,
      child: child,
    );
  }
}

/// Frosted-glass surface for top headers so scrolling content blurs cleanly beneath.
class GlassBar extends StatelessWidget {
  const GlassBar({super.key, required this.child, this.padding});
  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final solid = MediaQuery.highContrastOf(context);
    final bar = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: solid ? Colors.white : Colors.white.withValues(alpha: 0.72),
        border: Border(
          bottom: BorderSide(color: Colors.black.withValues(alpha: 0.06)),
        ),
        boxShadow: solid
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 12,
                  offset: const Offset(0, 3),
                ),
              ],
      ),
      child: child,
    );
    if (solid) return bar;
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: bar,
      ),
    );
  }
}

/// Marks that an ancestor already provides the glass (see GlassHeaderColumn).
class _InGlass extends InheritedWidget {
  const _InGlass({required super.child});
  static bool of(BuildContext c) =>
      c.getInheritedWidgetOfExactType<_InGlass>() != null;
  @override
  bool updateShouldNotify(_InGlass old) => false;
}

/// Height of the glass top area, for bodies that scroll underneath it.
class GlassTopInset extends InheritedNotifier<ValueNotifier<double>> {
  const GlassTopInset({
    super.key,
    required ValueNotifier<double> inset,
    required super.child,
  }) : super(notifier: inset);

  /// Inset below the glass top area (0 outside a [GlassHeaderColumn]).
  static double of(BuildContext context) {
    final w = context.dependOnInheritedWidgetOfExactType<GlassTopInset>();
    final v = w?.notifier?.value ?? 0;
    if (w == null) return 0; // not under a glass top area
    return v > 0 ? v : PageHeader.heightOf(context);
  }
}

/// First item of a list under a [GlassHeaderColumn]: pushes the content down
/// so it starts below the glass, then scrolls up beneath it.
class GlassInsetSpacer extends StatelessWidget {
  const GlassInsetSpacer({super.key});

  @override
  Widget build(BuildContext context) =>
      SizedBox(height: GlassTopInset.of(context));
}

/// Page header: compact 52px TopBar with 38px glass circle back button,
/// centered nav title or logo, and optional trailing action.
class PageHeader extends StatelessWidget {
  const PageHeader({
    super.key,
    this.title,
    this.subtitle,
    this.onBack,
    this.showLogo = false,
    this.trailing,
    this.style = TopBarStyle.light,
  });
  final String? title;
  final String? subtitle;
  final VoidCallback? onBack;
  final bool showLogo;
  final Widget? trailing;
  final TopBarStyle style;

  /// Total height of the bar including the status-bar inset.
  static double heightOf(BuildContext context) => AppTopBar.heightOf(context);

  @override
  Widget build(BuildContext context) {
    return AppTopBar(
      title: title,
      subtitle: subtitle,
      onBack: onBack,
      showLogo: showLogo,
      trailing: trailing,
      style: style,
    );
  }
}

/// Lays out `[top widgets…, Expanded(body)]` with one glass surface over the
/// top widgets; the body fills the whole area and scrolls *under* the glass.
class GlassHeaderColumn extends StatefulWidget {
  const GlassHeaderColumn({super.key, required this.children})
    : assert(children.length >= 2);
  final List<Widget> children;

  @override
  State<GlassHeaderColumn> createState() => _GlassHeaderColumnState();
}

class _GlassHeaderColumnState extends State<GlassHeaderColumn> {
  final _topKey = GlobalKey();
  final _inset = ValueNotifier<double>(0);

  void _measure() {
    final h = _topKey.currentContext?.size?.height;
    if (h != null && h != _inset.value) _inset.value = h;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
  }

  @override
  void dispose() {
    _inset.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final last = widget.children.last;
    final top = widget.children.sublist(0, widget.children.length - 1);
    return GlassTopInset(
      inset: _inset,
      child: Stack(
        children: [
          Positioned.fill(child: last is Expanded ? last.child : last),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: NotificationListener<SizeChangedLayoutNotification>(
              onNotification: (_) {
                WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
                return true;
              },
              child: SizeChangedLayoutNotifier(
                child: _InGlass(
                  child: GlassBar(
                    child: Column(
                      key: _topKey,
                      mainAxisSize: MainAxisSize.min,
                      children: top,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Pill-shaped segmented tabs (Log In / Sign Up, Delivered / Processing …).
class PillTabs extends StatelessWidget {
  const PillTabs({
    super.key,
    required this.labels,
    required this.index,
    required this.onChanged,
    this.background = kSurfaceMuted,
  });

  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 46,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(Rd.pill),
        border: Border.all(color: kBorder),
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onChanged(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOutCubic,
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: Sp.x2),
                  decoration: BoxDecoration(
                    color: i == index ? kSurface : Colors.transparent,
                    boxShadow: i == index ? Elev.card : null,
                    borderRadius: BorderRadius.circular(Rd.pill),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      labels[i],
                      maxLines: 1,
                      style: dm(
                        13,
                        weight: i == index ? FontWeight.w700 : FontWeight.w600,
                        color: i == index ? kInk : kMuted,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.message});
  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Sp.x8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: kSurface,
                shape: BoxShape.circle,
                border: Border.all(color: kBorder),
                boxShadow: Elev.card,
              ),
              child: Icon(icon, size: 32, color: kSubtle),
            ),
            const SizedBox(height: Sp.x4),
            Text(
              message,
              textAlign: TextAlign.center,
              style: dm(14, weight: FontWeight.w500, color: kMuted),
            ),
          ],
        ),
      ),
    );
  }
}

/// Small +/- quantity control.
class QtyStepper extends StatelessWidget {
  const QtyStepper({super.key, required this.value, required this.onChanged});
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget btn(IconData i, VoidCallback f) => GestureDetector(
      onTap: f,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: kSurface,
          shape: BoxShape.circle,
          border: Border.all(color: kBorder),
        ),
        child: Icon(i, size: 16, color: kInk),
      ),
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        btn(Icons.remove, () => value > 1 ? onChanged(value - 1) : null),
        SizedBox(
          width: 40,
          child: Center(
            child: Text(
              value.toString().padLeft(2, '0'),
              style: dm(15, weight: FontWeight.w700, tabular: true),
            ),
          ),
        ),
        btn(Icons.add, () => onChanged(value + 1)),
      ],
    );
  }
}

/// Rounded text field used in forms and sheets.
class WeTextField extends StatelessWidget {
  const WeTextField({
    super.key,
    required this.label,
    required this.controller,
    this.keyboard,
    this.maxLines = 1,
    this.obscure = false,
    this.formatters,
  });

  final String label;
  final TextEditingController controller;
  final TextInputType? keyboard;
  final int maxLines;
  final bool obscure;
  final List<TextInputFormatter>? formatters;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboard,
      maxLines: maxLines,
      obscureText: obscure,
      inputFormatters: formatters,
      style: dm(14, weight: FontWeight.w500, color: kInk),
      cursorColor: kBrandGreen,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: dm(13, color: kMuted),
        filled: true,
        fillColor: kSurface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: Sp.x4,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Rd.lg),
          borderSide: const BorderSide(color: kBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Rd.lg),
          borderSide: const BorderSide(color: kBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Rd.lg),
          borderSide: const BorderSide(color: kBrandGreen, width: 1.6),
        ),
      ),
    );
  }
}

class StarRating extends StatelessWidget {
  const StarRating({
    super.key,
    required this.value,
    this.onChanged,
    this.size = 16,
  });
  final int value;
  final ValueChanged<int>? onChanged;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 5; i++)
          GestureDetector(
            onTap: onChanged == null ? null : () => onChanged!(i),
            child: Icon(
              i <= value ? Icons.star_rounded : Icons.star_border_rounded,
              size: size,
              color: const Color(0xFFF59E0B),
            ),
          ),
      ],
    );
  }
}

/// Pill button used for primary actions.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onTap,
    this.color = kBrandGreen,
    this.width,
    this.icon,
  });
  final String label;
  final VoidCallback? onTap;
  final Color color;
  final double? width;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Tappable(
      onTap: onTap,
      child: Opacity(
        opacity: enabled ? 1 : 0.45,
        child: Container(
          width: width,
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(Rd.pill),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color.lerp(color, Colors.white, 0.08)!, color],
            ),
            boxShadow: enabled
                ? [
                    BoxShadow(
                      color: color.withValues(alpha: 0.24),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: Colors.white),
                const SizedBox(width: Sp.x2),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: dm(16, weight: FontWeight.w600, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Quiet outlined pill for secondary actions next to a [PrimaryButton].
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.width,
  });
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return Tappable(
      onTap: onTap,
      child: Opacity(
        opacity: onTap == null ? 0.45 : 1,
        child: Container(
          width: width,
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: kSurface,
            borderRadius: BorderRadius.circular(Rd.pill),
            border: Border.all(color: kBorder, width: 1.2),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: kInk),
                const SizedBox(width: Sp.x2),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: dm(15, weight: FontWeight.w600, color: kInk),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Section title row with an optional trailing text action ("See all").
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.action,
    this.onAction,
    this.padding = const EdgeInsets.fromLTRB(Sp.page, Sp.x6, Sp.page, Sp.x3),
  });
  final String title;
  final String? action;
  final VoidCallback? onAction;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Text(
              title,
              style: urbanist(20, weight: FontWeight.w700, color: kInk),
            ),
          ),
          if (action != null)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onAction,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: Sp.x1),
                child: Text(
                  action!,
                  style: dm(14, weight: FontWeight.w600, color: kBrandGreen),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Centres page content and caps its width on tablets so forms and
/// checkout cards never stretch edge to edge.
class ContentWidth extends StatelessWidget {
  const ContentWidth({super.key, required this.child, this.maxWidth = 560});
  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: child,
    ),
  );
}

/// Bottom sheet with a wide drag handle, 18px Bold title, and form body
/// (Variant A Drag-Handle Sheet).
Future<T?> showFormSheet<T>(
  BuildContext context, {
  required String title,
  String? subtitle,
  required Widget child,
}) {
  return showDragSheet<T>(
    context,
    title: title,
    subtitle: subtitle,
    child: child,
  );
}

void toast(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
}

/// Adds a spring-press sink and haptic tick to any tappable widget.
class Tappable extends StatefulWidget {
  const Tappable({
    super.key,
    required this.child,
    required this.onTap,
    this.pressedScale = 0.95,
  });
  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;

  @override
  State<Tappable> createState() => _TappableState();
}

class _TappableState extends State<Tappable> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _down = true),
      onTapCancel: () => setState(() => _down = false),
      onTapUp: (_) => setState(() => _down = false),
      onTap: widget.onTap == null
          ? null
          : () {
              HapticFeedback.selectionClick();
              widget.onTap!();
            },
      child: AnimatedScale(
        scale: _down ? widget.pressedScale : 1,
        duration: Duration(milliseconds: _down ? 90 : 180),
        curve: _down ? Curves.easeOut : Curves.easeOutBack,
        child: widget.child,
      ),
    );
  }
}

/// Cart → Payment → Done progress shown through the checkout flow.
class CheckoutSteps extends StatelessWidget {
  const CheckoutSteps({super.key, required this.current});
  final int current; // 0 cart, 1 payment, 2 done

  static const _labels = ['Cart', 'Payment', 'Done'];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Sp.x8, vertical: 6),
      child: Row(
        children: [
          for (var i = 0; i < _labels.length; i++) ...[
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  width: 24,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i <= current ? kBrandGreen : kSurfaceMuted,
                    border: Border.all(
                      color: i <= current ? kBrandGreen : kBorder,
                      width: 1.5,
                    ),
                  ),
                  child: i < current
                      ? const Icon(Icons.check, size: 14, color: Colors.white)
                      : Text(
                          '${i + 1}',
                          style: dm(
                            11,
                            weight: FontWeight.w700,
                            color: i <= current ? Colors.white : kMuted,
                            tabular: true,
                          ),
                        ),
                ),
                const SizedBox(height: Sp.x1),
                Text(
                  _labels[i],
                  style: dm(
                    11,
                    weight: i == current ? FontWeight.w700 : FontWeight.w500,
                    color: i <= current ? kInk : kSubtle,
                  ),
                ),
              ],
            ),
            if (i < _labels.length - 1)
              Expanded(
                child: Container(
                  height: 2,
                  margin: const EdgeInsets.only(bottom: 18, left: 8, right: 8),
                  decoration: BoxDecoration(
                    color: i < current ? kBrandGreen : kBorder,
                    borderRadius: BorderRadius.circular(1),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

/// Frosted floating container used for floating bars, sticky pills, and overlays.
class GlassPanel extends StatelessWidget {
  const GlassPanel({
    super.key,
    required this.child,
    this.radius = 32,
    this.blur = 22,
    this.tint = Colors.white,
    this.opacity = 0.84,
    this.shadow = true,
  });

  final Widget child;
  final double radius;
  final double blur;
  final Color tint;
  final double opacity;
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    final solid = MediaQuery.highContrastOf(context);
    final r = BorderRadius.circular(radius);
    final surface = Container(
      decoration: BoxDecoration(
        borderRadius: r,
        color: solid ? kSurface : tint.withValues(alpha: opacity),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.9),
          width: 1,
        ),
      ),
      child: child,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: r,
        boxShadow: shadow ? Elev.raised : null,
      ),
      child: ClipRRect(
        borderRadius: r,
        clipBehavior: Clip.antiAlias,
        child: solid
            ? surface
            : BackdropFilter(
                filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
                child: surface,
              ),
      ),
    );
  }
}

/// Liquid-glass surface used by the floating navigation dock.
class LiquidGlass extends StatelessWidget {
  const LiquidGlass({
    super.key,
    required this.child,
    this.radius = 32,
    this.blur = 18,
    this.magnify = 1,
    this.opacity = 0.78,
    this.shadow = true,
  });

  final Widget child;
  final double radius;
  final double blur;
  final double magnify;
  final double opacity;
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    final solid = MediaQuery.highContrastOf(context);
    final r = BorderRadius.circular(radius);
    final body = CustomPaint(
      foregroundPainter: _LiquidEdge(radius),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: r,
          color: solid ? kSurface : null,
          // Light frost that is brighter at the top, like real glass.
          gradient: solid
              ? null
              : LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white.withValues(
                      alpha: (opacity + 0.18).clamp(0, 1),
                    ),
                    Colors.white.withValues(alpha: opacity.clamp(0, 1)),
                  ],
                ),
        ),
        child: DecoratedBox(
          // Soft diagonal sheen across the surface.
          decoration: BoxDecoration(
            borderRadius: r,
            gradient: solid
                ? null
                : LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    stops: const [0, 0.45, 1],
                    colors: [
                      Colors.white.withValues(alpha: 0.22),
                      Colors.white.withValues(alpha: 0),
                      Colors.white.withValues(alpha: 0.08),
                    ],
                  ),
          ),
          child: child,
        ),
      ),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: r,
        boxShadow: shadow ? Elev.raised : null,
      ),
      child: ClipRRect(
        borderRadius: r,
        child: solid
            ? body
            : BackdropFilter(
                // Blur plus a saturation lift so colours behind glow through.
                filter: ImageFilter.compose(
                  outer: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
                  inner: const ColorFilter.matrix(_saturate),
                ),
                child: body,
              ),
      ),
    );
  }
}

// 1.2x saturation colour matrix (luminance weights 0.2126/0.7152/0.0722):
// a light lift that keeps the glass neutral over strong colours.
const _saturate = <double>[
  1.15748, -0.14304, -0.01444, 0, 0, //
  -0.04252, 1.05696, -0.01444, 0, 0, //
  -0.04252, -0.14304, 1.18556, 0, 0, //
  0, 0, 0, 1, 0,
];

class _LiquidEdge extends CustomPainter {
  const _LiquidEdge(this.radius);
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rr = RRect.fromRectAndRadius(
      rect.deflate(0.6),
      Radius.circular(radius),
    );
    canvas.drawRRect(
      rr,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: 0.95),
            Colors.white.withValues(alpha: 0.35),
            kInk.withValues(alpha: 0.06),
          ],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_LiquidEdge old) => old.radius != radius;
}

/// Crisp surface box with optional width, margin, and inner padding.
class GlassBox extends StatelessWidget {
  const GlassBox({
    super.key,
    required this.child,
    this.width,
    this.padding = EdgeInsets.zero,
    this.margin = EdgeInsets.zero,
    this.radius = Rd.xl,
    this.opacity = 1,
  });
  final Widget child;
  final double? width;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final double radius;
  final double opacity;

  @override
  Widget build(BuildContext context) => Padding(
    padding: margin,
    child: SizedBox(
      width: width,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: opacity >= 0.9
              ? kSurface
              : kSurface.withValues(alpha: (opacity + 0.25).clamp(0.85, 1.0)),
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: kBorder),
          boxShadow: Elev.card,
        ),
        child: Padding(padding: padding, child: child),
      ),
    ),
  );
}

/// Round glass button (bell, search, avatar, back). Pass [child] centred
/// inside. When [onDark] is true, uses 9% white fill + 19% white border.
class GlassCircle extends StatelessWidget {
  const GlassCircle({
    super.key,
    required this.child,
    this.size = 38,
    this.onDark = false,
  });
  final Widget child;
  final double size;
  final bool onDark;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: onDark
          ? Colors.white.withValues(alpha: 0.09)
          : Colors.white.withValues(alpha: 0.88),
      shape: BoxShape.circle,
      border: Border.all(
        color: onDark
            ? Colors.white.withValues(alpha: 0.19)
            : kInk.withValues(alpha: 0.12),
      ),
      boxShadow: onDark ? null : Elev.card,
    ),
    child: Center(child: child),
  );
}

/// Friendly empty state: icon in a soft tinted circle, title, message, optional CTA.
class EmptyHero extends StatelessWidget {
  const EmptyHero({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.tint = kBeige,
    this.iconColor = kAccent,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Color tint;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Sp.x8),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 108,
                height: 108,
                decoration: BoxDecoration(
                  color: kSurface,
                  shape: BoxShape.circle,
                  border: Border.all(color: kBorder),
                  boxShadow: Elev.card,
                ),
                child: Center(
                  child: Container(
                    width: 78,
                    height: 78,
                    decoration: BoxDecoration(
                      color: iconColor.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, size: 38, color: iconColor),
                  ),
                ),
              ),
              const SizedBox(height: Sp.x6),
              Text(
                title,
                textAlign: TextAlign.center,
                style: urbanist(22, weight: FontWeight.w800, color: kInk),
              ),
              const SizedBox(height: Sp.x2),
              Text(
                message,
                textAlign: TextAlign.center,
                style: dm(14, color: kMuted, height: 1.45),
              ),
              if (actionLabel != null) ...[
                const SizedBox(height: Sp.x6),
                PrimaryButton(
                  label: actionLabel!,
                  color: kBrandGreen,
                  onTap: onAction,
                ),
              ],
              const SizedBox(height: 96),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bumped when an item lands in the cart; [CartBump] widgets bounce on it.
final cartBump = ValueNotifier<int>(0);

/// The cart icon in the bottom bar: default landing spot for [flyToCart].
final cartTabKey = GlobalKey(debugLabel: 'cartTab');

/// Flies a thumbnail of [image] from the widget at [from] into the cart
/// icon at [target] (the bottom-bar cart by default). When that icon is not
/// on screen it lands in the bottom-right corner.
void flyToCart(BuildContext from, String image, {GlobalKey? target}) {
  final overlay = Overlay.maybeOf(from, rootOverlay: true);
  final box = from.findRenderObject() as RenderBox?;
  if (overlay == null ||
      box == null ||
      !box.attached ||
      MediaQuery.disableAnimationsOf(from)) {
    cartBump.value++;
    return;
  }
  final ob = overlay.context.findRenderObject()! as RenderBox;
  Offset centre(RenderBox b) =>
      b.localToGlobal(b.size.center(Offset.zero), ancestor: ob);

  final tCtx = (target ?? cartTabKey).currentContext;
  final tBox = tCtx?.findRenderObject() as RenderBox?;
  final visible =
      tCtx != null &&
      tBox != null &&
      tBox.attached &&
      (ModalRoute.of(tCtx)?.isCurrent ?? true);
  final end = visible
      ? centre(tBox)
      : Offset(ob.size.width - 44, ob.size.height - 60);

  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => _FlyingItem(
      image: image,
      start: centre(box),
      end: end,
      onDone: () {
        entry.remove();
        cartBump.value++;
      },
    ),
  );
  overlay.insert(entry);
}

class _FlyingItem extends StatefulWidget {
  const _FlyingItem({
    required this.image,
    required this.start,
    required this.end,
    required this.onDone,
  });
  final String image;
  final Offset start;
  final Offset end;
  final VoidCallback onDone;

  @override
  State<_FlyingItem> createState() => _FlyingItemState();
}

class _FlyingItemState extends State<_FlyingItem>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 720),
  )..forward().whenComplete(widget.onDone);
  late final _t = CurvedAnimation(parent: _c, curve: Curves.easeInOutCubic);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.start, e = widget.end;
    // Control point above both ends gives the throw its arc.
    final ctrl = Offset(
      s.dx + (e.dx - s.dx) * 0.35,
      (s.dy < e.dy ? s.dy : e.dy) - 140,
    );
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _t,
        builder: (_, _) {
          final t = _t.value, u = 1 - t;
          final p = s * (u * u) + ctrl * (2 * u * t) + e * (t * t);
          final size = 58 - 36 * t;
          return Stack(
            children: [
              Positioned(
                left: p.dx - size / 2,
                top: p.dy - size / 2,
                width: size,
                height: size,
                child: Opacity(
                  opacity: t < 0.85 ? 1 : (1 - t) / 0.15,
                  child: Transform.rotate(
                    angle: t * 0.6,
                    child: Container(
                      padding: EdgeInsets.all(size * 0.12),
                      decoration: BoxDecoration(
                        color: kSurface,
                        shape: BoxShape.circle,
                        border: Border.all(color: kBorder),
                        boxShadow: Elev.raised,
                      ),
                      child: ClipOval(child: ProductImage(widget.image)),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Gives its child a quick springy pop each time [cartBump] changes.
class CartBump extends StatefulWidget {
  const CartBump({super.key, required this.child});
  final Widget child;

  @override
  State<CartBump> createState() => _CartBumpState();
}

class _CartBumpState extends State<CartBump>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 460),
  );
  late final _scale = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween(
        begin: 1.0,
        end: 1.32,
      ).chain(CurveTween(curve: Curves.easeOut)),
      weight: 35,
    ),
    TweenSequenceItem(
      tween: Tween(
        begin: 1.32,
        end: 1.0,
      ).chain(CurveTween(curve: Curves.elasticOut)),
      weight: 65,
    ),
  ]).animate(_c);

  void _pop() {
    HapticFeedback.lightImpact();
    _c.forward(from: 0);
  }

  @override
  void initState() {
    super.initState();
    cartBump.addListener(_pop);
  }

  @override
  void dispose() {
    cartBump.removeListener(_pop);
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      ScaleTransition(scale: _scale, child: widget.child);
}
