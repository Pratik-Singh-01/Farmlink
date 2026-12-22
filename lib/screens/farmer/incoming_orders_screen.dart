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

/// The deck's blue "Incoming Orders" screen with ACCEPT / DECLINE,
/// plus the active deliveries and completed orders.
class IncomingOrdersScreen extends StatelessWidget {
  const IncomingOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: const FarmlinkAppBar(),
        body: StreamBuilder<List<FarmOrder>>(
          stream: state.market.orders(farmerId: state.user!.id),
          builder: (context, snap) {
            if (!snap.hasData) return const Center(child: CircularProgressIndicator());
            final all = snap.data!;
            final pending = all.where((o) => o.status == OrderStatus.placed).toList();
            final active = all.where((o) => o.isOpen && o.status != OrderStatus.placed).toList();
            final done = all.where((o) => !o.isOpen).toList();
            return Column(
              children: [
                PageBand(
                tint: FL.orders,title: tr('Incoming Orders'), icon: Icons.shopping_cart_checkout),
                TabBar(
                  labelColor: FL.ink,
                  indicatorColor: FL.ink,
                  tabs: [
                    Tab(text: '${tr('Pending')} (${pending.length})'),
                    Tab(text: '${tr('Active')} (${active.length})'),
                    Tab(text: tr('Completed')),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      _list(context, pending, tr('No pending orders right now.')),
                      _list(context, active, tr('No deliveries in progress.')),
                      _list(context, done.take(50).toList(), tr('No completed orders yet.')),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _list(BuildContext context, List<FarmOrder> orders, String empty) {
    if (orders.isEmpty) return EmptyState(icon: Icons.inbox_outlined, message: empty);
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: orders.length,
      itemBuilder: (context, i) => FarmerOrderCard(order: orders[i]),
    );
  }
}

class FarmerOrderCard extends StatelessWidget {
  const FarmerOrderCard({super.key, required this.order});
  final FarmOrder order;

  @override
  Widget build(BuildContext context) {
    final market = context.read<AppState>().market;
    final o = order;
    final crop = cropFor(o.cropKey);
    final next = OrderStatus.next(o.status);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => push(context, OrderDetailScreen(orderId: o.id)),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PersonAvatar(name: o.buyerName),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text.rich(
                        TextSpan(children: [
                          TextSpan(text: '${tr('Order of')} '),
                          TextSpan(
                              text: '${kg(o.quantityKg)} ${crop.name}',
                              style: const TextStyle(fontWeight: FontWeight.w800)),
                          TextSpan(text: ' ${tr('by')} '),
                          TextSpan(text: o.buyerName, style: const TextStyle(fontWeight: FontWeight.w700)),
                          TextSpan(text: ' ${tr('from')} ${o.buyerArea.split(',').first}'),
                        ]),
                        style: const TextStyle(fontSize: 15, color: FL.ink),
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(timeLabel(o.createdAt), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                        Text(dateLabel(o.createdAt), style: const TextStyle(fontSize: 12, color: FL.muted)),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${rupees(o.itemTotal)}  •  ${rupees(o.pricePerKg)}/kg',
                              style: const TextStyle(fontWeight: FontWeight.w600)),
                          Text(o.paymentMethod == 'cod' ? tr('Cash on delivery') : tr('Paid online'),
                              style: TextStyle(
                                  fontSize: 12, color: o.paid ? FL.accept : FL.warn, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    StatusChip(o.status),
                  ],
                ),
                const SizedBox(height: 10),
                if (o.status == OrderStatus.placed)
                  AcceptDecline(
                    onAccept: () async {
                      await market.setOrderStatus(o, OrderStatus.accepted);
                      if (context.mounted) toast(context, tr('Order accepted. Pickup will be arranged.'));
                    },
                    onDecline: () async {
                      await market.setOrderStatus(o, OrderStatus.declined);
                      if (context.mounted) toast(context, tr('Order declined'));
                    },
                  )
                else if (next != null)
                  FilledButton.tonalIcon(
                    onPressed: () => market.setOrderStatus(o, next),
                    icon: const Icon(Icons.local_shipping_outlined),
                    label: Text('${tr('Mark as')}: ${tr(OrderStatus.label(next))}'),
                  )
                else if (o.rating > 0)
                  Row(children: [
                    StarRating(rating: o.rating.toDouble()),
                    const SizedBox(width: 6),
                    Expanded(
                        child: Text(o.review,
                            maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12))),
                  ]),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
