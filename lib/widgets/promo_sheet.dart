import 'package:flutter/material.dart';

import '../core/app_state.dart';
import '../core/theme.dart';
import 'common.dart';
import 'sheets.dart';

/// Promo code sheet opened from the bottom bar. One code applies to every
/// product, so prices switch from a range to a single amount.
Future<void> showPromoSheet(BuildContext context) {
  final ctrl = TextEditingController();
  String? error;
  return showDragSheet<void>(
    context,
    title: 'Promo code',
    subtitle: 'One code unlocks the discount on every product.',
    child: StatefulBuilder(
      builder: (ctx, setSheet) {
        void apply([String? code]) {
          final c = code ?? ctrl.text;
          if (app.applyPromo(c)) {
            Navigator.of(ctx).pop();
            toast(context, '${app.promoCode} applied: prices updated');
          } else {
            setSheet(
              () => error = c.trim().isEmpty
                  ? 'Enter a promo code.'
                  : 'That code is not recognised.',
            );
          }
        }

        final applied = app.promoCode;
        if (applied != null) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SurfaceCard(
                color: kSoftGreen,
                borderColor: kBrandGreen.withValues(alpha: 0.25),
                child: Row(
                  children: [
                    const Icon(Icons.local_offer_rounded, color: kBrandGreen),
                    const SizedBox(width: Sp.x3),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            applied,
                            style: urbanist(17, weight: FontWeight.w700),
                          ),
                          Text(
                            '${moneyCompact(app.promoAmount)} off per unit, on every product',
                            style: dm(13, color: kMuted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Sp.x4),
              SecondaryButton(
                label: 'Remove code',
                onTap: () {
                  app.clearPromo();
                  Navigator.of(ctx).pop();
                },
              ),
            ],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: ctrl,
              autofocus: true,
              textCapitalization: TextCapitalization.characters,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => apply(),
              onChanged: (_) {
                if (error != null) setSheet(() => error = null);
              },
              style: dm(16, weight: FontWeight.w600, spacing: 1),
              cursorColor: kInk,
              decoration: InputDecoration(
                hintText: 'Enter code',
                hintStyle: dm(16, color: kSubtle),
                errorText: error,
                prefixIcon: const Icon(Icons.local_offer_outlined),
                filled: true,
                fillColor: kSurfaceMuted,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(Rd.lg),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: Sp.x3),
            Wrap(
              spacing: Sp.x2,
              children: [
                for (final c in AppState.promoCodes.keys)
                  ActionChip(
                    label: Text(c),
                    avatar: const Icon(Icons.bolt_rounded, size: 16),
                    onPressed: () => apply(c),
                  ),
              ],
            ),
            const SizedBox(height: Sp.x5),
            PrimaryButton(label: 'Apply code', onTap: apply),
          ],
        );
      },
    ),
  );
}
