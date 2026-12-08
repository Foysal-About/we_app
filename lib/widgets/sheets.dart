import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme.dart';

/// Wide drag handle (100x4 pill inside a 48px touch target).
class AppSheetDragHandle extends StatelessWidget {
  const AppSheetDragHandle({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      width: double.infinity,
      child: Center(
        child: Container(
          width: 100,
          height: 4,
          decoration: BoxDecoration(
            color: kMuted.withValues(alpha: 0.38),
            borderRadius: BorderRadius.circular(Rd.pill),
          ),
        ),
      ),
    );
  }
}

/// Closes a sheet smoothly before running [after] navigation/action.
void closeSheetThen(BuildContext sheetContext, VoidCallback after) {
  final nav = Navigator.of(sheetContext);
  nav.pop();
  WidgetsBinding.instance.addPostFrameCallback((_) => after());
}

/// Variant A: Drag-Handle Sheet with 28px top corners, 100x4 drag handle,
/// 18px Bold title + subtitle + optional search field + divider.
Future<T?> showDragSheet<T>(
  BuildContext context, {
  required String title,
  String? subtitle,
  Widget? searchField,
  required Widget child,
  bool isScrollable = true,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: kSurface,
    sheetAnimationStyle: smoothSheetAnimation,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(Rd.sheet)),
    ),
    builder: (ctx) {
      final bottomInset = MediaQuery.viewInsetsOf(ctx).bottom;
      final bottomPad = MediaQuery.paddingOf(ctx).bottom;
      final header = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppSheetDragHandle(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Sp.x6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppText.sheetTitle(kInk)),
                if (subtitle != null) ...[
                  const SizedBox(height: Sp.x1),
                  Text(
                    subtitle,
                    style: dm(13, color: kMuted, height: 18 / 13),
                  ),
                ],
                if (searchField != null) ...[
                  const SizedBox(height: Sp.x3),
                  searchField,
                ],
              ],
            ),
          ),
          const SizedBox(height: Sp.x4),
          const Divider(height: 1),
        ],
      );

      final body = Padding(
        padding: EdgeInsets.fromLTRB(
          Sp.x6,
          Sp.x4,
          Sp.x6,
          bottomInset + (bottomPad > 12 ? bottomPad : Sp.x6),
        ),
        child: child,
      );

      return ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(ctx).height * 0.88,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            header,
            if (isScrollable)
              Flexible(
                child: SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: body,
                ),
              )
            else
              body,
          ],
        ),
      );
    },
  );
}

/// GlassCard: 16px rounded card with soft shadow, subtle gradient border, and
/// vertical white sheen (used inside Variant A drag-handle sheets).
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.onTap,
    this.selected = false,
    this.padding = const EdgeInsets.all(Sp.x3 + 2),
  });

  final Widget child;
  final VoidCallback? onTap;
  final bool selected;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(Rd.lg);
    return Container(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D0B1F12),
            blurRadius: 12,
            offset: Offset(0, 3),
          ),
        ],
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: selected
              ? [kBrandGreen.withValues(alpha: 0.45), kBrandGreen]
              : [
                  Colors.white.withValues(alpha: 0.9),
                  kBorder.withValues(alpha: 0.95),
                ],
        ),
      ),
      padding: EdgeInsets.all(selected ? 1.4 : 0.85),
      child: Material(
        color: Colors.transparent,
        borderRadius: borderRadius,
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: borderRadius,
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: selected
                  ? [
                      kSoftGreen.withValues(alpha: 0.55),
                      kSoftGreen.withValues(alpha: 0.28),
                    ]
                  : [Colors.white, kCanvas.withValues(alpha: 0.72)],
            ),
          ),
          child: InkWell(
            onTap: onTap == null
                ? null
                : () {
                    HapticFeedback.selectionClick();
                    onTap!();
                  },
            borderRadius: borderRadius,
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
    );
  }
}

/// Option row inside a Variant A sheet: 16px GlassCard with a 42x42 (12px
/// radius) icon box, label, optional subtitle, and trailing chevron/status.
class SheetEntryRow extends StatelessWidget {
  const SheetEntryRow({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.iconColor = kBrandGreen,
    this.selected = false,
    this.trailing,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Color iconColor;
  final bool selected;
  final Widget? trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      selected: selected,
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: selected ? kBrandGreen : iconColor.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(Rd.md),
            ),
            child: Icon(
              icon,
              size: 20,
              color: selected ? Colors.white : iconColor,
            ),
          ),
          const SizedBox(width: Sp.x3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: dm(14, weight: FontWeight.w600, color: kInk),
                ),
                if (subtitle != null && subtitle!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: dm(12, color: kMuted, height: 16 / 12),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: Sp.x2),
          trailing ??
              Icon(
                selected
                    ? Icons.check_circle_rounded
                    : Icons.chevron_right_rounded,
                size: 20,
                color: selected ? kBrandGreen : kSubtle,
              ),
        ],
      ),
    );
  }
}

