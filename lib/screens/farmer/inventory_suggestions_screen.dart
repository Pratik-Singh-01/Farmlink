import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/l10n.dart';
import '../../core/theme.dart';
import '../../models/models.dart';
import '../../services/suggestion_service.dart';
import '../../state/app_state.dart';
import '../../widgets/common.dart';

class InventorySuggestionsScreen extends StatelessWidget {
  const InventorySuggestionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final market = state.market;
    final me = state.user!;
    return Scaffold(
      appBar: const FarmlinkAppBar(),
      body: StreamBuilder<List<Product>>(
        stream: market.products(farmerId: me.id),
        builder: (context, pSnap) => StreamBuilder<List<FarmOrder>>(
          stream: market.orders(farmerId: me.id),
          builder: (context, oSnap) {
            if (!pSnap.hasData || !oSnap.hasData) return const Center(child: CircularProgressIndicator());
            final items = SuggestionService.build(pSnap.data!, oSnap.data!);
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              children: [
                PageBand(
                tint: FL.suggest,
                  title: tr('Inventory Suggestion'),
                  icon: Icons.assignment_outlined,
                  subtitle: tr('Based on your stock, last 30 days of sales and this week\'s prices'),
                ),
                for (final s in items)
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: FL.card(),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          backgroundColor: s.color.withValues(alpha: 0.15),
                          child: Icon(s.icon, color: s.color),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(s.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                              const SizedBox(height: 2),
                              Text(s.body, style: const TextStyle(color: FL.ink)),
                            ],
                          ),
                        ),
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
}
