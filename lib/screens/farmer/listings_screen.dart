import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/theme.dart';
import '../../data/catalog.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../widgets/common.dart';
import 'add_product_screen.dart';

/// The deck's green "Listings" screen: what this farmer has on sale.
class ListingsScreen extends StatelessWidget {
  const ListingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final market = state.market;
    return Scaffold(
      appBar: const FarmlinkAppBar(),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add-listing',
        onPressed: () => push(context, const AddProductScreen()),
        icon: const Icon(Icons.add),
        label: Text(tr('Add product')),
      ),
      body: StreamBuilder<List<Product>>(
        stream: market.products(farmerId: state.user!.id),
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final list = snap.data!;
          return ListView(
            padding: const EdgeInsets.only(bottom: 96),
            children: [
              PageBand(
                title: tr('Listings'),
                icon: Icons.shopping_basket_outlined,
                subtitle: tr('{n} products, {live} visible to buyers')
                    .replaceAll('{n}', '${list.length}')
                    .replaceAll('{live}', '${list.where((p) => p.active && p.quantityKg > 0).length}'),
              ),
              if (list.isEmpty)
                EmptyState(
                    icon: Icons.add_a_photo_outlined,
                    message: tr('No listings yet. Add your first product with a live photo.')),
              for (final p in list)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: _ListingCard(product: p),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _ListingCard extends StatelessWidget {
  const _ListingCard({required this.product});
  final Product product;

  @override
  Widget build(BuildContext context) {
    final market = context.read<AppState>().market;
    final p = product;
    final crop = cropFor(p.cropKey);
    return Container(
      decoration: FL.card(),
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Row(
            children: [
              ProductImage(cropKey: p.cropKey, photoBase64: p.photoBase64, size: 72),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Flexible(
                          child: Text(crop.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700))),
                      const SizedBox(width: 6),
                      GradeBadge(p.grade),
                    ]),
                    const SizedBox(height: 2),
                    Text('${rupees(p.pricePerKg)}/kg  •  ${kg(p.quantityKg)} ${tr('in stock')}',
                        style: const TextStyle(color: FL.ink)),
                    const SizedBox(height: 2),
                    StarRating(rating: p.rating, count: p.ratingCount, size: 14),
                    Text(p.unitType == 'bunch' ? tr('All in the Bunch') : tr('Single Vegetable'),
                        style: const TextStyle(fontSize: 12, color: FL.muted)),
                  ],
                ),
              ),
              Column(
                children: [
                  Switch(
                    value: p.active,
                    onChanged: (v) => market.setActive(p, v),
                  ),
                  Text(p.active ? tr('Live') : tr('Hidden'), style: const TextStyle(fontSize: 11, color: FL.muted)),
                ],
              ),
            ],
          ),
          const Divider(height: 20),
          Row(
            children: [
              TextButton.icon(
                onPressed: () => push(context, AddProductScreen(existing: p)),
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: Text(tr('Edit')),
              ),
              TextButton.icon(
                onPressed: () async {
                  final v = await askNumber(context, title: tr('Update stock'), initial: p.quantityKg, suffix: 'kg');
                  if (v != null) await market.setStock(p, v);
                },
                icon: const Icon(Icons.scale_outlined, size: 18),
                label: Text(tr('Stock')),
              ),
              const Spacer(),
              IconButton(
                tooltip: tr('Delete'),
                onPressed: () async {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (c) => AlertDialog(
                      title: Text(tr('Delete this listing?')),
                      content: Text(crop.name),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(c, false), child: Text(tr('Cancel'))),
                        FilledButton(
                          style: FilledButton.styleFrom(backgroundColor: FL.decline),
                          onPressed: () => Navigator.pop(c, true),
                          child: Text(tr('Delete')),
                        ),
                      ],
                    ),
                  );
                  if (ok == true) await market.deleteProduct(p.id);
                },
                icon: const Icon(Icons.delete_outline, color: FL.decline),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
