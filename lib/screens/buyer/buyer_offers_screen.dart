import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/theme.dart';
import '../../data/catalog.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../widgets/common.dart';
import 'checkout_screen.dart';

/// Price offers the buyer has sent. Accepted ones can be ordered at the agreed price.
class BuyerOffersScreen extends StatelessWidget {
  const BuyerOffersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final market = state.market;
    return Scaffold(
      appBar: const FarmlinkAppBar(),
      body: StreamBuilder<List<Offer>>(
        stream: market.offers(buyerId: state.user!.id),
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final offers = snap.data!;
          return ListView(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
            children: [
              PageBand(
                tint: FL.negotiate,
                  title: tr('My price offers'),
                  icon: Icons.handshake_outlined,
                  subtitle: tr('Negotiate from any product page')),
              if (offers.isEmpty)
                EmptyState(icon: Icons.handshake_outlined, message: tr('You have not made any offers yet.')),
              for (final o in offers)
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: FL.card(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Text(cropFor(o.cropKey).emoji, style: const TextStyle(fontSize: 28)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('${kg(o.quantityKg)} ${cropFor(o.cropKey).name}',
                                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                            Text('${tr('from')} ${o.farmerName}', style: const TextStyle(color: FL.muted)),
                          ]),
                        ),
                        StatusChip(o.status),
                      ]),
                      const SizedBox(height: 8),
                      Text(
                          '${tr('You offered')} ${rupees(o.offeredTotal)} ${tr('instead of')} ${rupees(o.listedTotal)}',
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      Text('${dateLabel(o.createdAt)}, ${timeLabel(o.createdAt)}',
                          style: const TextStyle(fontSize: 12, color: FL.muted)),
                      if (o.status == OfferStatus.accepted) ...[
                        const SizedBox(height: 10),
                        FilledButton.icon(
                          onPressed: () async {
                            final raw = await market.repo.get('products', o.productId);
                            if (!context.mounted) return;
                            if (raw == null) {
                              toast(context, tr('This listing is no longer available.'));
                              return;
                            }
                            final p = Product.fromMap(raw);
                            if (p.quantityKg < o.quantityKg) {
                              toast(context, tr('Only {kg} available').replaceAll('{kg}', kg(p.quantityKg)));
                              return;
                            }
                            push(context, CheckoutScreen(product: p, offer: o));
                          },
                          icon: const Icon(Icons.shopping_cart_outlined),
                          label: Text('${tr('Order at')} ${rupees(o.offeredTotal)}'),
                        ),
                      ],
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
