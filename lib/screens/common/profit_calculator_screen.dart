import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/theme.dart';
import '../../data/catalog.dart';
import '../../services/pricing_service.dart';
import '../../widgets/common.dart';

/// The deck's user persona as a calculator: Ramesh sells at the mandi,
/// Suresh sells through Farmlink.
class ProfitCalculatorScreen extends StatefulWidget {
  const ProfitCalculatorScreen({super.key});

  @override
  State<ProfitCalculatorScreen> createState() => _ProfitCalculatorScreenState();
}

class _ProfitCalculatorScreenState extends State<ProfitCalculatorScreen> {
  String _crop = 'onion';
  double _qty = 150;
  double _transport = 650;
  double _commission = 8;
  double _cost = 0;

  @override
  Widget build(BuildContext context) {
    final c = cropFor(_crop);
    final direct = PricingService.suggest(_crop).best;
    final calc = ProfitComparison(
      quantityKg: _qty,
      mandiRate: c.mandiRate,
      transportCost: _transport,
      commissionPercent: _commission,
      directPricePerKg: direct,
      cultivationCost: _cost,
    );
    return Scaffold(
      appBar: const FarmlinkAppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          PageBand(
                tint: FL.profit,
              title: tr('Profit calculator'),
              icon: Icons.calculate_outlined,
              subtitle: tr('Mandi vs selling directly on Farmlink')),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: FL.card(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                OutlinedButton.icon(
                  onPressed: () async {
                    final k = await pickCrop(context, selected: _crop);
                    if (k != null) setState(() => _crop = k);
                  },
                  icon: Text(c.emoji, style: const TextStyle(fontSize: 20)),
                  label: Text(c.name),
                ),
                _slider(tr('Quantity'), kg(_qty), _qty, 10, 1000, (v) => _qty = v.roundToDouble()),
                _slider(tr('Transport to mandi'), rupees(_transport), _transport, 0, 3000,
                    (v) => _transport = ((v / 10).round() * 10).toDouble()),
                _slider(tr('Commission (adat)'), '${_commission.toStringAsFixed(0)}%', _commission, 0, 15,
                    (v) => _commission = v.roundToDouble()),
                _slider(tr('Cost of cultivation'), rupees(_cost), _cost, 0, 20000,
                    (v) => _cost = ((v / 100).round() * 100).toDouble()),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _persona(
                  name: 'Ramesh',
                  subtitle: tr('Traditional mandi'),
                  color: const Color(0xFFFFE0E0),
                  icon: Icons.trending_down,
                  iconColor: FL.decline,
                  lines: [
                    ('${tr('Sale')} @ ${rupees(c.mandiRate)}/kg', rupees(calc.traditionalGross)),
                    (tr('Commission'), '- ${rupees(calc.traditionalCommission)}'),
                    (tr('Hamali / handling'), '- ${rupees(calc.traditionalHandling)}'),
                    (tr('Transport'), '- ${rupees(_transport)}'),
                    if (_cost > 0) (tr('Cultivation'), '- ${rupees(_cost)}'),
                  ],
                  total: calc.traditionalProfit,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _persona(
                  name: 'Suresh',
                  subtitle: tr('Using Farmlink'),
                  color: const Color(0xFFDFF5D8),
                  icon: Icons.trending_up,
                  iconColor: FL.accept,
                  lines: [
                    ('${tr('Sale')} @ ${rupees(direct)}/kg', rupees(calc.appGross)),
                    (tr('2% convenience fee'), '- ${rupees(calc.appFee)}'),
                    (tr('Transport'), tr('Free pickup')),
                    if (_cost > 0) (tr('Cultivation'), '- ${rupees(_cost)}'),
                  ],
                  total: calc.appProfit,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: FL.card(color: FL.green),
            child: Column(children: [
              Text(tr('Extra earning with Farmlink'), style: const TextStyle(color: Colors.white70)),
              Text(
                '${calc.gain >= 0 ? '+' : ''}${rupees(calc.gain)}',
                style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w900),
              ),
              if (calc.gainPercent != 0)
                Text('${calc.gainPercent.toStringAsFixed(0)}% ${tr('more profit')}',
                    style: const TextStyle(color: Colors.white)),
            ]),
          ),
          const SizedBox(height: 10),
          Text(
              tr('Direct price uses Farmlink smart pricing. Buyers pay the doorstep delivery fee, so the farmer has no transport cost.'),
              style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  Widget _slider(String label, String value, double v, double min, double max, void Function(double) onSet) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600))),
            Text(value, style: const TextStyle(fontWeight: FontWeight.w800)),
          ]),
          Slider(value: v.clamp(min, max).toDouble(), min: min, max: max, onChanged: (x) => setState(() => onSet(x))),
        ],
      ),
    );
  }

  Widget _persona({
    required String name,
    required String subtitle,
    required Color color,
    required IconData icon,
    required Color iconColor,
    required List<(String, String)> lines,
    required double total,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: FL.card(color: color),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            PersonAvatar(name: name, radius: 16),
            const SizedBox(width: 6),
            Expanded(child: Text(name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16))),
            Icon(icon, color: iconColor),
          ]),
          Text(subtitle, style: const TextStyle(fontSize: 12, color: FL.muted)),
          const Divider(),
          for (final (l, v) in lines)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l, style: const TextStyle(fontSize: 11.5, color: FL.muted)),
                Text(v, style: const TextStyle(fontWeight: FontWeight.w600)),
              ]),
            ),
          const Divider(),
          Text(tr('Profit'), style: const TextStyle(fontSize: 12)),
          FittedBox(
              child:
                  Text(rupees(total), style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: iconColor))),
        ],
      ),
    );
  }
}
