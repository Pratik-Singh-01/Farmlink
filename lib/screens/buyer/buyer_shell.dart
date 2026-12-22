import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/l10n.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../widgets/bottom_bar.dart';
import '../common/account_screen.dart';
import '../common/messages_screen.dart';
import 'browse_screen.dart';
import 'buyer_offers_screen.dart';
import 'buyer_orders_screen.dart';

/// Buyer app: browse vegetables, orders, offers, messages, account.
class BuyerShell extends StatefulWidget {
  const BuyerShell({super.key});

  @override
  State<BuyerShell> createState() => _BuyerShellState();
}

class _BuyerShellState extends State<BuyerShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.user!;
    return StreamBuilder<List<Offer>>(
      stream: state.market.offers(buyerId: user.id),
      builder: (context, snap) {
        final accepted = (snap.data ?? const []).where((o) => o.status == OfferStatus.accepted).length;
        return Scaffold(
          body: IndexedStack(
            index: _index,
            children: const [
              BrowseScreen(),
              BuyerOrdersScreen(),
              BuyerOffersScreen(),
              MessagesScreen(),
              AccountScreen(),
            ],
          ),
          bottomNavigationBar: FarmlinkBottomBar(
            index: _index,
            onTap: (i) => setState(() => _index = i),
            items: [
              BottomItem(Icons.storefront_outlined, tr('Home')),
              BottomItem(Icons.receipt_long_outlined, tr('Orders')),
              BottomItem(Icons.handshake_outlined, tr('Offers'), badge: accepted),
              BottomItem(Icons.chat_bubble_outline, tr('Messages')),
              BottomItem(Icons.person_outline, tr('Account')),
            ],
          ),
        );
      },
    );
  }
}
