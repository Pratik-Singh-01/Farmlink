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
import 'inventory_suggestions_screen.dart';

/// "View Inventory" / Stock tab: how much of each crop is left and its value.
class InventoryScreen extends StatelessWidget {
  const InventoryScreen({super.key, this.embedded = false});
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final market = state.market;
    return Scaffold(
      appBar: FarmlinkAppBar(showBack: !embedded),
      body: StreamBuilder<List<Product>>(
        stream: market.products(farmerId: state.user!.id),
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final list = [...snap.data!]..sort((a, b) => a.quantityKg.compareTo(b.quantityKg));
          final totalKg = list.fold<double>(0, (s, p) => s + p.quantityKg);
          final value = list.fold<double>(0, (s, p) => s + p.stockValue);
          final low = list.where((p) => p.quantityKg < 20).length;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              PageBand(
                tint: FL.inventory,title: tr('View Inventory'), icon: Icons.inventory_outlined),
              Row(
                children: [
                  _stat(tr('Total stock'), kg(totalKg), Icons.scale),
                  const SizedBox(width: 10),
                  _stat(tr('Stock value'), rupees(value), Icons.currency_rupee),
                  const SizedBox(width: 10),
                  _stat(tr('Low stock'), '$low', Icons.warning_amber, color: low > 0 ? FL.warn : FL.ink),
                ],
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(backgroundColor: Colors.white),
                onPressed: () => push(context, const InventorySuggestionsScreen()),
                icon: const Icon(Icons.lightbulb_outline),
                label: Text(tr('See inventory suggestions')),
              ),
              const SizedBox(height: 12),
              if (list.isEmpty)
                EmptyState(
                  icon: Icons.inventory_2_outlined,
                  message: tr('Your stock is empty.'),
                  action: FilledButton(
                      onPressed: () => push(context, const AddProductScreen()), child: Text(tr('Add product'))),
                ),
              for (final p in list) _row(context, p),
            ],
          );
        },
      ),
    );
  }

  Widget _stat(String label, String value, IconData icon, {Color color = FL.ink}) => Expanded(
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: FL.card(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(height: 4),
              FittedBox(child: Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: color))),
              Text(label, style: const TextStyle(fontSize: 12, color: FL.muted)),
            ],
          ),
        ),
      );

  Widget _row(BuildContext context, Product p) {
    final market = context.read<AppState>().market;
    final crop = cropFor(p.cropKey);
    final isLow = p.quantityKg < 20;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: FL.card(),
      child: Row(
        children: [
          ProductImage(cropKey: p.cropKey, photoBase64: p.photoBase64, size: 54),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(crop.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                Text('${rupees(p.pricePerKg)}/kg  •  ${tr('Value')} ${rupees(p.stockValue)}',
                    style: const TextStyle(fontSize: 12, color: FL.muted)),
                if (isLow)
                  Text(p.quantityKg <= 0 ? tr('Out of stock') : tr('Running low'),
                      style: const TextStyle(fontSize: 12, color: FL.warn, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
          IconButton(
            onPressed: () => market.setStock(p, p.quantityKg - 5),
            icon: const Icon(Icons.remove_circle_outline),
            tooltip: '-5 kg',
          ),
          InkWell(
            onTap: () async {
              final v = await askNumber(context,
                  title: '${tr('Update stock')}: ${crop.name}', initial: p.quantityKg, suffix: 'kg');
              if (v != null) await market.setStock(p, v);
            },
            child: Container(
              width: 64,
              padding: const EdgeInsets.symmetric(vertical: 6),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isLow ? const Color(0xFFFFE6CC) : FL.listings,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(kg(p.quantityKg), style: const TextStyle(fontWeight: FontWeight.w800)),
            ),
          ),
          IconButton(
            onPressed: () => market.setStock(p, p.quantityKg + 5),
            icon: const Icon(Icons.add_circle_outline),
            tooltip: '+5 kg',
          ),
        ],
      ),
    );
  }
}
