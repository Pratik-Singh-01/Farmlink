import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/theme.dart';
import '../../data/catalog.dart';
import '../../models/models.dart';
import '../../services/pricing_service.dart';
import '../../state/app_state.dart';
import '../../widgets/common.dart';

/// The deck's yellow "Sales Analytics" screen.
class SalesAnalyticsScreen extends StatelessWidget {
  const SalesAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      appBar: const FarmlinkAppBar(),
      body: StreamBuilder<List<FarmOrder>>(
        stream: state.market.orders(farmerId: state.user!.id),
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final s = SalesStats.from(snap.data!);
          final now = DateTime.now();
          final dayLabels = List.generate(7, (i) {
            final d = now.subtract(Duration(days: 6 - i));
            return i == 6 ? tr('Today') : '${d.day}/${d.month}';
          });
          final change = s.todayChangePercent;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              PageBand(
                tint: FL.analytics,title: tr('Sales Analytics'), icon: Icons.query_stats),
              // Revenue generated
              Container(
                padding: const EdgeInsets.all(14),
                decoration: FL.card(color: const Color(0xFFFFB866), radius: 22),
                child: Column(
                  children: [
                    Text(tr('REVENUE GENERATED'),
                        style: const TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1)),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _pill(
                            tr("Today's Revenue"),
                            rupees(s.todayRevenue),
                            s.yesterdayRevenue == 0 ? null : '${change >= 0 ? '+' : ''}${change.toStringAsFixed(0)}%',
                            change >= 0,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(child: _pill(tr("Last Month's Revenue"), rupees(s.lastMonthRevenue), null, true)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(child: _pill(tr('This month'), rupees(s.thisMonthRevenue), null, true)),
                        const SizedBox(width: 10),
                        Expanded(child: _pill(tr('Your earnings (after 2% fee)'), rupees(s.totalEarnings), null, true)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: FL.card(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tr('Last 7 days'), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                    const SizedBox(height: 10),
                    MiniBarChart(values: s.last7Days, labels: dayLabels),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _listCard(
                      tr('Most Sold Products monthly'),
                      s.topThisMonth.isEmpty
                          ? [Text(tr('No sales this month yet'))]
                          : [
                              for (var i = 0; i < s.topThisMonth.length && i < 3; i++)
                                Text('${i + 1}. ${cropFor(s.topThisMonth[i].key).name}  ${kg(s.topThisMonth[i].value)}',
                                    style: const TextStyle(fontWeight: FontWeight.w600)),
                            ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _listCard(
                      tr('SALES TODAY'),
                      s.todayByCrop.isEmpty
                          ? [Text(tr('No sales yet today'))]
                          : [
                              for (final e in s.todayByCrop.entries)
                                Text('${cropFor(e.key).name}  ${kg(e.value)}',
                                    style: const TextStyle(fontWeight: FontWeight.w600)),
                            ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                decoration: FL.card(radius: 30),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(tr('Total quantity of products sold'), style: const TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(width: 10),
                    Text('= ${kg(s.totalKg)}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  _mini(tr('Orders'), '${s.ordersCount}', Icons.receipt_long_outlined),
                  const SizedBox(width: 10),
                  _mini(tr('Avg rating'), s.avgRating == 0 ? '-' : '${s.avgRating.toStringAsFixed(1)} ★',
                      Icons.star_outline),
                  const SizedBox(width: 10),
                  _mini(tr('Fees paid'), rupees(s.feesPaid), Icons.percent),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _pill(String label, String value, String? delta, bool up) => Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
        child: Column(
          children: [
            Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
            FittedBox(child: Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800))),
            if (delta != null)
              Text(delta,
                  style: TextStyle(fontSize: 12, color: up ? FL.accept : FL.decline, fontWeight: FontWeight.w700)),
          ],
        ),
      );

  Widget _listCard(String title, List<Widget> rows) => Container(
        padding: const EdgeInsets.all(12),
        decoration: FL.card(radius: 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            ...rows.map((r) => Padding(padding: const EdgeInsets.only(bottom: 3), child: r)),
          ],
        ),
      );

  Widget _mini(String label, String value, IconData icon) => Expanded(
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: FL.card(),
          child: Column(
            children: [
              Icon(icon, size: 20),
              FittedBox(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16))),
              Text(label, style: const TextStyle(fontSize: 11, color: FL.muted)),
            ],
          ),
        ),
      );
}
