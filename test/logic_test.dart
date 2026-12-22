import 'package:farmlink/core/config.dart';
import 'package:farmlink/core/format.dart';
import 'package:farmlink/data/catalog.dart';
import 'package:farmlink/data/seed.dart';
import 'package:farmlink/models/models.dart';
import 'package:farmlink/services/pricing_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('rupees uses Indian grouping', () {
    expect(rupees(4525), '₹4,525');
    expect(rupees(1234567), '₹12,34,567');
    expect(rupees(12.5, decimals: 1), '₹12.5');
  });

  test('delivery fee is capped', () {
    expect(AppConfig.deliveryFee(10), 40);
    expect(AppConfig.deliveryFee(500), AppConfig.deliveryMax);
  });

  test('grade A is priced above grade C', () {
    final a = PricingService.suggest('onion', grade: 'A');
    final c = PricingService.suggest('onion', grade: 'C');
    expect(a.best, greaterThan(c.best));
    expect(a.low, lessThanOrEqualTo(a.best));
    expect(a.high, greaterThanOrEqualTo(a.best));
  });

  test('selling on Farmlink beats the mandi for the deck example', () {
    final calc = ProfitComparison(
      quantityKg: 150,
      mandiRate: cropFor('onion').mandiRate,
      transportCost: 650,
      commissionPercent: 8,
      directPricePerKg: PricingService.suggest('onion').best,
      cultivationCost: 0,
    );
    expect(calc.appProfit, greaterThan(calc.traditionalProfit));
  });

  test('order money adds up', () {
    final o = FarmOrder(
      id: 'x',
      productId: 'p',
      cropKey: 'onion',
      farmerId: 'f',
      farmerName: 'F',
      farmerArea: 'A',
      buyerId: 'b',
      buyerName: 'B',
      buyerArea: 'C',
      quantityKg: 50,
      pricePerKg: 20,
      deliveryFee: 80,
      paymentMethod: 'upi',
      createdAt: 0,
    );
    expect(o.itemTotal, 1000);
    expect(o.convenienceFee, 20);
    expect(o.farmerEarning, 980);
    expect(o.buyerTotal, 1080);
    expect(FarmOrder.fromMap(o.toMap()).farmerEarning, 980);
  });

  test('demo data is consistent', () {
    final s = SeedData.build();
    final productIds = s.products.map((p) => p.id).toSet();
    expect(s.orders.every((o) => productIds.contains(o.productId)), isTrue);
    expect(s.offers.every((o) => productIds.contains(o.productId)), isTrue);
    final stats = SalesStats.from(s.orders.where((o) => o.farmerId == DemoUsers.farmer.id).toList());
    expect(stats.todayRevenue, greaterThan(0));
    expect(stats.totalKg, greaterThan(0));
  });

  test('order status flow', () {
    expect(OrderStatus.next(OrderStatus.placed), OrderStatus.accepted);
    expect(OrderStatus.next(OrderStatus.delivered), isNull);
  });
}
