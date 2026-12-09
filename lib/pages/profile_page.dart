import 'package:flutter/material.dart';

import '../core/app_state.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import 'addresses_page.dart';
import 'auth_page.dart';
import 'help_page.dart';
import 'orders_page.dart';
import 'reviews_page.dart';
import 'saved_cards_page.dart';
import 'settings_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  void _open(BuildContext context, Widget page) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));

  void _edit(BuildContext context) {
    final name = TextEditingController(text: app.name);
    final email = TextEditingController(text: app.email);
    showFormSheet<void>(
      context,
      title: 'Edit profile',
      child: Column(
        children: [
          WeTextField(label: 'Full name', controller: name),
          const SizedBox(height: Sp.x3),
          WeTextField(
            label: 'Email',
            controller: email,
            keyboard: TextInputType.emailAddress,
          ),
          const SizedBox(height: Sp.x5),
          Builder(
            builder: (ctx) => PrimaryButton(
              label: 'Save',
              color: kBrandGreen,
              width: double.infinity,
              onTap: () {
                app.signIn(email: email.text.trim(), name: name.text);
                Navigator.of(ctx).pop();
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    // The shell Scaffold uses extendBody, so the bottom padding already
    // equals the floating nav bar's height (incl. the home-indicator inset).
    final navHeight = bottom;
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final card = app.defaultCard;
        final n = app.addresses.length;
        return GlassHeaderColumn(
          children: [
            PageHeader(title: 'Account', onBack: () => shellIndex.value = 0),
            Expanded(
              child: ContentWidth(
                maxWidth: 640,
                child: ListView(
                  padding: EdgeInsets.fromLTRB(
                    Sp.page,
                    PageHeader.heightOf(context) + Sp.x2,
                    Sp.page,
                    navHeight + Sp.x6,
                  ),
                  children: [
                    const FormSectionHeader(
                      title: 'My Profile',
                      subtitle:
                          'Manage your orders, delivery addresses & payment methods.',
                    ),
                    _ProfileCard(
                      onEdit: () => _edit(context),
                      onOrders: () => _open(context, const OrdersPage()),
                      onSaved: () => shellIndex.value = 3,
                      onCart: () => shellIndex.value = 2,
                    ),
                    const SizedBox(height: Sp.x6),
                    const _GroupTitle('My account'),
                    _Group(
                      children: [
                        _Row(
                          icon: Icons.receipt_long_outlined,
                          title: 'My orders',
                          subtitle:
                              '${app.orders.length} ${app.orders.length == 1 ? 'order' : 'orders'} placed',
                          onTap: () => _open(context, const OrdersPage()),
                        ),
                        _Row(
                          icon: Icons.location_on_outlined,
                          title: 'Shipping addresses',
                          subtitle: n == 0
                              ? 'No addresses yet'
                              : '$n ${n == 1 ? 'address' : 'addresses'} saved',
                          onTap: () => _open(context, const AddressesPage()),
                        ),
                        _Row(
                          icon: Icons.credit_card_outlined,
                          title: 'Payment methods',
                          subtitle: card == null
                              ? 'No saved cards'
                              : '${card.brand} •• ${card.last4.substring(2)}',
                          onTap: () => _open(context, const SavedCardsPage()),
                        ),
                        _Row(
                          icon: Icons.star_outline_rounded,
                          title: 'My reviews',
                          subtitle: '${app.reviews.length} product reviews',
                          onTap: () => _open(context, const ReviewsPage()),
                          last: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: Sp.x5),
                    const _GroupTitle('More'),
                    _Group(
                      children: [
                        _Row(
                          icon: Icons.settings_outlined,
                          title: 'Settings',
                          subtitle: 'Notifications, password',
                          onTap: () => _open(context, const SettingsPage()),
                        ),
                        _Row(
                          icon: Icons.help_outline_rounded,
                          title: 'Help & support',
                          subtitle: 'FAQs and contact',
                          onTap: () => _open(context, const HelpPage()),
                          last: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: Sp.x6),
                    OutlinedButton.icon(
                      onPressed: () {
                        app.signOut();
                        shellIndex.value = 0;
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(builder: (_) => const AuthPage()),
                          (_) => false,
                        );
                      },
                      icon: const Icon(Icons.logout_rounded, size: 19),
                      label: Text(
                        'Log out',
                        style: dm(14, weight: FontWeight.w700, color: kDanger),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: kDanger,
                        backgroundColor: kSurface,
                        minimumSize: const Size.fromHeight(Sp.control),
                        side: BorderSide(
                          color: kDanger.withValues(alpha: 0.35),
                        ),
                        shape: const StadiumBorder(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({
    required this.onEdit,
    required this.onOrders,
    required this.onSaved,
    required this.onCart,
  });
  final VoidCallback onEdit;
  final VoidCallback onOrders;
  final VoidCallback onSaved;
  final VoidCallback onCart;

  @override
  Widget build(BuildContext context) {
    final name = app.name.isEmpty ? 'Guest' : app.name;
    return SurfaceCard(
      radius: Rd.xl,
      padding: const EdgeInsets.all(Sp.x5),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 64,
                height: 64,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [kBrandGreen, kBuyGreen],
                  ),
                ),
                child: Text(
                  name[0].toUpperCase(),
                  style: urbanist(
                    26,
                    weight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: Sp.x4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: urbanist(22, weight: FontWeight.w700, color: kInk),
                    ),
                    if (app.email.isNotEmpty)
                      Text(
                        app.email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: dm(13, color: kMuted),
                      ),
                    const SizedBox(height: Sp.x2),
                    Tappable(
                      onTap: onEdit,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: Sp.x3,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: kSurfaceMuted,
                          borderRadius: BorderRadius.circular(Rd.pill),
                          border: Border.all(color: kBorder),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.edit_outlined,
                              size: 13,
                              color: kInk,
                            ),
                            const SizedBox(width: Sp.x1),
                            Text(
                              'Edit profile',
                              style: dm(
                                12,
                                weight: FontWeight.w700,
                                color: kInk,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: Sp.x5),
          Container(
            decoration: BoxDecoration(
              color: kSurfaceMuted,
              borderRadius: BorderRadius.circular(Rd.lg),
            ),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  _Stat('${app.orders.length}', 'Orders', onTap: onOrders),
                  const VerticalDivider(width: 1, indent: 14, endIndent: 14),
                  _Stat('${app.favorites.length}', 'Saved', onTap: onSaved),
                  const VerticalDivider(width: 1, indent: 14, endIndent: 14),
                  _Stat('${app.cartCount}', 'In cart', onTap: onCart),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.value, this.label, {required this.onTap});
  final String value;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Tappable(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Column(
          children: [
            Text(
              value,
              style: urbanist(
                20,
                weight: FontWeight.w700,
                color: kInk,
                tabular: true,
              ),
            ),
            Text(
              label,
              style: dm(12, weight: FontWeight.w500, color: kMuted),
            ),
          ],
        ),
      ),
    ),
  );
}

class _GroupTitle extends StatelessWidget {
  const _GroupTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: Sp.x1, bottom: Sp.x2),
    child: Text(
      text,
      style: dm(13, weight: FontWeight.w600, color: kMuted),
    ),
  );
}

class _Group extends StatelessWidget {
  const _Group({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SurfaceCard(
    padding: EdgeInsets.zero,
    radius: Rd.xl,
    child: Column(children: children),
  );
}

class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.last = false,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: Sp.x4, vertical: 14),
        foregroundDecoration: last
            ? null
            : const BoxDecoration(
                border: Border(bottom: BorderSide(color: kBorder)),
              ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: kSurfaceMuted,
                borderRadius: BorderRadius.circular(Rd.md),
              ),
              child: Icon(icon, size: 20, color: kInk),
            ),
            const SizedBox(width: Sp.x3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: dm(15, weight: FontWeight.w600, color: kInk),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: dm(12, color: kMuted),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: kSubtle),
          ],
        ),
      ),
    );
  }
}
