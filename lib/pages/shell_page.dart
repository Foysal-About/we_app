import 'package:flutter/material.dart';

import '../widgets/bottom_bar.dart';
import '../widgets/common.dart';
import 'cart_page.dart';
import 'favorites_page.dart';
import 'home_page.dart';
import 'profile_page.dart';

/// Main screen: the five tabs of the bottom bar with a smooth fade-and-rise
/// transition on tab switches.
class ShellPage extends StatefulWidget {
  const ShellPage({super.key});

  @override
  State<ShellPage> createState() => _ShellPageState();
}

class _ShellPageState extends State<ShellPage>
    with SingleTickerProviderStateMixin {
  static const _pages = <Widget>[
    HomePage(),
    SizedBox.shrink(), // slot 1: Search lives on Home, not its own page
    CartPage(),
    FavoritesPage(),
    ProfilePage(),
  ];

  late final AnimationController _tabCtrl;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;
  int _lastIndex = shellIndex.value;

  @override
  void initState() {
    super.initState();
    _tabCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
      value: 1,
    );
    final curved = CurvedAnimation(
      parent: _tabCtrl,
      curve: Curves.easeOutCubic,
    );
    _fade = Tween<double>(begin: 0.78, end: 1).animate(curved);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.016),
      end: Offset.zero,
    ).animate(curved);
    shellIndex.addListener(_onTabChange);
  }

  void _onTabChange() {
    if (shellIndex.value != _lastIndex) {
      _lastIndex = shellIndex.value;
      _tabCtrl.forward(from: 0);
    }
  }

  @override
  void dispose() {
    shellIndex.removeListener(_onTabChange);
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: shellIndex,
      builder: (context, index, _) => Scaffold(
        extendBody: true,
        bottomNavigationBar: WeBottomBar(
          index: index,
          onChanged: (i) {
            if (i == 1) {
              // Second tap closes search.
              if (searchFocused.value) {
                FocusManager.instance.primaryFocus?.unfocus();
              } else {
                shellIndex.value = 0;
                searchRequest.value++;
              }
            } else {
              shellIndex.value = i;
            }
          },
        ),
        body: FadeTransition(
          opacity: _fade,
          child: SlideTransition(
            position: _slide,
            child: IndexedStack(index: index, children: _pages),
          ),
        ),
      ),
    );
  }
}
