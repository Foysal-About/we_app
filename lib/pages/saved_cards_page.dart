import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_state.dart';
import '../core/models.dart';
import '../core/theme.dart';
import '../widgets/common.dart';

class SavedCardsPage extends StatelessWidget {
  const SavedCardsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListenableBuilder(
        listenable: app,
        builder: (context, _) => GlassHeaderColumn(
          children: [
            const PageHeader(title: 'Wallet'),
            Expanded(
              child: app.cards.isEmpty
                  ? Padding(
                      padding: EdgeInsets.only(
                        top: PageHeader.heightOf(context),
                      ),
                      child: EmptyHero(
                        icon: Icons.credit_card_off_outlined,
                        title: 'No saved cards yet',
                        message:
                            'Save a card for faster checkout on your construction supply orders.',
                        actionLabel: 'Add a card',
                        onAction: () => _addCard(context),
                        iconColor: kFacebook,
                      ),
                    )
                  : ListView(
                      padding: EdgeInsets.fromLTRB(
                        Sp.page,
                        PageHeader.heightOf(context) + Sp.x2,
                        Sp.page,
                        100,
                      ),
                      children: [
                        const FormSectionHeader(
                          title: 'Payment Methods',
                          subtitle:
                              'Select your default card for quick checkout.',
                        ),
                        for (var i = 0; i < app.cards.length; i++)
                          _CardTile(card: app.cards[i], emerald: i.isEven),
                      ],
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: ListenableBuilder(
        listenable: app,
        builder: (_, _) => app.cards.isEmpty
            ? const SizedBox.shrink()
            : FloatingActionButton(
                backgroundColor: kInk,
                foregroundColor: Colors.white,
                tooltip: 'Add card',
                onPressed: () => _addCard(context),
                child: const Icon(Icons.add_rounded),
              ),
      ),
    );
  }

  void _addCard(BuildContext context) {
    final holder = TextEditingController(text: app.name);
    final number = TextEditingController();
    final expiry = TextEditingController();
    showFormSheet<void>(
      context,
      title: 'Add a card',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          WeTextField(label: 'Card holder name', controller: holder),
          const SizedBox(height: Sp.x3),
          WeTextField(
            label: 'Card number',
            controller: number,
            keyboard: TextInputType.number,
            formatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(16),
            ],
          ),
          const SizedBox(height: Sp.x3),
          WeTextField(
            label: 'Expiry (MM/YY)',
            controller: expiry,
            keyboard: TextInputType.datetime,
          ),
          const SizedBox(height: Sp.x2),
          Text(
            'Only the last 4 digits are kept on this device.',
            style: dm(12, color: kMuted),
          ),
          const SizedBox(height: Sp.x4),
          Builder(
            builder: (ctx) => PrimaryButton(
              label: 'Save card',
              color: kBrandGreen,
              width: double.infinity,
              onTap: () {
                app.addCard(
                  number: number.text,
                  holder: holder.text,
                  expiry: expiry.text.isEmpty ? '--/--' : expiry.text,
                );
                Navigator.of(ctx).pop();
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CardTile extends StatelessWidget {
  const _CardTile({required this.card, required this.emerald});
  final PayCard card;
  final bool emerald;

  @override
  Widget build(BuildContext context) {
    final isDefault = app.defaultCard?.id == card.id;
    const fg = Colors.white;
    return Padding(
      padding: const EdgeInsets.only(bottom: Sp.x5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 196,
            padding: const EdgeInsets.fromLTRB(Sp.x6, Sp.x5, Sp.x6, Sp.x5),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(Rd.xl),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: emerald
                    ? const [Color(0xFF144522), Color(0xFF0B2A15)]
                    : const [Color(0xFF2B3137), Color(0xFF14171A)],
              ),
              boxShadow: Elev.raised,
            ),
            child: Stack(
              children: [
                Positioned(
                  right: -30,
                  top: -40,
                  width: 160,
                  height: 160,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.06),
                    ),
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 38,
                              height: 26,
                              decoration: BoxDecoration(
                                color: const Color(0xFFF2B33D),
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                            const SizedBox(width: Sp.x2),
                            Icon(
                              Icons.wifi_rounded,
                              color: fg.withValues(alpha: 0.7),
                              size: 20,
                            ),
                          ],
                        ),
                        Text(
                          card.brand.toUpperCase(),
                          style: urbanist(
                            18,
                            weight: FontWeight.w800,
                            color: fg,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Center(
                      child: Text(
                        '••••  ••••  ••••  ${card.last4}',
                        style: dm(
                          20,
                          weight: FontWeight.w600,
                          color: fg,
                          spacing: 2,
                          tabular: true,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _Meta(
                          'Card Holder',
                          card.holder.isEmpty ? '—' : card.holder,
                          fg,
                        ),
                        _Meta('Expires', card.expiry, fg),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: Sp.x2),
          Row(
            children: [
              Flexible(
                child: InkWell(
                  onTap: () => app.setDefaultCard(card.id),
                  borderRadius: BorderRadius.circular(Rd.sm),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: Sp.x2,
                      horizontal: Sp.x1,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          isDefault
                              ? Icons.check_circle_rounded
                              : Icons.radio_button_unchecked_rounded,
                          size: 21,
                          color: isDefault ? kBrandGreen : kMuted,
                        ),
                        const SizedBox(width: Sp.x2),
                        Flexible(
                          child: Text(
                            'Use as default payment method',
                            overflow: TextOverflow.ellipsis,
                            style: dm(
                              13,
                              weight: isDefault
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Remove card',
                onPressed: () => app.removeCard(card.id),
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: kSubtle,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta(this.label, this.value, this.color);
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label.toUpperCase(),
        style: dm(
          10,
          weight: FontWeight.w600,
          color: color.withValues(alpha: 0.65),
          spacing: 0.6,
        ),
      ),
      const SizedBox(height: 2),
      Text(
        value,
        style: dm(13, weight: FontWeight.w700, color: color),
      ),
    ],
  );
}
