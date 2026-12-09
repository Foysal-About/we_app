import 'dart:async';

import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../widgets/common.dart';
import 'onboarding_page.dart';

/// Brief branded splash, then onboarding.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 1800), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        PageRouteBuilder<void>(
          transitionDuration: const Duration(milliseconds: 480),
          pageBuilder: (_, _, _) =>
              const AuroraBackground(child: OnboardingPage()),
          transitionsBuilder: (_, a, _, child) {
            final curved = CurvedAnimation(
              parent: a,
              curve: Curves.easeOutCubic,
            );
            return FadeTransition(
              opacity: curved,
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.97, end: 1.0).animate(curved),
                child: child,
              ),
            );
          },
        ),
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          Center(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 850),
              curve: Curves.easeOutBack,
              builder: (_, v, child) => Opacity(
                opacity: v.clamp(0, 1),
                child: Transform.scale(scale: 0.84 + 0.16 * v, child: child),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const WeLogo(width: 132),
                  const SizedBox(height: Sp.x6),
                  Text(
                    'Build with confidence',
                    style: urbanist(22, weight: FontWeight.w700, color: kInk),
                  ),
                  const SizedBox(height: Sp.x1),
                  Text(
                    'Cement  ·  Concrete  ·  Geosynthetics',
                    style: dm(13, weight: FontWeight.w500, color: kSubtle),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: bottom + Sp.x8,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 1650),
              curve: Curves.easeInOut,
              builder: (_, v, _) => Center(
                child: SizedBox(
                  width: 120,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(Rd.pill),
                    child: LinearProgressIndicator(
                      value: v,
                      minHeight: 3,
                      backgroundColor: kBorder,
                      valueColor: const AlwaysStoppedAnimation(kBrandGreen),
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
