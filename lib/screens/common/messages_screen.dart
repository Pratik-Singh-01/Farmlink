import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/theme.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../widgets/common.dart';
import 'chat_screen.dart';
import 'chatbot_screen.dart';

class MessagesScreen extends StatelessWidget {
  const MessagesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final me = state.user!;
    return Scaffold(
      appBar: const FarmlinkAppBar(),
      body: StreamBuilder<List<ChatThread>>(
        stream: state.market.threads(me.id),
        builder: (context, snap) {
          final threads = snap.data ?? const <ChatThread>[];
          return ListView(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
            children: [
              PageBand(
                tint: FL.orders,title: tr('Messages'), icon: Icons.chat_bubble_outline),
              Card(
                color: FL.listings,
                child: ListTile(
                  leading: const CircleAvatar(
                      backgroundColor: FL.green, child: Icon(Icons.support_agent, color: Colors.white)),
                  title: Text(tr('Kisan Mitra'), style: const TextStyle(fontWeight: FontWeight.w800)),
                  subtitle: Text(tr('AI assistant for prices, selling and orders')),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => push(context, const ChatbotScreen()),
                ),
              ),
              const SizedBox(height: 4),
              if (snap.hasData && threads.isEmpty)
                EmptyState(
                  icon: Icons.forum_outlined,
                  message: me.isFarmer
                      ? tr('No conversations yet. Buyers can message you from your listings.')
                      : tr('No conversations yet. Send an enquiry from any product.'),
                ),
              for (final t in threads)
                Card(
                  color: Colors.white,
                  child: ListTile(
                    leading: PersonAvatar(name: t.otherName(me.id)),
                    title: Text(t.otherName(me.id), style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text(
                      '${t.lastSenderId == me.id ? '${tr('You')}: ' : ''}${t.lastMessage.isEmpty ? tr('Say hello') : t.lastMessage}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        if (t.lastAt > 0)
                          Text(timeLabel(t.lastAt), style: const TextStyle(fontSize: 11, color: FL.muted)),
                        if (t.lastSenderId.isNotEmpty && t.lastSenderId != me.id)
                          const Padding(
                            padding: EdgeInsets.only(top: 4),
                            child: CircleAvatar(radius: 5, backgroundColor: FL.green),
                          ),
                      ],
                    ),
                    onTap: () => push(context, ChatScreen(thread: t)),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
