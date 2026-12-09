import 'package:flutter/material.dart';

import '../core/app_state.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import 'help_page.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListenableBuilder(
        listenable: app,
        builder: (context, _) => GlassHeaderColumn(
          children: [
            const PageHeader(title: 'Preferences'),
            Expanded(
              child: ContentWidth(
                maxWidth: 640,
                child: ListView(
                  padding: EdgeInsets.fromLTRB(
                    Sp.page,
                    PageHeader.heightOf(context) + Sp.x2,
                    Sp.page,
                    MediaQuery.paddingOf(context).bottom + Sp.x6,
                  ),
                  children: [
                    const FormSectionHeader(
                      title: 'Settings',
                      subtitle:
                          'Manage notifications, security & app preferences.',
                    ),
                    const _Section('Notifications'),
                    _Group([
                      _Switch(
                        title: 'Order updates',
                        subtitle: 'Confirmation, shipping and delivery',
                        value: app.notifyOrders,
                        onChanged: app.setNotifyOrders,
                      ),
                      _Switch(
                        title: 'Offers & promotions',
                        subtitle: 'Discounts on cement and bricks',
                        value: app.notifyOffers,
                        onChanged: app.setNotifyOffers,
                      ),
                    ]),
                    const SizedBox(height: Sp.x6),
                    const _Section('Account'),
                    _Group([
                      _Tile(
                        icon: Icons.lock_outline_rounded,
                        title: 'Change password',
                        onTap: () => _changePassword(context),
                      ),
                      _Tile(
                        icon: Icons.help_outline_rounded,
                        title: 'Help & support',
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const HelpPage()),
                        ),
                      ),
                      _Tile(
                        icon: Icons.description_outlined,
                        title: 'Terms & privacy',
                        onTap: () => toast(
                          context,
                          'Terms & privacy are not part of this demo',
                        ),
                      ),
                    ]),
                    const SizedBox(height: Sp.x6),
                    const _Section('About'),
                    const _Group([
                      _Tile(
                        icon: Icons.info_outline_rounded,
                        title: 'WE app',
                        trailing: 'Version 1.0.0',
                        onTap: null,
                      ),
                    ]),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _changePassword(BuildContext context) {
    final current = TextEditingController();
    final next = TextEditingController();
    showFormSheet<void>(
      context,
      title: 'Change password',
      child: Column(
        children: [
          WeTextField(
            label: 'Current password',
            controller: current,
            obscure: true,
          ),
          const SizedBox(height: Sp.x3),
          WeTextField(label: 'New password', controller: next, obscure: true),
          const SizedBox(height: Sp.x4),
          Builder(
            builder: (ctx) => PrimaryButton(
              label: 'Update password',
              color: kBrandGreen,
              width: double.infinity,
              onTap: () {
                Navigator.of(ctx).pop();
                toast(context, 'Password updated (demo)');
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: Sp.x2, left: Sp.x1),
    child: Text(
      text,
      style: dm(13, weight: FontWeight.w600, color: kMuted),
    ),
  );
}

/// One card holding a settings section, rows split by hairlines.
class _Group extends StatelessWidget {
  const _Group(this.children);
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SurfaceCard(
    padding: EdgeInsets.zero,
    radius: Rd.xl,
    child: Column(
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const Divider(indent: Sp.x4, endIndent: Sp.x4),
          children[i],
        ],
      ],
    ),
  );
}

class _Switch extends StatelessWidget {
  const _Switch({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(Sp.x4, Sp.x3, Sp.x3, Sp.x3),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: dm(15, weight: FontWeight.w600, color: kInk),
              ),
              Text(subtitle, style: dm(12, color: kMuted)),
            ],
          ),
        ),
        Switch(
          value: value,
          activeThumbColor: Colors.white,
          activeTrackColor: kBrandGreen,
          onChanged: onChanged,
        ),
      ],
    ),
  );
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.title,
    this.trailing,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final String? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: Sp.x4),
      child: SizedBox(
        height: 56,
        child: Row(
          children: [
            Icon(icon, size: 21, color: kInk),
            const SizedBox(width: Sp.x3 + 2),
            Expanded(
              child: Text(
                title,
                style: dm(15, weight: FontWeight.w600, color: kInk),
              ),
            ),
            if (trailing != null) Text(trailing!, style: dm(12, color: kMuted)),
            if (onTap != null)
              const Icon(Icons.chevron_right_rounded, color: kSubtle),
          ],
        ),
      ),
    ),
  );
}
