import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../data/catalog.dart';
import '../models/models.dart';

class InventorySuggestion {
  const InventorySuggestion(this.icon, this.color, this.title, this.body);
  final IconData icon;
  final Color color;
  final String title;
  final String body;
}

/// The deck's "Inventory Suggestions": restock, re-price and what to grow next,
/// from the farmer's own stock and the last 30 days of sales.
class SuggestionService {
  static List<InventorySuggestion> build(List<Product> products, List<FarmOrder> orders) {
    final now = DateTime.now();
    final since = now.subtract(const Duration(days: 30)).millisecondsSinceEpoch;
    final soldKg = <String, double>{};
    for (final o in orders) {
      if (o.isSale && o.saleTime >= since) {
        soldKg[o.cropKey] = (soldKg[o.cropKey] ?? 0) + o.quantityKg;
      }
    }
    final out = <InventorySuggestion>[];

    for (final p in products) {
      final crop = cropFor(p.cropKey);
      final perDay = (soldKg[p.cropKey] ?? 0) / 30;
      final daysLeft = perDay == 0 ? double.infinity : p.quantityKg / perDay;

      if (p.quantityKg <= 0) {
        out.add(InventorySuggestion(
            Icons.inventory_2_outlined,
            FL.decline,
            tr('Out of stock: {crop}').replaceAll('{crop}', crop.name),
            tr('Buyers are still looking for it. Add fresh stock to keep earning.')));
      } else if (daysLeft < 4) {
        out.add(InventorySuggestion(
            Icons.trending_up,
            FL.accept,
            tr('Restock {crop} soon').replaceAll('{crop}', crop.name),
            tr('You sell about {kg} a day; current stock lasts {days} days.')
                .replaceAll('{kg}', kg(perDay.roundToDouble()))
                .replaceAll('{days}', daysLeft.toStringAsFixed(0))));
      }

      final harvested = p.harvestedAt ?? p.createdAt;
      final ageDays = now.difference(DateTime.fromMillisecondsSinceEpoch(harvested)).inDays;
      if (p.quantityKg > 0 && ageDays >= (crop.shelfDays * 0.6).floor() && ageDays > 0) {
        out.add(InventorySuggestion(
            Icons.timer_outlined,
            FL.warn,
            tr('Sell {crop} quickly').replaceAll('{crop}', crop.name),
            tr('Harvested {days} days ago and keeps about {shelf} days. Lower the price a little to clear it.')
                .replaceAll('{days}', '$ageDays')
                .replaceAll('{shelf}', '${crop.shelfDays}')));
      }

      final fair = crop.mandiRate * 1.2;
      if (p.pricePerKg > fair * 1.25 && p.quantityKg > 0) {
        out.add(InventorySuggestion(
            Icons.price_change_outlined,
            FL.warn,
            tr('{crop} is priced high').replaceAll('{crop}', crop.name),
            tr('Similar produce sells near {price}/kg. A closer price brings more orders.')
                .replaceAll('{price}', rupees(fair))));
      } else if (p.pricePerKg < crop.mandiRate && p.quantityKg > 0) {
        out.add(InventorySuggestion(
            Icons.savings_outlined,
            FL.accept,
            tr('You can ask more for {crop}').replaceAll('{crop}', crop.name),
            tr('Your price is below the APMC rate of {price}/kg.').replaceAll('{price}', rupees(crop.mandiRate))));
      }
    }

    // What to grow or bring next: in-season crops with rising prices that the farmer does not list yet.
    final listed = products.map((p) => p.cropKey).toSet();
    final ideas = crops
        .where((c) => !listed.contains(c.key) && c.trend > 0 && c.peakMonths.contains(now.month))
        .toList()
      ..sort((a, b) => b.trend.compareTo(a.trend));
    for (final c in ideas.take(3)) {
      out.add(InventorySuggestion(
          Icons.lightbulb_outline,
          FL.green,
          tr('Demand is rising for {crop}').replaceAll('{crop}', '${c.emoji} ${c.name}'),
          tr('Prices are up {pct}% this week and it is in season. Consider adding it to your listings.')
              .replaceAll('{pct}', c.trend.toStringAsFixed(0))));
    }

    if (out.isEmpty) {
      out.add(InventorySuggestion(Icons.check_circle_outline, FL.accept, tr('Your inventory looks healthy'),
          tr('Stock, prices and freshness are all in a good range.')));
    }
    return out;
  }
}
