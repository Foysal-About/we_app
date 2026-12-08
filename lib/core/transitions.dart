import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';

/// Shared modal sheet animation style for smooth 360ms glide-up and 260ms
/// close transitions.
const smoothSheetAnimation = AnimationStyle(
  duration: Duration(milliseconds: 360),
  reverseDuration: Duration(milliseconds: 260),
  curve: Curves.easeOutCubic,
  reverseCurve: Curves.easeInCubic,
);

/// Subtle architectural neutral canvas with soft ambient radial glows.
class AuroraBackdrop extends StatelessWidget {
  const AuroraBackdrop({
    super.key,
    required this.child,
    required this.backgroundColor,
    required this.primaryGlow,
    required this.accentGlow,
  });

  final Widget child;
  final Color backgroundColor;
  final Color primaryGlow;
  final Color accentGlow;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(color: backgroundColor),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            top: -120,
            right: -90,
            width: 340,
            height: 340,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      primaryGlow.withValues(alpha: 0.08),
                      primaryGlow.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 180,
            left: -140,
            width: 320,
            height: 320,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      accentGlow.withValues(alpha: 0.06),
                      accentGlow.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

/// Smooth opaque page transition builder:
/// - Wraps each route in an opaque [AuroraBackdrop] so incoming & outgoing
///   pages never ghost over each other.
/// - Adds a soft leading-edge elevation shadow on the incoming route.
/// - Applies a gentle depth scrim on the outgoing route via
///   [secondaryAnimation].
/// - Preserves native interactive swipe-back gestures via
///   [CupertinoPageTransitionsBuilder].
class SmoothPageTransitionsBuilder extends PageTransitionsBuilder {
  const SmoothPageTransitionsBuilder({
    required this.backgroundColor,
    required this.primaryGlow,
    required this.accentGlow,
  });

  final Color backgroundColor;
  final Color primaryGlow;
  final Color accentGlow;

  static const _cupertino = CupertinoPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final backedChild = AnimatedBuilder(
      animation: Listenable.merge([animation, secondaryAnimation]),
      builder: (context, inner) {
        final entering =
            animation.status == AnimationStatus.forward ||
            animation.status == AnimationStatus.reverse;
        final scrimAlpha = (secondaryAnimation.value * 0.07).clamp(0.0, 0.07);

        return DecoratedBox(
          decoration: BoxDecoration(
            boxShadow: entering
                ? const [
                    BoxShadow(
                      color: Color(0x180B1F12),
                      blurRadius: 24,
                      offset: Offset(-6, 0),
                    ),
                  ]
                : null,
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              inner!,
              if (scrimAlpha > 0.001)
                IgnorePointer(
                  child: ColoredBox(
                    color: Colors.black.withValues(alpha: scrimAlpha),
                  ),
                ),
            ],
          ),
        );
      },
      child: AuroraBackdrop(
        backgroundColor: backgroundColor,
        primaryGlow: primaryGlow,
        accentGlow: accentGlow,
        child: child,
      ),
    );

    return _cupertino.buildTransitions<T>(
      route,
      context,
      animation,
      secondaryAnimation,
      backedChild,
    );
  }
}
