import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/theme.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../widgets/common.dart';

/// Farmer-buyer conversation ("Send Enquiry", "Messages").
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, required this.thread, this.draft});
  final ChatThread thread;
  final String? draft;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  late final TextEditingController _ctrl = TextEditingController(text: widget.draft ?? '');
  final _scroll = ScrollController();

  @override
  void dispose() {
    _ctrl.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _send([String? text]) async {
    final state = context.read<AppState>();
    final value = (text ?? _ctrl.text).trim();
    if (value.isEmpty) return;
    _ctrl.clear();
    await state.market.sendMessage(widget.thread, state.user!, value);
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final me = state.user!;
    final quick = me.isFarmer
        ? [
            tr('Yes, it is available.'),
            tr('Pickup tomorrow at 6 am.'),
            tr('Price is final, sorry.'),
            tr('I can give 5% off for 50 kg or more.')
          ]
        : [
            tr('Is it available today?'),
            tr('Can you deliver by tomorrow morning?'),
            tr('Can you give a better price for bulk?'),
            tr('Thank you!')
          ];
    return Scaffold(
      appBar: FarmlinkAppBar(title: widget.thread.otherName(me.id)),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<List<ChatMessage>>(
              stream: state.market.messages(widget.thread.id),
              builder: (context, snap) {
                final msgs = snap.data ?? const <ChatMessage>[];
                _scrollToEnd();
                if (snap.hasData && msgs.isEmpty) {
                  return EmptyState(icon: Icons.waving_hand_outlined, message: tr('Start the conversation'));
                }
                return ListView.builder(
                  controller: _scroll,
                  padding: const EdgeInsets.all(12),
                  itemCount: msgs.length,
                  itemBuilder: (context, i) {
                    final m = msgs[i];
                    final mine = m.senderId == me.id;
                    final showDay = i == 0 || dayLabel(msgs[i - 1].createdAt) != dayLabel(m.createdAt);
                    return Column(
                      children: [
                        if (showDay)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child:
                                Text(tr(dayLabel(m.createdAt)), style: const TextStyle(fontSize: 12, color: FL.muted)),
                          ),
                        Align(
                          alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
                          child: Container(
                            constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.78),
                            margin: const EdgeInsets.symmetric(vertical: 3),
                            padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
                            decoration: BoxDecoration(
                              color: mine ? FL.listings : FL.surface,
                              borderRadius: BorderRadius.only(
                                topLeft: const Radius.circular(18),
                                topRight: const Radius.circular(18),
                                bottomLeft: Radius.circular(mine ? 18 : 4),
                                bottomRight: Radius.circular(mine ? 4 : 18),
                              ),
                              border: Border.all(color: mine ? FL.green.withValues(alpha: 0.25) : FL.line),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(m.text, style: const TextStyle(fontSize: 15)),
                                Text(timeLabel(m.createdAt), style: const TextStyle(fontSize: 10, color: FL.muted)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              children: [
                for (final q in quick)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ActionChip(label: Text(q), onPressed: () => _send(q)),
                  ),
              ],
            ),
          ),
          DecoratedBox(
            decoration: const BoxDecoration(
              color: FL.surface,
              border: Border(top: BorderSide(color: FL.line)),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                child: Row(children: [
                  Expanded(
                    child: TextField(
                      controller: _ctrl,
                      minLines: 1,
                      maxLines: 4,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      decoration: InputDecoration(hintText: tr('Type a message')),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(onPressed: () => _send(), icon: const Icon(Icons.send)),
                ]),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
