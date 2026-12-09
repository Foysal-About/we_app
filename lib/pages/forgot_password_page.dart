import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../widgets/common.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _email = TextEditingController();
  bool _sent = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GlassHeaderColumn(
        children: [
          const PageHeader(title: 'Recovery'),
          Expanded(
            child: ContentWidth(
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  Sp.page,
                  PageHeader.heightOf(context) + Sp.x2,
                  Sp.page,
                  MediaQuery.paddingOf(context).bottom + Sp.x6,
                ),
                children: [
                  const FormSectionHeader(
                    title: 'Forgot password?',
                    subtitle:
                        'Enter your phone or email and we will send you a reset link.',
                  ),
                  SurfaceCard(
                    radius: Rd.xl,
                    padding: const EdgeInsets.all(Sp.x5),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 240),
                      child: _sent ? _done(context) : _form(context),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _form(BuildContext context) => Column(
    key: const ValueKey('form'),
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: kSoftGreen,
          borderRadius: BorderRadius.circular(Rd.md),
        ),
        child: const Icon(Icons.lock_reset_rounded, color: kBrandGreen),
      ),
      const SizedBox(height: Sp.x4),
      WeTextField(
        label: 'Phone or email',
        controller: _email,
        keyboard: TextInputType.emailAddress,
      ),
      const SizedBox(height: Sp.x6),
      PrimaryButton(
        label: 'Send reset link',
        color: kBrandGreen,
        width: double.infinity,
        onTap: () => setState(() => _sent = true),
      ),
    ],
  );

  Widget _done(BuildContext context) => Column(
    key: const ValueKey('done'),
    children: [
      const SizedBox(height: Sp.x3),
      Container(
        width: 76,
        height: 76,
        decoration: const BoxDecoration(
          color: kSoftGreen,
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.mark_email_read_outlined,
          color: kBrandGreen,
          size: 36,
        ),
      ),
      const SizedBox(height: Sp.x5),
      Text(
        'Check your inbox',
        style: urbanist(22, weight: FontWeight.w700, color: kInk),
      ),
      const SizedBox(height: Sp.x2),
      Text(
        'If an account exists for ${_email.text.isEmpty ? 'that address' : _email.text}, a reset link is on its way.\n(Demo app — nothing is actually sent.)',
        textAlign: TextAlign.center,
        style: dm(14, color: kMuted, height: 1.45),
      ),
      const SizedBox(height: Sp.x6),
      PrimaryButton(
        label: 'Back to login',
        color: kInk,
        width: double.infinity,
        onTap: () => Navigator.of(context).pop(),
      ),
    ],
  );
}
