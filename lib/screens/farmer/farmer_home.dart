import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/theme.dart';
import '../../models/models.dart';
import '../../services/pricing_service.dart';
import '../../state/app_state.dart';
import '../../widgets/common.dart';
import '../common/chatbot_screen.dart';
import '../common/market_prices_screen.dart';
import '../common/profit_calculator_screen.dart';
import 'incoming_orders_screen.dart';
import 'inventory_suggestions_screen.dart';
import 'listings_screen.dart';
import 'negotiations_screen.dart';
import 'quality_check_screen.dart';
import 'sales_analytics_screen.dart';

/// The farmer dashboard from the deck: Listings, View Inventory,
/// Sales Analytics, Incoming Orders, AI quality check, Inventory Suggestion.
class FarmerHome extends StatelessWidget {
  const FarmerHome({super.key, required this.onOpenTab});
  final ValueChanged<int> onOpenTab;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.user!;
    final market = state.market;
    return Scaffold(
      appBar: const FarmlinkAppBar(),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'kisan-mitra',
        onPressed: () => push(context, const ChatbotScreen()),
        icon: const Icon(Icons.support_agent_rounded),
        label: Text(tr('Kisan Mitra')),
      ),
      body: StreamBuilder<List<FarmOrder>>(
        stream: market.orders(farmerId: user.id),
        builder: (context, orderSnap) {
          final orders = orderSnap.data ?? const <FarmOrder>[];
          final pending = orders.where((o) => o.status == OrderStatus.placed).length;
          final stats = SalesStats.from(orders);
          return StreamBuilder<List<Offer>>(
            stream: market.offers(farmerId: user.id),
            builder: (context, offerSnap) {
              final offers = (offerSnap.data ?? const <Offer>[]).where((o) => o.status == OfferStatus.pending).length;
              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
                children: [
                  Text(
                    '${tr('Namaste')}, ${user.name.split(' ').first} 🙏',
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: -0.6, color: FL.ink),
                  ),
                  const SizedBox(height: 2),
                  Text(user.area, style: const TextStyle(color: FL.muted, fontSize: 13.5)),
                  const SizedBox(height: 12),
                  _TodayCard(stats: stats, onTap: () => push(context, const SalesAnalyticsScreen())),
                  const SizedBox(height: 14),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.15,
                    children: [
                      DashboardTile(
                        label: tr('Listings'),
                        icon: Icons.shopping_basket_outlined,
                        color: FL.listings,
                        onTap: () => push(context, const ListingsScreen()),
                      ),
                      DashboardTile(
                        label: tr('View Inventory'),
                        icon: Icons.inventory_outlined,
                        color: FL.inventory,
                        onTap: () => onOpenTab(1),
                      ),
                      DashboardTile(
                        label: tr('Sales Analytics'),
                        icon: Icons.query_stats,
                        color: FL.analytics,
                        onTap: () => push(context, const SalesAnalyticsScreen()),
                      ),
                      DashboardTile(
                        label: tr('Incoming Orders'),
                        icon: Icons.shopping_cart_checkout,
                        color: FL.orders,
                        badge: pending,
                        onTap: () => push(context, const IncomingOrdersScreen()),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  DashboardTile(
                    wide: true,
                    label: tr('Check estimate Quality'),
                    subtitle: tr('(Using AI)'),
                    icon: Icons.memory,
                    color: FL.quality,
                    onTap: () => push(context, const QualityCheckScreen()),
                  ),
                  const SizedBox(height: 12),
                  DashboardTile(
                    wide: true,
                    label: tr('Inventory Suggestion'),
                    icon: Icons.assignment_outlined,
                    color: FL.suggest,
                    onTap: () => push(context, const InventorySuggestionsScreen()),
                  ),
                  const SizedBox(height: 12),
                  DashboardTile(
                    wide: true,
                    label: tr('Negotiate product price'),
                    subtitle: offers > 0 ? tr('{n} offers waiting').replaceAll('{n}', '$offers') : null,
                    icon: Icons.forum_outlined,
                    color: FL.negotiate,
                    badge: offers,
                    onTap: () => push(context, const NegotiationsScreen()),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 130,
                    child: Row(
                      children: [
                        Expanded(
                          child: DashboardTile(
                            label: tr('Live MSP & Market'),
                            icon: Icons.currency_rupee,
                            color: FL.market,
                            onTap: () => push(context, const MarketPricesScreen()),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DashboardTile(
                            label: tr('Profit calculator'),
                            icon: Icons.calculate_outlined,
                            color: FL.profit,
                            onTap: () => push(context, const ProfitCalculatorScreen()),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _TodayCard extends StatelessWidget {
  const _TodayCard({required this.stats, required this.onTap});
  final SalesStats stats;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final change = stats.todayChangePercent;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: FL.hero(),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tr("Today's Revenue"), style: const TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 4),
                  Text(rupees(stats.todayRevenue),
                      style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: -0.6)),
                  if (stats.yesterdayRevenue > 0) ...[
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${change >= 0 ? '▲' : '▼'} ${change.abs().toStringAsFixed(0)}% ${tr('vs yesterday')}',
                        style: TextStyle(
                            color: change >= 0 ? const Color(0xFFDFFFD6) : const Color(0xFFFFE4E6),
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(tr("Last Month's Revenue"), style: const TextStyle(color: Colors.white70, fontSize: 12)),
                const SizedBox(height: 2),
                Text(rupees(stats.lastMonthRevenue),
                    style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Text('${tr('Sold today')}: ${kg(stats.todayKg)}',
                    style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w500)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
