import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/theme.dart';
import '../../data/catalog.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../widgets/common.dart';
import '../common/chat_screen.dart';
import 'checkout_screen.dart';

/// "View product and its rating", "Send Enquiry", "Negotiate the price", "Place Order".
class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({super.key, required this.productId});
  final String productId;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final market = state.market;
    return Scaffold(
      appBar: const FarmlinkAppBar(),
      body: StreamBuilder<Product?>(
        stream: market.product(productId),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting && !snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final p = snap.data;
          if (p == null)
            return EmptyState(
                icon: Icons.remove_shopping_cart_outlined, message: tr('This listing is no longer available.'));
          final crop = cropFor(p.cropKey);
          final soldOut = p.quantityKg <= 0 || !p.active;
          return Column(
            children: [
              Expanded(
                child: ListView(
                  children: [
                    AspectRatio(
                      aspectRatio: 4 / 3,
                      child: LayoutBuilder(
                        builder: (context, c) =>
                            ProductImage(cropKey: p.cropKey, photoBase64: p.photoBase64, size: c.maxWidth, radius: 0),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            Expanded(
                                child: Text('${crop.emoji} ${crop.name}',
                                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800))),
                            GradeBadge(p.grade),
                          ]),
                          const SizedBox(height: 4),
                          Wrap(
                            crossAxisAlignment: WrapCrossAlignment.end,
                            children: [
                              Text('${rupees(p.pricePerKg)}/kg',
                                  style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: FL.green)),
                              const SizedBox(width: 8),
                              Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Text('${tr('Market')} ${rupees(crop.retailRate)}/kg',
                                    style: const TextStyle(decoration: TextDecoration.lineThrough, color: FL.muted)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          StarRating(rating: p.rating, count: p.ratingCount, size: 18),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _fact(Icons.scale_outlined, '${kg(p.quantityKg)} ${tr('available')}'),
                              if (p.qualityScore > 0) _fact(Icons.memory, '${tr('AI quality')} ${p.qualityScore}/100'),
                              if (p.harvestedAt != null)
                                _fact(
                                    Icons.agriculture_outlined, '${tr('Harvested')}: ${tr(dayLabel(p.harvestedAt!))}'),
                              _fact(Icons.inventory_2_outlined,
                                  p.unitType == 'bunch' ? tr('All in the Bunch') : tr('Single Vegetable')),
                              _fact(Icons.local_shipping_outlined, tr('Delivery within 24 hours')),
                            ],
                          ),
                          if (p.description.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            Text(p.description, style: const TextStyle(fontSize: 15)),
                          ],
                          const SizedBox(height: 16),
                          _FarmerCard(product: p),
                          SectionTitle(tr('Reviews')),
                          _Reviews(productId: p.id),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              _ActionBar(product: p, soldOut: soldOut),
            ],
          );
        },
      ),
    );
  }

  Widget _fact(IconData icon, String text) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
            color: FL.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: FL.line)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 16, color: FL.greenDark),
          const SizedBox(width: 5),
          Flexible(child: Text(text, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500))),
        ]),
      );
}

class _FarmerCard extends StatelessWidget {
  const _FarmerCard({required this.product});
  final Product product;

  @override
  Widget build(BuildContext context) {
    final market = context.read<AppState>().market;
    return StreamBuilder<List<Product>>(
      stream: market.products(farmerId: product.farmerId),
      builder: (context, snap) {
        final list = snap.data ?? const <Product>[];
        final count = list.fold<int>(0, (s, p) => s + p.ratingCount);
        final sum = list.fold<double>(0, (s, p) => s + p.ratingSum);
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: FL.card(color: FL.listings),
          child: Row(
            children: [
              PersonAvatar(name: product.farmerName, radius: 26),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(product.farmerName, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                    Text('${tr('Farmer')} • ${product.farmerArea}', style: const TextStyle(color: FL.muted)),
                    StarRating(rating: count == 0 ? 0 : sum / count, count: count, size: 14),
                  ],
                ),
              ),
              Column(children: [
                const Icon(Icons.verified, color: FL.green),
                Text('${list.length} ${tr('products')}', style: const TextStyle(fontSize: 11)),
              ]),
            ],
          ),
        );
      },
    );
  }
}

class _Reviews extends StatelessWidget {
  const _Reviews({required this.productId});
  final String productId;

