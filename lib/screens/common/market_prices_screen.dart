import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/theme.dart';
import '../../data/catalog.dart';
import '../../services/pricing_service.dart';
import '../../widgets/common.dart';

/// "Live MSP Details" and mandi rates, with the Farmlink suggested direct price.
class MarketPricesScreen extends StatefulWidget {
  const MarketPricesScreen({super.key});

  @override
  State<MarketPricesScreen> createState() => _MarketPricesScreenState();
}

class _MarketPricesScreenState extends State<MarketPricesScreen> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final list = crops.where((c) {
      if (_q.isEmpty) return true;
      final q = _q.toLowerCase();
      return c.en.toLowerCase().contains(q) || c.hi.contains(q) || c.mr.contains(q);
    }).toList();
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: const FarmlinkAppBar(),
        body: Column(
          children: [
            PageBand(
                tint: FL.market,
              title: tr('Market prices'),
              icon: Icons.currency_rupee,
              subtitle: '${tr('Pune APMC, updated')} ${dateLabel(DateTime.now().millisecondsSinceEpoch)}',
            ),
            TabBar(
                labelColor: FL.ink, indicatorColor: FL.ink, tabs: [Tab(text: tr('Vegetables')), Tab(text: tr('MSP'))]),
            Expanded(
              child: TabBarView(
                children: [
                  ListView(
                    padding: const EdgeInsets.all(12),
                    children: [
                      TextField(
                        onChanged: (v) => setState(() => _q = v.trim()),
                        decoration:
                            InputDecoration(hintText: tr('Search vegetables'), prefixIcon: const Icon(Icons.search)),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        decoration: FL.card(),
                        child: Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
                              child: Row(children: [
                                Expanded(flex: 4, child: Text(tr('Vegetable'), style: _head)),
                                Expanded(flex: 3, child: Text(tr('APMC'), style: _head, textAlign: TextAlign.end)),
                                Expanded(flex: 3, child: Text(tr('Farmlink'), style: _head, textAlign: TextAlign.end)),
                                Expanded(flex: 2, child: Text(tr('Week'), style: _head, textAlign: TextAlign.end)),
                              ]),
                            ),
                            const Divider(height: 1),
                            for (final c in list) ...[
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                child: Row(children: [
                                  Expanded(
                                      flex: 4,
                                      child: Text('${c.emoji} ${c.name}',
                                          style: const TextStyle(fontWeight: FontWeight.w600))),
                                  Expanded(flex: 3, child: Text('${rupees(c.mandiRate)}/kg', textAlign: TextAlign.end)),
                                  Expanded(
                                    flex: 3,
                                    child: Text('${rupees(PricingService.suggest(c.key).best)}/kg',
                                        textAlign: TextAlign.end,
                                        style: const TextStyle(color: FL.green, fontWeight: FontWeight.w700)),
                                  ),
                                  Expanded(
                                    flex: 2,
                                    child: Text(
                                      '${c.trend >= 0 ? '▲' : '▼'}${c.trend.abs().toStringAsFixed(0)}%',
                                      textAlign: TextAlign.end,
                                      style: TextStyle(
                                          color: c.trend >= 0 ? FL.accept : FL.decline, fontWeight: FontWeight.w700),
                                    ),
                                  ),
                                ]),
                              ),
                              const Divider(height: 1),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        tr('APMC = wholesale rate at the Pune market yard. Farmlink = suggested price when you sell directly. Illustrative figures; check agmarknet.gov.in for official daily rates.'),
                        style: const TextStyle(fontSize: 12, color: FL.ink),
                      ),
                    ],
                  ),
                  ListView(
                    padding: const EdgeInsets.all(12),
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: FL.card(color: const Color(0xFFFFF8E1)),
                        child: Text(
                          tr('Only about 6% of Indian farmers sell at MSP. Vegetables have no MSP; these are the government support prices for field crops, per quintal (100 kg).'),
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        decoration: FL.card(),
                        child: Material(
                          type: MaterialType.transparency,
                          child: Column(children: [
                            for (final m in mspList) ...[
                              ListTile(
                                title: Text(m.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                                subtitle: Text(m.season),
                                trailing: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(rupees(m.perQuintal),
                                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                                    Text('${rupees(m.perQuintal / 100, decimals: 2)}/kg',
                                        style: const TextStyle(fontSize: 11, color: FL.muted)),
                                  ],
                                ),
                              ),
                              const Divider(height: 1),
                            ],
                          ]),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                          tr('Source: CACP / Government of India notifications. Confirm current values before selling.'),
                          style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static const _head = TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: FL.muted);
}
