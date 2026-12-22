import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/theme.dart';
import '../../data/catalog.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../widgets/common.dart';
import 'chat_screen.dart';

/// One order: logistics tracking, bill, payment, and the actions each side can take.
class OrderDetailScreen extends StatelessWidget {
  const OrderDetailScreen({super.key, required this.orderId});
  final String orderId;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final me = state.user!;
    return Scaffold(
      appBar: FarmlinkAppBar(title: tr('Order details')),
      body: StreamBuilder<FarmOrder?>(
        stream: state.market.order(orderId),
        builder: (context, snap) {
          if (!snap.hasData) {
            return snap.connectionState == ConnectionState.waiting
                ? const Center(child: CircularProgressIndicator())
                : EmptyState(icon: Icons.receipt_long_outlined, message: tr('Order not found'));
          }
          final o = snap.data!;
          final crop = cropFor(o.cropKey);
          final isFarmer = me.id == o.farmerId;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: FL.card(),
                child: Row(children: [
                  Text(crop.emoji, style: const TextStyle(fontSize: 40)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('${kg(o.quantityKg)} ${crop.name}',
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                      Text(
                          '#${o.id.length > 8 ? o.id.substring(o.id.length - 8).toUpperCase() : o.id.toUpperCase()} • ${dateLabel(o.createdAt)}, ${timeLabel(o.createdAt)}',
                          style: const TextStyle(color: FL.muted, fontSize: 12)),
                      const SizedBox(height: 6),
                      StatusChip(o.status),
                    ]),
                  ),
                ]),
              ),
              const SizedBox(height: 12),
              _Parties(order: o, isFarmer: isFarmer),
              SectionTitle(tr('Logistics Tracking')),
              _Timeline(order: o),
              SectionTitle(tr('Bill')),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: FL.card(),
                child: Column(children: [
                  _row(
                      '${kg(o.quantityKg)} × ${rupees(o.pricePerKg, decimals: o.pricePerKg == o.pricePerKg.roundToDouble() ? 0 : 1)}',
                      rupees(o.itemTotal)),
                  if (isFarmer) ...[
                    _row(tr('Farmlink fee (2%)'), '- ${rupees(o.convenienceFee, decimals: 2)}'),
                    const Divider(),
                    _row(tr('You receive'), rupees(o.farmerEarning, decimals: 2), bold: true),
                    _row(tr('Delivery (paid by buyer)'), rupees(o.deliveryFee)),
                  ] else ...[
                    _row(tr('Doorstep delivery'), rupees(o.deliveryFee)),
                    const Divider(),
                    _row(tr('Total'), rupees(o.buyerTotal), bold: true),
                  ],
                  const SizedBox(height: 6),
                  Row(children: [
                    Icon(o.paid ? Icons.check_circle : Icons.schedule, size: 18, color: o.paid ? FL.accept : FL.warn),
                    const SizedBox(width: 6),
                    Text(
                      '${o.paymentMethod == 'upi' ? 'UPI' : o.paymentMethod == 'card' ? tr('Card') : tr('Cash on delivery')} • ${o.paid ? tr('Paid') : tr('To be collected on delivery')}',
                      style: TextStyle(color: o.paid ? FL.accept : FL.warn, fontWeight: FontWeight.w600),
                    ),
                  ]),
                ]),
              ),
              const SizedBox(height: 16),
              _Actions(order: o, isFarmer: isFarmer),
              if (o.rating > 0) ...[
                SectionTitle(tr('Feedback')),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: FL.card(),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    StarRating(rating: o.rating.toDouble(), size: 22),
                    if (o.review.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 6), child: Text(o.review)),
                  ]),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _row(String label, String value, {bool bold = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(children: [
          Expanded(child: Text(label, style: TextStyle(fontWeight: bold ? FontWeight.w800 : FontWeight.w500))),
          Text(value, style: TextStyle(fontWeight: bold ? FontWeight.w800 : FontWeight.w600)),
        ]),
      );
}

class _Parties extends StatelessWidget {
  const _Parties({required this.order, required this.isFarmer});
  final FarmOrder order;
  final bool isFarmer;

  @override
  Widget build(BuildContext context) {
    final state = context.read<AppState>();
    final otherId = isFarmer ? order.buyerId : order.farmerId;
    final otherName = isFarmer ? order.buyerName : order.farmerName;
    final otherArea = isFarmer ? order.buyerArea : order.farmerArea;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: FL.card(),
      child: Row(children: [
        PersonAvatar(name: otherName),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(otherName, style: const TextStyle(fontWeight: FontWeight.w800)),
            Text('${isFarmer ? tr('Buyer') : tr('Farmer')} • $otherArea',
                style: const TextStyle(color: FL.muted, fontSize: 12.5)),
            if (order.deliverySlot.isNotEmpty)
              Text('${tr('Delivery')}: ${tr(order.deliverySlot)}', style: const TextStyle(fontSize: 12.5)),
          ]),
        ),
        IconButton.filledTonal(
          tooltip: tr('Message'),
          onPressed: () async {
            final t = await state.market.openThread(state.user!, otherId, otherName);
            if (context.mounted) push(context, ChatScreen(thread: t));
          },
          icon: const Icon(Icons.chat_outlined),
        ),
      ]),
    );
  }
}

class _Timeline extends StatelessWidget {
  const _Timeline({required this.order});
  final FarmOrder order;

