import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/theme.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../widgets/common.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late final AppState _state;

  @override
  void initState() {
    super.initState();
    _state = context.read<AppState>();
  }

  @override
  void dispose() {
    // Leaving the screen marks everything as read.
    final user = _state.user;
    if (user != null) _state.market.markAllRead(user.id);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      appBar: FarmlinkAppBar(title: tr('Notifications')),
      body: StreamBuilder<List<AppNotification>>(
        stream: state.market.notifications(state.user!.id),
        builder: (context, snap) {
          final list = snap.data ?? const <AppNotification>[];
          if (snap.hasData && list.isEmpty) {
            return EmptyState(icon: Icons.notifications_none, message: tr('No notifications yet.'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: list.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, i) {
              final n = list[i];
              final (icon, color) = switch (n.type) {
                'order' => (Icons.shopping_cart_outlined, FL.orders),
                'offer' => (Icons.handshake_outlined, FL.negotiate),
                'message' => (Icons.chat_bubble_outline, FL.listings),
                _ => (Icons.info_outline, FL.analytics),
              };
              return Container(
                decoration: FL.card(color: n.read ? Colors.white : FL.listings),
                child: Material(
                  type: MaterialType.transparency,
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                    leading: IconChip(icon: icon, tint: n.read ? color : Colors.white, size: 42),
                    title: Text(tr(n.title), style: TextStyle(fontWeight: n.read ? FontWeight.w600 : FontWeight.w800)),
                    subtitle: Text(n.body, style: const TextStyle(color: FL.muted)),
                    trailing: Text('${tr(dayLabel(n.createdAt))}\n${timeLabel(n.createdAt)}',
                        textAlign: TextAlign.end, style: const TextStyle(fontSize: 11, color: FL.muted)),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
