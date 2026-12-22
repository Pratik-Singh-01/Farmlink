import '../core/config.dart';
import '../data/catalog.dart';
import '../models/models.dart';

class PriceSuggestion {
  const PriceSuggestion(this.low, this.best, this.high, this.reason);
  final double low;
  final double best;
  final double high;
  final String reason;
}

/// Smart pricing: start from the APMC rate, add the margin a middleman would
/// otherwise take, adjust for quality grade, the week's trend and freshness.
class PricingService {
  static double gradeFactor(String grade) => switch (grade) {
        'A' => 1.10,
        'B' => 1.0,
        'C' => 0.85,
        _ => 1.0,
      };

  static PriceSuggestion suggest(String cropKey, {String grade = ''}) {
    final c = cropFor(cropKey);
    // Selling direct, farmer and buyer split the old middleman margin.
    var best = c.mandiRate * 1.2 * gradeFactor(grade);
    best *= 1 + (c.trend / 100) * 0.5;
    final month = DateTime.now().month;
    if (c.peakMonths.contains(month)) best *= 0.97; // plenty of supply
    best = best.roundToDouble();
    final low = (best * 0.92).roundToDouble();
    final high = (best * 1.08).roundToDouble();
    final trendWord = c.trend >= 0 ? 'up ${c.trend.toStringAsFixed(0)}%' : 'down ${(-c.trend).toStringAsFixed(0)}%';
    final gradeWord = grade.isEmpty ? 'ungraded' : 'grade $grade';
    return PriceSuggestion(
      low,
      best,
      high,
      'APMC Pune ₹${c.mandiRate.toStringAsFixed(0)}/kg, $trendWord this week, $gradeWord. '
      'Buyers pay about ₹${c.retailRate.toStringAsFixed(0)}/kg at retail.',
    );
  }
}

/// The deck's Ramesh vs Suresh comparison, as a calculator.
class ProfitComparison {
  ProfitComparison({
    required this.quantityKg,
    required this.mandiRate,
    required this.transportCost,
    required this.commissionPercent,
    required this.directPricePerKg,
    required this.cultivationCost,
  });

  final double quantityKg;
  final double mandiRate;
  final double transportCost;
  final double commissionPercent;
  final double directPricePerKg;
  final double cultivationCost;

  /// Traditional: carry it to the mandi, pay commission, hamali and transport.
  double get traditionalGross => quantityKg * mandiRate;
  double get traditionalCommission => traditionalGross * commissionPercent / 100;
  double get traditionalHandling => quantityKg * 1.0; // loading/unloading (hamali)
  double get traditionalProfit =>
      traditionalGross - traditionalCommission - traditionalHandling - transportCost - cultivationCost;

  /// Farmlink: sell from the farm, 2% fee, buyer pays the doorstep delivery.
  double get appGross => quantityKg * directPricePerKg;
  double get appFee => appGross * AppConfig.convenienceFeeRate;
  double get appProfit => appGross - appFee - cultivationCost;

  double get gain => appProfit - traditionalProfit;
  double get gainPercent => traditionalProfit <= 0 ? 0 : gain / traditionalProfit * 100;
}

/// Turns a farmer's orders into the numbers on the Sales Analytics screen.
class SalesStats {
  SalesStats._();

  late double todayRevenue;
  late double yesterdayRevenue;
  late double thisMonthRevenue;
  late double lastMonthRevenue;
  late double todayKg;
  late double totalKg;
  late double totalEarnings;
  late double feesPaid;
  late int ordersCount;
  late double avgRating;
  late Map<String, double> todayByCrop;
  late List<MapEntry<String, double>> topThisMonth;
  late List<double> last7Days; // oldest first

  static SalesStats from(List<FarmOrder> orders, {DateTime? now}) {
    final s = SalesStats._();
    final n = now ?? DateTime.now();
    final today = DateTime(n.year, n.month, n.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final monthStart = DateTime(n.year, n.month);
    final lastMonthStart = DateTime(n.year, n.month - 1);

    s.todayRevenue = 0;
    s.yesterdayRevenue = 0;
    s.thisMonthRevenue = 0;
    s.lastMonthRevenue = 0;
    s.todayKg = 0;
    s.totalKg = 0;
    s.totalEarnings = 0;
    s.feesPaid = 0;
    s.ordersCount = 0;
    s.todayByCrop = {};
    s.last7Days = List<double>.filled(7, 0.0);
    final monthByCrop = <String, double>{};
    var ratingSum = 0;
    var ratingCount = 0;

    for (final o in orders) {
      if (!o.isSale) continue;
      final t = DateTime.fromMillisecondsSinceEpoch(o.saleTime);
      s.ordersCount++;
      s.totalKg += o.quantityKg;
      s.totalEarnings += o.farmerEarning;
      s.feesPaid += o.convenienceFee;
      if (o.rating > 0) {
        ratingSum += o.rating;
        ratingCount++;
      }
      if (!t.isBefore(today)) {
        s.todayRevenue += o.itemTotal;
        s.todayKg += o.quantityKg;
        s.todayByCrop[o.cropKey] = (s.todayByCrop[o.cropKey] ?? 0) + o.quantityKg;
      } else if (!t.isBefore(yesterday)) {
        s.yesterdayRevenue += o.itemTotal;
      }
      if (!t.isBefore(monthStart)) {
        s.thisMonthRevenue += o.itemTotal;
        monthByCrop[o.cropKey] = (monthByCrop[o.cropKey] ?? 0) + o.quantityKg;
      } else if (!t.isBefore(lastMonthStart)) {
        s.lastMonthRevenue += o.itemTotal;
      }
      final daysAgo = today.difference(DateTime(t.year, t.month, t.day)).inDays;
      if (daysAgo >= 0 && daysAgo < 7) {
        s.last7Days[6 - daysAgo] += o.itemTotal;
      }
    }
    s.avgRating = ratingCount == 0 ? 0 : ratingSum / ratingCount;
    s.topThisMonth = monthByCrop.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return s;
  }

  double get todayChangePercent =>
      yesterdayRevenue == 0 ? 0 : (todayRevenue - yesterdayRevenue) / yesterdayRevenue * 100;
}
