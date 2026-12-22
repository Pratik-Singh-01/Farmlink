import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/l10n.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../widgets/bottom_bar.dart';
import '../common/account_screen.dart';
import '../common/messages_screen.dart';
import 'add_product_screen.dart';
import 'farmer_home.dart';
import 'inventory_screen.dart';

/// Farmer app: Home, Stock, Add Product, Messages, Account, as in the deck.
class FarmerShell extends StatefulWidget {
  const FarmerShell({super.key});

  @override
  State<FarmerShell> createState() => _FarmerShellState();
}

class _FarmerShellState extends State<FarmerShell> {
  int _index = 0;

  void _go(int i) => setState(() => _index = i);

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.user!;
    final pages = [
      FarmerHome(onOpenTab: _go),
      const InventoryScreen(embedded: true),
      AddProductScreen(embedded: true, onSaved: () => _go(1)),
      const MessagesScreen(),
      const AccountScreen(),
    ];
    return StreamBuilder<List<ChatThread>>(
      stream: state.market.threads(user.id),
      builder: (context, snap) {
        final unreadChats =
            (snap.data ?? const []).where((t) => t.lastSenderId.isNotEmpty && t.lastSenderId != user.id).length;
        return Scaffold(
          body: IndexedStack(index: _index, children: pages),
          bottomNavigationBar: FarmlinkBottomBar(
            index: _index,
            onTap: _go,
            items: [
              BottomItem(Icons.home_rounded, tr('Home')),
              BottomItem(Icons.inventory_2_outlined, tr('Stock')),
              BottomItem(Icons.add_box_outlined, tr('Add Product')),
              BottomItem(Icons.chat_bubble_outline, tr('Messages'), badge: unreadChats),
              BottomItem(Icons.person_outline, tr('Account')),
            ],
          ),
        );
      },
    );
  }
}
