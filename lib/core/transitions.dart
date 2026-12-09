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

/// Plain warm canvas behind every page.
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

  // Glows were dropped for a calmer canvas; the colours stay in the API so
  // callers need no change.
  @override
  Widget build(BuildContext context) =>
      ColoredBox(color: backgroundColor, child: child);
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
                      color: Color(0x1416161A),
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
