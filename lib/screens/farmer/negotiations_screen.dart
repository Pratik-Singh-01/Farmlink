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

/// The deck's "Negotiate product price" screen:
/// "Sonu wants 20kgs onions at ₹520 instead of ₹560."
class NegotiationsScreen extends StatelessWidget {
  const NegotiationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final market = state.market;
    final me = state.user!;
    return Scaffold(
      appBar: const FarmlinkAppBar(),
      body: StreamBuilder<List<Offer>>(
        stream: market.offers(farmerId: me.id),
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final pending = snap.data!.where((o) => o.status == OfferStatus.pending).toList();
          final past = snap.data!.where((o) => o.status != OfferStatus.pending).toList();
          return ListView(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
            children: [
              PageBand(
                tint: FL.negotiate,title: tr('Negotiate product price'), icon: Icons.forum_outlined),
              if (pending.isEmpty) EmptyState(icon: Icons.handshake_outlined, message: tr('No price offers waiting.')),
              for (final o in pending) _OfferCard(offer: o),
              if (past.isNotEmpty) SectionTitle(tr('Earlier offers')),
              for (final o in past)
                Card(
                  child: ListTile(
                    leading: PersonAvatar(name: o.buyerName, radius: 18),
                    title: Text('${o.buyerName} • ${kg(o.quantityKg)} ${cropFor(o.cropKey).name}'),
                    subtitle: Text('${rupees(o.offeredTotal)} ${tr('instead of')} ${rupees(o.listedTotal)}'),
                    trailing: StatusChip(o.status),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _OfferCard extends StatelessWidget {
  const _OfferCard({required this.offer});
  final Offer offer;

  @override
  Widget build(BuildContext context) {
    final state = context.read<AppState>();
    final o = offer;
    final crop = cropFor(o.cropKey);
    final discount = o.listedTotal == 0 ? 0 : (1 - o.offeredTotal / o.listedTotal) * 100;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: FL.card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PersonAvatar(name: o.buyerName, radius: 26),
              const SizedBox(width: 10),
              Expanded(
                child: Text.rich(
                  TextSpan(children: [
                    TextSpan(text: o.buyerName.split(' ').first, style: const TextStyle(fontWeight: FontWeight.w800)),
                    TextSpan(text: ' ${tr('wants')} ${kg(o.quantityKg)} ${crop.name} ${tr('at')} '),
                    TextSpan(
                        text: rupees(o.offeredTotal),
                        style: const TextStyle(fontWeight: FontWeight.w800, color: FL.green)),
                    TextSpan(text: ' ${tr('instead of')} ${rupees(o.listedTotal)}.'),
                  ]),
                  style: const TextStyle(fontSize: 15),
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
          const SizedBox(height: 6),
          Text(
            '${rupees(o.offeredPerKg, decimals: 1)}/kg • ${discount.toStringAsFixed(0)}% ${tr('below your price')} • ${o.buyerArea.split(',').first}',
            style: const TextStyle(fontSize: 12, color: FL.muted),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: AcceptDecline(
                  onAccept: () async {
                    await state.market.respondOffer(o, true);
                    if (context.mounted) toast(context, tr('Offer accepted. The buyer can now order at this price.'));
                  },
                  onDecline: () => state.market.respondOffer(o, false),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                tooltip: tr('Message buyer'),
                onPressed: () async {
                  final t = await state.market.openThread(state.user!, o.buyerId, o.buyerName);
                  if (context.mounted) push(context, ChatScreen(thread: t));
                },
                icon: const Icon(Icons.chat_outlined, color: FL.green),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
