import 'package:flutter/material.dart';

import '../core/app_state.dart';
import '../core/models.dart';
import '../core/theme.dart';
import '../widgets/common.dart';

class AddressesPage extends StatelessWidget {
  const AddressesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListenableBuilder(
        listenable: app,
        builder: (context, _) => GlassHeaderColumn(
          children: [
            const PageHeader(title: 'Delivery'),
            Expanded(
              child: app.addresses.isEmpty
                  ? Padding(
                      padding: EdgeInsets.only(
                        top: PageHeader.heightOf(context),
                      ),
                      child: EmptyHero(
                        icon: Icons.location_off_outlined,
                        title: 'No addresses yet',
                        message:
                            'Add a delivery address for your construction site, office or home.',
                        actionLabel: 'Add address',
                        onAction: () => _edit(context, null),
                        iconColor: kBrandGreen,
                      ),
                    )
                  : ContentWidth(
                      maxWidth: 640,
                      child: ListView.separated(
                        padding: EdgeInsets.fromLTRB(
                          Sp.page,
                          PageHeader.heightOf(context) + Sp.x2,
                          Sp.page,
                          100,
                        ),
                        itemCount: app.addresses.length + 1,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: Sp.x3),
                        itemBuilder: (_, i) => i == 0
                            ? const FormSectionHeader(
                                title: 'Shipping Addresses',
                                subtitle:
                                    'Tap any saved address to set it as default.',
                                bottomSpacing: Sp.x1,
                              )
                            : _AddressTile(
                                address: app.addresses[i - 1],
                                onEdit: () =>
                                    _edit(context, app.addresses[i - 1]),
                              ),
                      ),
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: ListenableBuilder(
        listenable: app,
        builder: (_, _) => app.addresses.isEmpty
            ? const SizedBox.shrink()
            : FloatingActionButton.extended(
                backgroundColor: kInk,
                foregroundColor: Colors.white,
                onPressed: () => _edit(context, null),
                icon: const Icon(Icons.add_rounded),
                label: Text(
                  'Add address',
                  style: dm(15, weight: FontWeight.w600, color: Colors.white),
                ),
              ),
      ),
    );
  }

  void _edit(BuildContext context, Address? existing) {
    final name = TextEditingController(text: existing?.name ?? app.name);
    final phone = TextEditingController(text: existing?.phone ?? '');
    final line = TextEditingController(text: existing?.line ?? '');
    var label = existing?.label ?? 'Home';
    showFormSheet<void>(
      context,
      title: existing == null ? 'New address' : 'Edit address',
      child: StatefulBuilder(
        builder: (ctx, setState) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              children: [
                for (final l in const ['Home', 'Office', 'Site', 'Other'])
                  ChoiceChip(
                    label: Text(l),
                    selected: label == l,
                    onSelected: (_) => setState(() => label = l),
                  ),
              ],
            ),
            const SizedBox(height: Sp.x4),
            WeTextField(label: 'Full name', controller: name),
            const SizedBox(height: Sp.x3),
            WeTextField(
              label: 'Phone',
              controller: phone,
              keyboard: TextInputType.phone,
            ),
            const SizedBox(height: Sp.x3),
            WeTextField(label: 'Address', controller: line, maxLines: 2),
            const SizedBox(height: Sp.x5),
            PrimaryButton(
              label: 'Save address',
              color: kBrandGreen,
              width: double.infinity,
              onTap: () {
                app.saveAddress(
                  Address(
                    id: existing?.id ?? app.newAddressId(),
                    label: label,
                    name: name.text.trim(),
                    phone: phone.text.trim(),
                    line: line.text.trim(),
                  ),
                );
                Navigator.of(ctx).pop();
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _AddressTile extends StatelessWidget {
  const _AddressTile({required this.address, required this.onEdit});
  final Address address;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final isDefault = app.defaultAddress?.id == address.id;
    return GestureDetector(
      onTap: () => app.setDefaultAddress(address.id),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.fromLTRB(Sp.x4, Sp.x4, Sp.x2, Sp.x3),
        decoration: BoxDecoration(
          color: kSurface,
          borderRadius: BorderRadius.circular(Rd.xl),
          border: Border.all(
            color: isDefault ? kInk : kBorder,
            width: isDefault ? 1.5 : 1,
          ),
          boxShadow: Elev.card,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isDefault ? kSoftGreen : kSurfaceMuted,
                borderRadius: BorderRadius.circular(Rd.md),
              ),
              child: Icon(
                address.label == 'Office'
                    ? Icons.business_outlined
                    : address.label == 'Home'
                    ? Icons.home_outlined
                    : address.label == 'Site'
                    ? Icons.construction_outlined
                    : Icons.place_outlined,
                color: isDefault ? kBrandGreen : kInk,
              ),
            ),
            const SizedBox(width: Sp.x3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        address.label,
                        style: dm(15, weight: FontWeight.w600, color: kInk),
                      ),
                      if (isDefault) ...[
                        const SizedBox(width: Sp.x2),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: Sp.x2,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: kSoftGreen,
                            borderRadius: BorderRadius.circular(Rd.pill),
                          ),
                          child: Text(
                            'Default',
                            style: dm(
                              11,
                              weight: FontWeight.w600,
                              color: kBrandGreen,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: Sp.x1),
                  if (address.name.isNotEmpty || address.phone.isNotEmpty)
                    Text(
                      [
                        address.name,
                        address.phone,
                      ].where((s) => s.isNotEmpty).join(' · '),
                      style: dm(12, color: kMuted),
                    ),
                  if (address.line.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        address.line,
                        style: dm(13, color: kInk, height: 1.35),
                      ),
                    ),
                ],
              ),
            ),
            Column(
              children: [
                IconButton(
                  tooltip: 'Edit',
                  onPressed: onEdit,
                  icon: const Icon(
                    Icons.edit_outlined,
                    size: 19,
                    color: kMuted,
                  ),
                ),
                IconButton(
                  tooltip: 'Delete',
                  onPressed: () => app.removeAddress(address.id),
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    size: 19,
                    color: kSubtle,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
