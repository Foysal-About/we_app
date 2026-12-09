import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_state.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import '../widgets/sheets.dart';
import 'forgot_password_page.dart';
import 'help_page.dart';
import 'orders_page.dart';
import 'shell_page.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage>
    with SingleTickerProviderStateMixin {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  final _ctaKey = GlobalKey();

  late final AnimationController _entrance;

  bool _isLogin = true;
  bool _hide = true;
  String _lang = 'EN';

  @override
  void initState() {
    super.initState();
    _entrance = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
  }

  @override
  void dispose() {
    _entrance.dispose();
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _submit() {
    if (_isLogin &&
        (_email.text.trim() != 'admin1' || _password.text != '1')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Wrong ID or password')),
      );
      return;
    }
    app.signIn(
      email: _email.text.trim(),
      name: _isLogin ? 'Foysal' : _name.text,
    );
    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (_) => const ShellPage()));
  }

  void _biometricSignIn() {
    HapticFeedback.mediumImpact();
    app.signIn(
      email: _email.text.trim(),
      name: _email.text.trim().isEmpty ? 'Foysal' : null,
    );
    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (_) => const ShellPage()));
  }

  void _openLanguageSheet() {
    showDragSheet<void>(
      context,
      title: 'Language',
      subtitle: 'Choose your preferred display language',
      child: Column(
        children: [
          SheetEntryRow(
            icon: Icons.language_rounded,
            title: 'English (EN)',
            subtitle: 'Default storefront language',
            selected: _lang == 'EN',
            onTap: () {
              setState(() => _lang = 'EN');
              Navigator.of(context).pop();
            },
          ),
          const SizedBox(height: Sp.x3),
          SheetEntryRow(
            icon: Icons.translate_rounded,
            title: 'বাংলা (BN)',
            subtitle: 'Localized Bangla labels (demo preview)',
            selected: _lang == 'BN',
            onTap: () {
              setState(() => _lang = 'BN');
              Navigator.of(context).pop();
              toast(context, 'Language set to বাংলা (demo)');
            },
          ),
        ],
      ),
    );
  }

  void _openSignUpOptions() {
    showCloseSheet<void>(
      context,
      title: 'Create a WE account',
      subtitle: 'Pick the account type that fits your orders',
      builder: (sheetCtx) => Row(
        children: [
          Expanded(
            child: ActionGridTile(
              icon: Icons.home_work_outlined,
              title: 'Personal',
              subtitle: 'Home renovations & small orders',
              color: kBrandGreen,
              onTap: () => closeSheetThen(sheetCtx, () {
                setState(() => _isLogin = false);
              }),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ActionGridTile(
              icon: Icons.engineering_outlined,
              title: 'Contractor',
              subtitle: 'Bulk cement, bricks & site delivery',
              color: kAccent,
              onTap: () => closeSheetThen(sheetCtx, () {
                setState(() => _isLogin = false);
              }),
            ),
          ),
        ],
      ),
    );
  }

  void _openOffersSheet() {
    showHeroSheet<void>(
      context,
      glowColor: kAccent,
      visual: Container(
        width: 148,
        height: 148,
        decoration: BoxDecoration(
          color: kSoftPeach,
          shape: BoxShape.circle,
          border: Border.all(color: kAccent.withValues(alpha: 0.25), width: 2),
          boxShadow: Elev.raised,
        ),
        child: const Icon(Icons.local_offer_rounded, size: 64, color: kAccent),
      ),
      title: '৳500 Off Your Order',
      subtitle:
          'Log in and enter code WE500 on a product page for instant savings on cement, bricks, and geosynthetics.',
      ctaLabel: 'Got it, let’s sign in',
      onCta: (ctx) => Navigator.of(ctx).pop(),
    );
  }

  void _ensureCtaVisible() {
    final ctx = _ctaKey.currentContext;
    if (ctx == null) return;
    Future.delayed(const Duration(milliseconds: 220), () {
      if (!mounted || !ctx.mounted) return;
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        alignment: 0.85,
      );
    });
  }

  Widget _rise(int step, Widget child) {
    final start = (step * 0.08).clamp(0.0, 0.55);
    final end = (start + 0.45).clamp(0.0, 1.0);
    final anim = CurvedAnimation(
      parent: _entrance,
      curve: Interval(start, end, curve: Curves.easeOutCubic),
    );
    return AnimatedBuilder(
      animation: anim,
      builder: (_, c) => Opacity(
        opacity: anim.value,
        child: Transform.translate(
          offset: Offset(0, 24 * (1 - anim.value)),
          child: c,
        ),
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: ContentWidth(
        maxWidth: 480,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final maxH = constraints.maxHeight;
            final compact = maxH < 720;
            final topGap = (maxH - 640).clamp(44.0, 160.0);
            final logoGap = compact ? 28.0 : 46.0;
            final rowGap = compact ? 14.0 : 18.0;

            return SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.fromLTRB(
                Sp.page,
                pad.top + Sp.x3,
                Sp.page,
                pad.bottom + Sp.x4,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: maxH - pad.top - pad.bottom - Sp.x3 - Sp.x4,
                ),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          if (!_isLogin)
                            CircleBackButton(
                              onTap: () => setState(() => _isLogin = true),
                            )
                          else
                            const SizedBox(height: 38),
                          const Spacer(),
                          _LanguagePill(code: _lang, onTap: _openLanguageSheet),
                        ],
                      ),
                      SizedBox(height: topGap * 0.45),
                      _rise(0, const WeLogo(width: 82)),
                      SizedBox(height: logoGap),
                      _rise(
                        1,
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          child: Column(
                            key: ValueKey(_isLogin),
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _isLogin
                                    ? 'Welcome back'
                                    : 'Create your account',
                                style: AppText.formTitle(kInk),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                _isLogin
                                    ? 'Sign in to order cement, bricks & geosynthetics.'
                                    : 'Set up your WE supply account in a minute.',
                                style: AppText.body(kMuted),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: compact ? 20 : 28),
                      if (!_isLogin) ...[
                        _LoginField(
                          controller: _name,
                          hint: 'Full name',
                          icon: Icons.person_outline_rounded,
                          action: TextInputAction.next,
                          onFocus: _ensureCtaVisible,
                        ),
                        SizedBox(height: rowGap),
                      ],
                      _rise(
                        2,
                        _LoginField(
                          controller: _email,
                          hint: 'Email or phone number',
                          icon: Icons.mail_outline_rounded,
                          keyboard: TextInputType.emailAddress,
                          action: TextInputAction.next,
                          onFocus: _ensureCtaVisible,
                        ),
                      ),
                      SizedBox(height: rowGap),
                      _rise(
                        3,
                        _LoginField(
                          controller: _password,
                          hint: 'Password',
                          icon: Icons.lock_outline_rounded,
                          obscure: _hide,
                          action: _isLogin
                              ? TextInputAction.done
                              : TextInputAction.next,
                          onFocus: _ensureCtaVisible,
                          onSubmitted: _isLogin ? (_) => _submit() : null,
                          suffix: IconButton(
                            tooltip: _hide ? 'Show password' : 'Hide password',
                            onPressed: () => setState(() => _hide = !_hide),
                            icon: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 180),
                              child: Icon(
                                _hide
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                key: ValueKey(_hide),
                                size: 20,
                                color: kMuted,
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (!_isLogin) ...[
                        SizedBox(height: rowGap),
                        _LoginField(
                          controller: _confirm,
                          hint: 'Confirm password',
                          icon: Icons.lock_reset_outlined,
                          obscure: _hide,
                          action: TextInputAction.done,
                          onFocus: _ensureCtaVisible,
                          onSubmitted: (_) => _submit(),
                        ),
                      ],
                      SizedBox(height: compact ? 20 : 26),
                      _rise(
                        4,
                        Container(
                          key: _ctaKey,
                          child: Row(
                            children: [
                              Expanded(
                                child: PrimaryButton(
                                  label: _isLogin ? 'Login' : 'Create account',
                                  onTap: _submit,
                                ),
                              ),
                              if (_isLogin) ...[
                                const SizedBox(width: Sp.x3),
                                Tappable(
                                  pressedScale: 0.90,
                                  onTap: _biometricSignIn,
                                  child: Semantics(
                                    button: true,
                                    label: 'Biometric sign in',
                                    child: Container(
                                      width: 52,
                                      height: 52,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: kSurface,
                                        shape: BoxShape.circle,
                                        border: Border.all(color: kBorder),
                                        boxShadow: Elev.card,
                                      ),
                                      child: const Icon(
                                        Icons.fingerprint_rounded,
                                        size: 26,
                                        color: kInk,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: Sp.x4),
                      _rise(
                        5,
                        Row(
                          children: [
                            GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: _isLogin
                                  ? _openSignUpOptions
                                  : () => setState(() => _isLogin = true),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: Sp.x1,
                                ),
                                child: Text.rich(
                                  TextSpan(
                                    children: [
                                      TextSpan(
                                        text: _isLogin
                                            ? 'New here? '
                                            : 'Already registered? ',
                                        style: dm(13, color: kMuted),
                                      ),
                                      TextSpan(
                                        text: _isLogin ? 'Sign Up' : 'Log In',
                                        style: dm(
                                          13,
                                          weight: FontWeight.w700,
                                          color: kBrandGreen,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const Spacer(),
                            if (_isLogin)
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => const ForgotPasswordPage(),
                                  ),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: Sp.x1,
                                  ),
                                  child: Text(
                                    'Forgot Password?',
                                    style: dm(
                                      13,
                                      weight: FontWeight.w600,
                                      color: kInk,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      const SizedBox(height: Sp.x6),
                      _rise(
                        6,
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _UtilityShortcut(
                              icon: Icons.local_shipping_outlined,
                              label: 'Track Order',
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const OrdersPage(),
                                ),
                              ),
                            ),
                            _UtilityShortcut(
                              icon: Icons.headset_mic_outlined,
                              label: 'Support',
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const HelpPage(),
                                ),
                              ),
                            ),
                            _UtilityShortcut(
                              icon: Icons.local_offer_outlined,
                              label: 'Offers',
                              onTap: _openOffersSheet,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _LanguagePill extends StatelessWidget {
  const _LanguagePill({required this.code, required this.onTap});
  final String code;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tappable(
      pressedScale: 0.94,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: kSurface,
          borderRadius: BorderRadius.circular(Rd.pill),
          border: Border.all(color: kBorder),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.language_rounded, size: 15, color: kMuted),
            const SizedBox(width: 6),
            Text(
              code,
              style: dm(13, weight: FontWeight.w600, color: kInk),
            ),
          ],
        ),
      ),
    );
  }
}

/// 56px height, 16px radius tactile login field with animated focus border,
/// spring-scaling leading icon (1.0 -> 1.12), animated placeholder, and
/// tap-anywhere focus support.
class _LoginField extends StatefulWidget {
  const _LoginField({
    required this.controller,
    required this.hint,
    required this.icon,
    this.suffix,
    this.obscure = false,
    this.keyboard,
    this.action,
    this.onSubmitted,
    this.onFocus,
  });

  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final Widget? suffix;
  final bool obscure;
  final TextInputType? keyboard;
  final TextInputAction? action;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onFocus;

  @override
  State<_LoginField> createState() => _LoginFieldState();
}

class _LoginFieldState extends State<_LoginField> {
  final _focus = FocusNode();
  bool _focused = false;
  bool _empty = true;

  @override
  void initState() {
    super.initState();
    _empty = widget.controller.text.isEmpty;
    widget.controller.addListener(_onText);
    _focus.addListener(_onFocusChange);
  }

  void _onText() {
    final nowEmpty = widget.controller.text.isEmpty;
    if (nowEmpty != _empty) setState(() => _empty = nowEmpty);
  }

  void _onFocusChange() {
    setState(() => _focused = _focus.hasFocus);
    if (_focus.hasFocus) widget.onFocus?.call();
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onText);
    _focus.removeListener(_onFocusChange);
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final showPlaceholder = _empty && !_focused;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _focus.requestFocus(),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: kSurface,
          borderRadius: BorderRadius.circular(Rd.lg),
          boxShadow: _focused ? null : Elev.card,
          border: Border.all(
            color: _focused ? kBrandGreen : kBorder,
            width: _focused ? 1.5 : 1.0,
          ),
        ),
        child: Row(
          children: [
            AnimatedScale(
              scale: _focused ? 1.12 : 1.0,
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutBack,
              child: Icon(
                widget.icon,
                size: 20,
                color: _focused ? kBrandGreen : kMuted,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Stack(
                alignment: Alignment.centerLeft,
                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 160),
                    transitionBuilder: (child, anim) => FadeTransition(
                      opacity: anim,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0.06, 0),
                          end: Offset.zero,
                        ).animate(anim),
                        child: child,
                      ),
                    ),
                    child: showPlaceholder
                        ? IgnorePointer(
                            key: const ValueKey('ph'),
                            child: Text(
                              widget.hint,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: dm(14, color: kSubtle),
                            ),
                          )
                        : const SizedBox.shrink(key: ValueKey('empty')),
                  ),
                  TextField(
                    controller: widget.controller,
                    focusNode: _focus,
                    obscureText: widget.obscure,
                    keyboardType: widget.keyboard,
                    textInputAction: widget.action,
                    onSubmitted: widget.onSubmitted,
                    cursorColor: kBrandGreen,
                    style: dm(15, weight: FontWeight.w500, color: kInk),
                    decoration: const InputDecoration.collapsed(hintText: ''),
                  ),
                ],
              ),
            ),
            if (widget.suffix != null) widget.suffix!,
          ],
        ),
      ),
    );
  }
}

class _UtilityShortcut extends StatelessWidget {
  const _UtilityShortcut({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tappable(
      pressedScale: 0.92,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Sp.x2, vertical: Sp.x1),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: kSurface,
                shape: BoxShape.circle,
                border: Border.all(color: kBorder),
              ),
              child: Icon(icon, size: 19, color: kInk),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: dm(12, weight: FontWeight.w600, color: kMuted),
            ),
          ],
        ),
      ),
    );
  }
}
