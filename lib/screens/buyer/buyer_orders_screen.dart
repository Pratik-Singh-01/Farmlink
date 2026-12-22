import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/theme.dart';
import '../../data/catalog.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../widgets/common.dart';
import '../common/order_detail_screen.dart';

class BuyerOrdersScreen extends StatelessWidget {
  const BuyerOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: const FarmlinkAppBar(),
        body: StreamBuilder<List<FarmOrder>>(
          stream: state.market.orders(buyerId: state.user!.id),
          builder: (context, snap) {
            if (!snap.hasData) return const Center(child: CircularProgressIndicator());
            final active = snap.data!.where((o) => o.isOpen).toList();
            final past = snap.data!.where((o) => !o.isOpen).toList();
            return Column(
              children: [
                PageBand(tint: FL.orders, title: tr('My Orders'), icon: Icons.receipt_long_outlined),
                TabBar(
                  labelColor: FL.ink,
                  indicatorColor: FL.green,
                  tabs: [Tab(text: '${tr('Active')} (${active.length})'), Tab(text: tr('Past orders'))],
                ),
                Expanded(
                  child: TabBarView(children: [
                    _list(active, tr('No active orders. Browse fresh vegetables on the Home tab.')),
                    _list(past, tr('No past orders yet.')),
                  ]),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _list(List<FarmOrder> orders, String empty) {
    if (orders.isEmpty) return EmptyState(icon: Icons.shopping_bag_outlined, message: empty);
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: orders.length,
      itemBuilder: (context, i) => _BuyerOrderCard(order: orders[i]),
    );
  }
}

class _BuyerOrderCard extends StatelessWidget {
  const _BuyerOrderCard({required this.order});
  final FarmOrder order;

  @override
  Widget build(BuildContext context) {
    final o = order;
    final crop = cropFor(o.cropKey);
    final step = OrderStatus.flow.indexOf(o.status);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: FL.surface,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => push(context, OrderDetailScreen(orderId: o.id)),
          child: Ink(
            decoration: FL.card(),
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Text(crop.emoji, style: const TextStyle(fontSize: 30)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('${kg(o.quantityKg)} ${crop.name}',
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, letterSpacing: -0.2)),
                      Text('${o.farmerName} • ${o.farmerArea}',
                          style: const TextStyle(color: FL.muted, fontSize: 12.5)),
                    ]),
                  ),
                  Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    Text(rupees(o.buyerTotal), style: const TextStyle(fontWeight: FontWeight.w800)),
                    Text(dateLabel(o.createdAt), style: const TextStyle(fontSize: 12, color: FL.muted)),
                  ]),
                ]),
                const SizedBox(height: 10),
                if (step >= 0)
                  Row(children: [
                    for (var i = 0; i < OrderStatus.flow.length; i++) ...[
                      Expanded(
                        child: Container(
                          height: 6,
                          decoration: BoxDecoration(
                            color: i <= step ? FL.green : FL.line,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                      if (i < OrderStatus.flow.length - 1) const SizedBox(width: 4),
                    ],
                  ]),
                const SizedBox(height: 8),
                Row(children: [
                  StatusChip(o.status),
                  const Spacer(),
                  if (o.status == OrderStatus.delivered && o.rating == 0)
                    Text(tr('Rate this order'), style: const TextStyle(color: FL.warn, fontWeight: FontWeight.w700))
                  else if (o.rating > 0)
                    StarRating(rating: o.rating.toDouble(), size: 14),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