  static const _icons = {
    OrderStatus.placed: Icons.receipt_long_outlined,
    OrderStatus.accepted: Icons.thumb_up_alt_outlined,
    OrderStatus.pickedUp: Icons.inventory_2_outlined,
    OrderStatus.inTransit: Icons.local_shipping_outlined,
    OrderStatus.delivered: Icons.home_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final o = order;
    final stopped = o.status == OrderStatus.declined || o.status == OrderStatus.cancelled;
    final step = OrderStatus.flow.indexOf(o.status);
    final steps = stopped ? [OrderStatus.placed, o.status] : OrderStatus.flow;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 4),
      decoration: FL.card(),
      child: Column(
        children: [
          for (var i = 0; i < steps.length; i++)
            _step(
              icon: _icons[steps[i]] ?? Icons.cancel_outlined,
              title: tr(OrderStatus.label(steps[i])),
              time: o.history[steps[i]],
              done: stopped ? true : i <= step,
              current: stopped ? i == steps.length - 1 : i == step,
              last: i == steps.length - 1,
              color: stopped && i == steps.length - 1 ? FL.decline : FL.green,
            ),
          if (!stopped && o.status != OrderStatus.delivered)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child:
                  Text(tr('Expected within 24 hours of pickup'), style: const TextStyle(fontSize: 12, color: FL.muted)),
            ),
        ],
      ),
    );
  }

  Widget _step({
    required IconData icon,
    required String title,
    required int? time,
    required bool done,
    required bool current,
    required bool last,
    required Color color,
  }) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: done ? color : Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: done ? color : const Color(0xFFCCD5CC), width: 2),
              ),
              child: Icon(icon, size: 18, color: done ? Colors.white : FL.muted),
            ),
            if (!last) Expanded(child: Container(width: 3, color: done ? color : const Color(0xFFDDE3DD))),
          ]),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 6, bottom: 18),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title,
                    style: TextStyle(
                        fontWeight: current ? FontWeight.w800 : FontWeight.w600, color: done ? FL.ink : FL.muted)),
                if (time != null)
                  Text('${tr(dayLabel(time))}, ${timeLabel(time)}',
                      style: const TextStyle(fontSize: 12, color: FL.muted)),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions({required this.order, required this.isFarmer});
  final FarmOrder order;
  final bool isFarmer;

  @override
  Widget build(BuildContext context) {
    final market = context.read<AppState>().market;
    final o = order;
    if (isFarmer) {
      if (o.status == OrderStatus.placed) {
        return Center(
          child: AcceptDecline(
            onAccept: () => market.setOrderStatus(o, OrderStatus.accepted),
            onDecline: () => market.setOrderStatus(o, OrderStatus.declined),
          ),
        );
      }
      final next = OrderStatus.next(o.status);
      if (next != null && o.isOpen) {
        return FilledButton.icon(
          onPressed: () => market.setOrderStatus(o, next),
          icon: const Icon(Icons.local_shipping_outlined),
          label: Text('${tr('Mark as')}: ${tr(OrderStatus.label(next))}'),
        );
      }
      return const SizedBox.shrink();
    }
    // Buyer
    if (o.status == OrderStatus.placed) {
      return OutlinedButton.icon(
        style: OutlinedButton.styleFrom(foregroundColor: FL.decline, side: const BorderSide(color: FL.decline)),
        onPressed: () async {
          final ok = await showDialog<bool>(
            context: context,
            builder: (c) => AlertDialog(
              title: Text(tr('Cancel this order?')),
              actions: [
                TextButton(onPressed: () => Navigator.pop(c, false), child: Text(tr('No'))),
                FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(tr('Yes, cancel'))),
              ],
            ),
          );
          if (ok == true) await market.setOrderStatus(o, OrderStatus.cancelled);
        },
        icon: const Icon(Icons.close),
        label: Text(tr('Cancel order')),
      );
    }
    if (o.status == OrderStatus.delivered && o.rating == 0) {
      return FilledButton.icon(
        onPressed: () => showRatingSheet(context, o),
        icon: const Icon(Icons.star_outline),
        label: Text(tr('Rate farmer & vegetables')),
      );
    }
    return const SizedBox.shrink();
  }
}

/// "Farmer & vegetables feedback".
Future<void> showRatingSheet(BuildContext context, FarmOrder o) {
  final market = context.read<AppState>().market;
  final review = TextEditingController();
  var stars = 5;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheet) => StatefulBuilder(
      builder: (sheet, setSheet) => Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.of(sheet).viewInsets.bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(tr('How was your order?'), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            Text('${cropFor(o.cropKey).name} • ${o.farmerName}', style: const TextStyle(color: FL.muted)),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 1; i <= 5; i++)
                  IconButton(
                    iconSize: 40,
                    onPressed: () => setSheet(() => stars = i),
                    icon: Icon(i <= stars ? Icons.star : Icons.star_border, color: const Color(0xFFFFB300)),
                  ),
              ],
            ),
            TextField(
              controller: review,
              maxLines: 3,
              decoration: InputDecoration(hintText: tr('Freshness, packing, delivery...')),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () async {
                await market.rateOrder(o, stars, review.text.trim());
                if (sheet.mounted) Navigator.pop(sheet);
                if (context.mounted) toast(context, tr('Thank you for your feedback!'));
              },
              child: Text(tr('Submit')),
            ),
          ],
        ),
      ),
    ),
  );
}
