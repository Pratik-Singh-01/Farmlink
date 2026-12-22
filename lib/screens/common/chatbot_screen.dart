import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/theme.dart';
import '../../data/catalog.dart';
import '../../models/models.dart';
import '../../services/chatbot_service.dart';
import '../../services/gemini_service.dart';
import '../../state/app_state.dart';
import '../../widgets/common.dart';
import 'account_screen.dart';

/// Kisan Mitra: a multilingual assistant that knows the user's listings and orders.
class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({super.key});

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _Msg {
  _Msg(this.fromUser, this.text, {this.fromAI = false});
  final bool fromUser;
  final String text;
  final bool fromAI;
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  final _ctrl = TextEditingController();
  final _scroll = ScrollController();
  final _msgs = <_Msg>[];
  bool _thinking = false;
  String _context = '';

  @override
  void initState() {
    super.initState();
    final user = context.read<AppState>().user!;
    _msgs.add(_Msg(
        false,
        tr('Namaste {name}! I am Kisan Mitra. Ask me about prices, selling, orders, payments or delivery, in English, हिंदी or मराठी.')
            .replaceAll('{name}', user.name.split(' ').first)));
    _loadContext();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// A short summary of the user's own data, so answers can be specific.
  Future<void> _loadContext() async {
    final state = context.read<AppState>();
    final user = state.user!;
    final repo = state.market.repo;
    try {
      final lines = <String>[];
      if (user.isFarmer) {
        final products =
            (await repo.query('products', field: 'farmerId', isEqualTo: user.id)).map(Product.fromMap).toList();
        final orders =
            (await repo.query('orders', field: 'farmerId', isEqualTo: user.id)).map(FarmOrder.fromMap).toList();
        lines.add(
            'Listings: ${products.isEmpty ? 'none' : products.map((p) => '${cropFor(p.cropKey).en} ${kg(p.quantityKg)} at ₹${p.pricePerKg.toStringAsFixed(0)}/kg grade ${p.grade.isEmpty ? '-' : p.grade}${p.active ? '' : ' (hidden)'}').join('; ')}');
        final pending = orders.where((o) => o.status == OrderStatus.placed).toList();
        lines.add(
            'Pending orders waiting for acceptance: ${pending.isEmpty ? 'none' : pending.map((o) => '${kg(o.quantityKg)} ${cropFor(o.cropKey).en} from ${o.buyerName}').join('; ')}');
        final active = orders.where((o) => o.isOpen && o.status != OrderStatus.placed).length;
        lines.add('Deliveries in progress: $active');
        final month = DateTime.now().month;
        final monthSales = orders
            .where((o) => o.isSale && DateTime.fromMillisecondsSinceEpoch(o.saleTime).month == month)
            .fold<double>(0, (s, o) => s + o.itemTotal);
        lines.add('Sales this month: ₹${monthSales.toStringAsFixed(0)}');
      } else {
        final orders =
            (await repo.query('orders', field: 'buyerId', isEqualTo: user.id)).map(FarmOrder.fromMap).toList();
        final open = orders.where((o) => o.isOpen).toList();
        lines.add(
            'Open orders: ${open.isEmpty ? 'none' : open.map((o) => '${kg(o.quantityKg)} ${cropFor(o.cropKey).en} from ${o.farmerName}: ${OrderStatus.label(o.status)}').join('; ')}');
        final products =
            (await repo.query('products')).map(Product.fromMap).where((p) => p.active && p.quantityKg > 0).toList();
        lines.add(
            'Available on Farmlink now: ${products.take(20).map((p) => '${cropFor(p.cropKey).en} ₹${p.pricePerKg.toStringAsFixed(0)}/kg by ${p.farmerName} (${p.farmerArea})').join('; ')}');
      }
      _context = lines.join('\n');
    } catch (_) {
      _context = '';
    }
  }

  Future<void> _send([String? preset]) async {
    final text = (preset ?? _ctrl.text).trim();
    if (text.isEmpty || _thinking) return;
    final state = context.read<AppState>();
    _ctrl.clear();
    setState(() {
      _msgs.add(_Msg(true, text));
      _thinking = true;
    });
    _scrollToEnd();
    final history = _msgs.skip(1).map((m) => GeminiTurn(m.fromUser, m.text)).toList();
    final reply =
        await ChatbotService(apiKey: state.geminiKey, user: state.user!, lang: Lang.current).reply(history, _context);
    if (!mounted) return;
    setState(() {
      _msgs.add(_Msg(false, reply.text, fromAI: reply.fromAI));
      _thinking = false;
    });
    if (reply.error != null) toast(context, '${tr('AI unavailable, showing a built-in answer')}: ${reply.error}');
    _scrollToEnd();
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent + 120,
            duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.user!;
    final suggestions = user.isFarmer
        ? [
            tr('Onion price today?'),
            tr('How do I list my produce?'),
            tr('How do I get paid?'),
            tr('How to store tomatoes?'),
            tr('What is the MSP of wheat?')
          ]
        : [
            tr('Which vegetables are fresh today?'),
            tr('What does delivery cost?'),
            tr('How do I negotiate?'),
            tr('Where is my order?')
          ];
    return Scaffold(
      appBar: FarmlinkAppBar(title: tr('Kisan Mitra')),
      body: Column(
        children: [
          Material(
            color: state.hasGeminiKey ? FL.listings : FL.analytics,
            child: InkWell(
              onTap: () => push(context, const AiSettingsScreen()),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                child: Row(children: [
                  Icon(state.hasGeminiKey ? Icons.auto_awesome_rounded : Icons.offline_bolt_outlined,
                      size: 18, color: FL.strong(state.hasGeminiKey ? FL.listings : FL.analytics)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      state.hasGeminiKey
                          ? tr('Powered by Google Gemini (free tier)')
                          : tr('Offline answers only. Tap to add a free Gemini key for full AI chat.'),
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, size: 18, color: FL.muted),
                ]),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.all(12),
              itemCount: _msgs.length + (_thinking ? 1 : 0),
              itemBuilder: (context, i) {
                if (i == _msgs.length) return _bubble(_Msg(false, '...'), typing: true);
                return _bubble(_msgs[i]);
              },
            ),
          ),
          if (_msgs.length <= 2)
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                children: [
                  for (final s in suggestions)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: ActionChip(label: Text(s), onPressed: () => _send(s)),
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
                      decoration: InputDecoration(hintText: tr('Ask anything about farming or selling')),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(onPressed: _thinking ? null : () => _send(), icon: const Icon(Icons.send)),
                ]),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bubble(_Msg m, {bool typing = false}) {
    final mine = m.fromUser;
    return Row(
      mainAxisAlignment: mine ? MainAxisAlignment.end : MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (!mine)
          const Padding(
            padding: EdgeInsets.only(right: 6, bottom: 4),
            child: CircleAvatar(
                radius: 14, backgroundColor: FL.green, child: Icon(Icons.support_agent, size: 16, color: Colors.white)),
          ),
        Flexible(
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 4),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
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
            child: typing
                ? const SizedBox(width: 36, height: 16, child: LinearProgressIndicator())
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SelectableText(m.text, style: const TextStyle(fontSize: 15, height: 1.35)),
                      if (!mine && m.fromAI)
                        const Padding(
                          padding: EdgeInsets.only(top: 4),
                          child: Text('Gemini', style: TextStyle(fontSize: 10, color: FL.muted)),
                        ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}