/// Variant B header: 16px Medium muted title (+ optional 13px subtitle) on left,
/// 32x32 circular close X button on right, and 16px gap below.
class SheetHeader extends StatelessWidget {
  const SheetHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.onClose,
  });

  final String title;
  final String? subtitle;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: dm(16, weight: FontWeight.w600, color: kMuted),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(subtitle!, style: dm(13, color: kSubtle)),
                  ],
                ],
              ),
            ),
            const SizedBox(width: Sp.x3),
            Material(
              color: kSurfaceMuted,
              shape: const CircleBorder(),
              child: InkWell(
                onTap: onClose ?? () => Navigator.of(context).pop(),
                customBorder: const CircleBorder(),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: kBorder),
                  ),
                  child: const Icon(
                    Icons.close_rounded,
                    size: 17,
                    color: kInk,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: Sp.x4),
      ],
    );
  }
}

/// Variant B: Handleless Close-X Sheet (28px top corners, padding 20/22/20/24).
Future<T?> showCloseSheet<T>(
  BuildContext context, {
  required String title,
  String? subtitle,
  required Widget Function(BuildContext sheetContext) builder,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: kSurface,
    sheetAnimationStyle: smoothSheetAnimation,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(Rd.sheet)),
    ),
    builder: (ctx) {
      final bottomPad = MediaQuery.paddingOf(ctx).bottom;
      return ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(ctx).height * 0.86,
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            Sp.x5,
            22,
            Sp.x5,
            (bottomPad > 0 ? bottomPad : 0) + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SheetHeader(title: title, subtitle: subtitle),
              builder(ctx),
            ],
          ),
        ),
      );
    },
  );
}

/// Variant B 2-column action grid tile: 15px radius, minHeight 124, 50px icon
/// circle, 15px Medium title, 11px muted subtitle.
class ActionGridTile extends StatelessWidget {
  const ActionGridTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.color = kBrandGreen,
    this.selected = false,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(15);
    return Material(
      color: selected ? kSoftGreen.withValues(alpha: 0.45) : kCanvas,
      borderRadius: radius,
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        borderRadius: radius,
        child: Container(
          constraints: const BoxConstraints(minHeight: 124),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: selected ? kBrandGreen : kBorder,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 24, color: color),
              ),
              const SizedBox(height: Sp.x3),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: dm(15, weight: FontWeight.w600, color: kInk),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: dm(11, color: kMuted, height: 15 / 11),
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

/// Variant B horizontal quick-strip item: 52px stroked circular thumbnail +
/// 2-line caption.
class QuickStripItem extends StatelessWidget {
  const QuickStripItem({
    super.key,
    required this.label,
    required this.visual,
    required this.onTap,
  });

  final String label;
  final Widget visual;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: SizedBox(
        width: 68,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 52,
              height: 52,
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: kSurface,
                border: Border.all(color: kBorder, width: 1.5),
              ),
              child: ClipOval(child: visual),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: dm(11, weight: FontWeight.w500, color: kInk, height: 1.2),
            ),
          ],
        ),
      ),
    );
  }
}

/// Variant B link row: 63px height, 10px radius, 31px icon circle + label +
/// trailing chevron.
class SheetLinkRow extends StatelessWidget {
  const SheetLinkRow({
    super.key,
    required this.icon,
    required this.label,
    this.subtitle,
    this.iconColor = kBrandGreen,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String? subtitle;
  final Color iconColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(10);
    return Material(
      color: kCanvas,
      borderRadius: radius,
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        borderRadius: radius,
        child: Container(
          height: 63,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: kBorder),
          ),
          child: Row(
            children: [
              Container(
                width: 31,
                height: 31,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 17, color: iconColor),
              ),
              const SizedBox(width: Sp.x3),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: dm(14, weight: FontWeight.w600, color: kInk),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: dm(11, color: kMuted),
                      ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, size: 20, color: kSubtle),
            ],
          ),
        ),
      ),
    );
  }
}

/// Section 3: Hero Bottom Sheet — 100x4 drag handle, large centered visual
/// with soft radial brand glow, 28px Bold big lower title + centered 16px
/// subtitle, flexible spacer, and full-width 56px CTA (12px radius).
Future<T?> showHeroSheet<T>(
  BuildContext context, {
  required Widget visual,
  required String title,
  required String subtitle,
  required String ctaLabel,
  required void Function(BuildContext sheetContext) onCta,
  Color glowColor = kBrandGreen,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: kSurface,
    sheetAnimationStyle: smoothSheetAnimation,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(Rd.sheet)),
    ),
    builder: (ctx) {
      final bottomPad = MediaQuery.paddingOf(ctx).bottom;
      return ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(ctx).height * 0.85,
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            Sp.x6,
            0,
            Sp.x6,
            (bottomPad > 12 ? bottomPad : Sp.x5),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const AppSheetDragHandle(),
              const SizedBox(height: Sp.x2),
              SizedBox(
                height: 240,
                width: double.infinity,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 220,
                      height: 220,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            glowColor.withValues(alpha: 0.22),
                            glowColor.withValues(alpha: 0.0),
                          ],
                        ),
                      ),
                    ),
                    visual,
                  ],
                ),
              ),
              const SizedBox(height: Sp.x4),
              Text(
                title,
                textAlign: TextAlign.center,
                style: AppText.formTitle(kInk),
              ),
              const SizedBox(height: Sp.x2),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: dm(16, color: kMuted, height: 22 / 16),
              ),
              const SizedBox(height: Sp.x8),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton(
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    onCta(ctx);
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: kBrandGreen,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(Rd.md),
                    ),
                    textStyle: dm(16, weight: FontWeight.w700),
                  ),
                  child: Text(ctaLabel),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