  @override
  Widget build(BuildContext context) {
    final market = context.read<AppState>().market;
    // Reviews live on delivered orders; read them through the product's farmer orders stream.
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: market.repo.query('orders', field: 'productId', isEqualTo: productId),
      builder: (context, snap) {
        final reviews = (snap.data ?? const []).map(FarmOrder.fromMap).where((o) => o.rating > 0).toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        if (reviews.isEmpty) {
          return Text(tr('No reviews yet. Be the first to rate after delivery.'),
              style: const TextStyle(color: FL.muted));
        }
        return Column(
          children: [
            for (final o in reviews.take(5))
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: PersonAvatar(name: o.buyerName, radius: 18),
                title: Row(children: [
                  Flexible(child: Text(o.buyerName, style: const TextStyle(fontWeight: FontWeight.w700))),
                  const SizedBox(width: 6),
                  StarRating(rating: o.rating.toDouble(), size: 13),
                ]),
                subtitle: Text(o.review.isEmpty ? '${kg(o.quantityKg)} • ${dateLabel(o.createdAt)}' : o.review),
              ),
          ],
        );
      },
    );
  }
}

class _ActionBar extends StatelessWidget {
  const _ActionBar({required this.product, required this.soldOut});
  final Product product;
  final bool soldOut;

  @override
  Widget build(BuildContext context) {
    final state = context.read<AppState>();
    final me = state.user!;
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: FL.surface,
        border: Border(top: BorderSide(color: FL.line)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          child: Row(
            children: [
              IconButton.outlined(
                tooltip: tr('Send Enquiry'),
                onPressed: () async {
                  final t = await state.market.openThread(me, product.farmerId, product.farmerName);
                  if (!context.mounted) return;
                  push(
                    context,
                    ChatScreen(
                      thread: t,
                      draft: tr('Hello, is your {crop} available? I need it for {area}.')
                          .replaceAll('{crop}', cropFor(product.cropKey).name)
                          .replaceAll('{area}', me.area),
                    ),
                  );
                },
                icon: const Icon(Icons.chat_outlined),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: soldOut ? null : () => showNegotiateSheet(context, product),
                  child: Text(tr('Negotiate')),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: FilledButton(
                  onPressed: soldOut ? null : () => push(context, CheckoutScreen(product: product)),
                  child: Text(soldOut ? tr('Sold out') : tr('Buy now')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Buyer sends a price offer: quantity and the total they want to pay.
Future<void> showNegotiateSheet(BuildContext context, Product p) {
  final state = context.read<AppState>();
  final qtyCtrl = TextEditingController(text: '10');
  final priceCtrl = TextEditingController(text: (p.pricePerKg * 0.92).roundToDouble().toStringAsFixed(0));
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheet) => StatefulBuilder(
      builder: (sheet, setSheet) {
        final qty = double.tryParse(qtyCtrl.text) ?? 0;
        final price = double.tryParse(priceCtrl.text) ?? 0;
        final listed = qty * p.pricePerKg;
        final offered = qty * price;
        final valid = qty > 0 && qty <= p.quantityKg && price > 0;
        return Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.of(sheet).viewInsets.bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(tr('Negotiate the price'), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              Text(
                  '${cropFor(p.cropKey).name} • ${tr('listed at')} ${rupees(p.pricePerKg)}/kg • ${kg(p.quantityKg)} ${tr('available')}',
                  style: const TextStyle(color: FL.muted)),
              const SizedBox(height: 16),
              Row(children: [
                Expanded(
                  child: TextField(
                    controller: qtyCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (_) => setSheet(() {}),
                    decoration: InputDecoration(labelText: tr('Quantity'), suffixText: 'kg'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: priceCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (_) => setSheet(() {}),
                    decoration: InputDecoration(labelText: tr('Your price'), prefixText: '₹ ', suffixText: '/kg'),
                  ),
                ),
              ]),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: FL.card(color: FL.negotiate),
                child: Text(
                  '${tr('You offer')} ${rupees(offered)} ${tr('instead of')} ${rupees(listed)}'
                  '${listed > 0 && offered < listed ? ' (${((1 - offered / listed) * 100).toStringAsFixed(0)}% ${tr('less')})' : ''}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              if (qty > p.quantityKg)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(tr('Only {kg} available').replaceAll('{kg}', kg(p.quantityKg)),
                      style: const TextStyle(color: FL.decline)),
                ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: !valid
                    ? null
                    : () async {
                        await state.market
                            .makeOffer(buyer: state.user!, product: p, quantityKg: qty, offeredTotal: offered);
                        if (sheet.mounted) Navigator.pop(sheet);
                        if (context.mounted)
                          toast(context, tr('Offer sent. You will be notified when the farmer replies.'));
                      },
                child: Text(tr('Send offer')),
              ),
            ],
          ),
        );
      },
    ),
  );
}
