import 'dart:math';

import '../core/config.dart';
import '../models/models.dart';
import 'catalog.dart';

/// Demo accounts and data, loaded the first time the app starts with an
/// empty database. Names and places follow the deck (Wakad, Kothrud,
/// Koregaon Park); everything is illustrative.
class DemoUsers {
  static final farmer =
      AppUser(id: 'f_suresh', name: 'Suresh Patil', phone: '9800000001', role: 'farmer', area: 'Manchar, Ambegaon');
  static final buyer =
      AppUser(id: 'b_anshul', name: 'Anshul Mehta', phone: '9800000101', role: 'buyer', area: 'Wakad, Pune');

  static final farmers = [
    farmer,
    AppUser(id: 'f_lata', name: 'Lata Shinde', phone: '9800000002', role: 'farmer', area: 'Junnar'),
    AppUser(id: 'f_rahul', name: 'Rahul Gaikwad', phone: '9800000003', role: 'farmer', area: 'Shirur'),
  ];

  static final buyers = [
    buyer,
    AppUser(id: 'b_mohan', name: 'Mohan Kulkarni', phone: '9800000102', role: 'buyer', area: 'Kothrud, Pune'),
    AppUser(id: 'b_ausaf', name: 'Ausaf Shaikh', phone: '9800000103', role: 'buyer', area: 'Koregaon Park, Pune'),
    AppUser(id: 'b_sonu', name: 'Sonu Jadhav', phone: '9800000104', role: 'buyer', area: 'Hadapsar, Pune'),
    AppUser(id: 'b_amol', name: 'Amol Deshmukh', phone: '9800000105', role: 'buyer', area: 'Baner, Pune'),
  ];
}

class SeedData {
  final users = <AppUser>[];
  final products = <Product>[];
  final orders = <FarmOrder>[];
  final offers = <Offer>[];
  final threads = <ChatThread>[];
  final messages = <ChatMessage>[];
  final notifications = <AppNotification>[];

  static SeedData build() {
    final s = SeedData();
    final now = DateTime.now();
    final nowMs = now.millisecondsSinceEpoch;
    final startOfToday = DateTime(now.year, now.month, now.day).millisecondsSinceEpoch;
    const hour = 3600 * 1000;
    const day = 24 * hour;
    final rnd = Random(42);

    s.users
      ..addAll(DemoUsers.farmers)
      ..addAll(DemoUsers.buyers);

    // Listings: [farmer, crop, kg, price, grade, score, unit, ratingSum, ratingCount]
    final listings = <List<Object>>[
      ['f_suresh', 'onion', 175, 28, 'A', 86, 'single', 41, 9],
      ['f_suresh', 'potato', 140, 21, 'A', 82, 'single', 27, 6],
      ['f_suresh', 'tomato', 90, 24, 'B', 71, 'single', 17, 4],
      ['f_suresh', 'spinach', 25, 34, 'A', 88, 'bunch', 9, 2],
      ['f_suresh', 'cauliflower', 60, 25, 'B', 69, 'single', 8, 2],
      ['f_lata', 'carrot', 80, 34, 'A', 84, 'single', 23, 5],
      ['f_lata', 'peas', 50, 50, 'A', 90, 'single', 14, 3],
      ['f_lata', 'methi', 20, 40, 'A', 87, 'bunch', 5, 1],
      ['f_lata', 'coriander', 15, 45, 'B', 74, 'bunch', 8, 2],
      ['f_lata', 'capsicum', 40, 45, 'A', 81, 'single', 0, 0],
      ['f_rahul', 'brinjal', 70, 33, 'B', 72, 'single', 12, 3],
      ['f_rahul', 'chilli', 30, 50, 'A', 85, 'single', 9, 2],
      ['f_rahul', 'cabbage', 100, 16, 'B', 68, 'single', 7, 2],
      ['f_rahul', 'garlic', 25, 120, 'A', 89, 'single', 5, 1],
      ['f_rahul', 'cucumber', 45, 23, 'C', 58, 'single', 3, 1],
    ];
    final farmerById = {for (final f in DemoUsers.farmers) f.id: f};
    for (var i = 0; i < listings.length; i++) {
      final l = listings[i];
      final f = farmerById[l[0]]!;
      s.products.add(Product(
        id: 'p_${l[1]}_${f.id}',
        farmerId: f.id,
        farmerName: f.name,
        farmerArea: f.area,
        cropKey: l[1] as String,
        quantityKg: (l[2] as int).toDouble(),
        pricePerKg: (l[3] as int).toDouble(),
        grade: l[4] as String,
        qualityScore: l[5] as int,
        unitType: l[6] as String,
        ratingSum: (l[7] as int).toDouble(),
        ratingCount: l[8] as int,
        createdAt: nowMs - (i + 1) * 5 * hour,
        harvestedAt: startOfToday - (i % 3) * day,
        description:
            'Fresh ${cropFor(l[1] as String).en.toLowerCase()} from ${f.area}, harvested and packed at the farm.',
      ));
    }

    Product productFor(String farmerId, String crop) =>
        s.products.firstWhere((p) => p.farmerId == farmerId && p.cropKey == crop);

    FarmOrder order({
      required String id,
      required Product p,
      required AppUser b,
      required double qty,
      required String status,
      required int createdAt,
      double? price,
      int rating = 0,
      String review = '',
      String method = 'upi',
    }) {
      final history = <String, int>{OrderStatus.placed: createdAt};
      final steps = OrderStatus.flow.indexOf(status);
      for (var k = 1; k <= steps; k++) {
        history[OrderStatus.flow[k]] = createdAt + k * 2 * hour ~/ 3;
      }
      if (status == OrderStatus.declined) history[OrderStatus.declined] = createdAt + hour;
      return FarmOrder(
        id: id,
        productId: p.id,
        cropKey: p.cropKey,
        farmerId: p.farmerId,
        farmerName: p.farmerName,
        farmerArea: p.farmerArea,
        buyerId: b.id,
        buyerName: b.name,
        buyerArea: b.area,
        quantityKg: qty,
        pricePerKg: price ?? p.pricePerKg,
        deliveryFee: AppConfig.deliveryFee(qty),
        paymentMethod: method,
        createdAt: createdAt,
        status: status,
        paid: method != 'cod' || status == OrderStatus.delivered,
        history: history,
        deliverySlot: 'Tomorrow, 7-10 am',
        rating: rating,
        review: review,
      );
    }

    // 35 days of delivered sales for Suresh, so the analytics have history.
    final sureshCrops = ['onion', 'potato', 'tomato', 'spinach', 'cauliflower'];
    final weights = [5, 4, 3, 1, 2];
    final reviews = [
      'Very fresh, delivered on time.',
      'Good quality, fair price.',
      'Better than the market. Will order again.',
      'Clean and well packed.',
    ];
    var n = 0;
    for (var d = 1; d <= 35; d++) {
      final count = 1 + rnd.nextInt(3);
      for (var k = 0; k < count; k++) {
        var pick = rnd.nextInt(weights.reduce((a, b) => a + b));
        var ci = 0;
        while (pick >= weights[ci]) {
          pick -= weights[ci];
          ci++;
        }
        final p = productFor('f_suresh', sureshCrops[ci]);
        final b = DemoUsers.buyers[rnd.nextInt(DemoUsers.buyers.length)];
        final qty = (5 + rnd.nextInt(8) * 5).toDouble();
        final rated = rnd.nextInt(3) == 0;
        s.orders.add(order(
          id: 'o_hist_${n++}',
          p: p,
          b: b,
          qty: qty,
          price: p.pricePerKg + rnd.nextInt(5) - 2,
          status: OrderStatus.delivered,
          createdAt: startOfToday - d * day + (7 + rnd.nextInt(10)) * hour,
          rating: rated ? 4 + rnd.nextInt(2) : 0,
          review: rated ? reviews[rnd.nextInt(reviews.length)] : '',
          method: rnd.nextInt(4) == 0 ? 'cod' : 'upi',
        ));
      }
    }

    // Today: two sales already on the move.
    final todayBase = max(startOfToday + 5 * 60 * 1000, nowMs - 5 * hour);
    final mohan = DemoUsers.buyers[1];
    final ausaf = DemoUsers.buyers[2];
    final sonu = DemoUsers.buyers[3];
    final amol = DemoUsers.buyers[4];
    final anshul = DemoUsers.buyer;
    s.orders.add(order(
        id: 'o_today_1',
        p: productFor('f_suresh', 'onion'),
        b: amol,
        qty: 35,
        status: OrderStatus.inTransit,
        createdAt: todayBase));
    s.orders.add(order(
        id: 'o_today_2',
        p: productFor('f_suresh', 'spinach'),
        b: sonu,
        qty: 20,
        status: OrderStatus.accepted,
        createdAt: todayBase + 30 * 60 * 1000,
        method: 'cod'));

    // Pending orders, as on the deck's "Incoming Orders" screen.
    s.orders.add(order(
        id: 'o_pend_1',
        p: productFor('f_suresh', 'potato'),
        b: anshul,
        qty: 50,
        status: OrderStatus.placed,
        createdAt: nowMs - 50 * 60 * 1000));
    s.orders.add(order(
        id: 'o_pend_2',
        p: productFor('f_suresh', 'tomato'),
        b: mohan,
        qty: 25,
        status: OrderStatus.placed,
        createdAt: nowMs - 35 * 60 * 1000));
    s.orders.add(order(
        id: 'o_pend_3',
        p: productFor('f_suresh', 'onion'),
        b: ausaf,
        qty: 40,
        status: OrderStatus.placed,
        createdAt: nowMs - 12 * 60 * 1000,
        method: 'cod'));

    // The demo buyer's own orders from other farmers.
    s.orders.add(order(
        id: 'o_anshul_1',
        p: productFor('f_lata', 'carrot'),
        b: anshul,
        qty: 15,
        status: OrderStatus.pickedUp,
        createdAt: nowMs - 4 * hour));
    s.orders.add(order(
        id: 'o_anshul_2',
        p: productFor('f_rahul', 'brinjal'),
        b: anshul,
        qty: 10,
        status: OrderStatus.delivered,
        createdAt: nowMs - 3 * day));
    s.orders.add(order(
        id: 'o_anshul_3',
        p: productFor('f_lata', 'peas'),
        b: anshul,
        qty: 8,
        status: OrderStatus.delivered,
        createdAt: nowMs - 6 * day,
        rating: 5,
        review: 'Sweet, fresh peas. Great!'));

    // Price offers waiting for Suresh, like the deck's "Negotiate product price".
    Offer offer(String id, Product p, AppUser b, double qty, double offered, int ago,
            {String status = OfferStatus.pending}) =>
        Offer(
          id: id,
          productId: p.id,
          cropKey: p.cropKey,
          farmerId: p.farmerId,
          farmerName: p.farmerName,
          buyerId: b.id,
          buyerName: b.name,
          buyerArea: b.area,
          quantityKg: qty,
          offeredTotal: offered,
          listedTotal: qty * p.pricePerKg,
          createdAt: nowMs - ago,
          status: status,
        );
    s.offers.add(offer('of_1', productFor('f_suresh', 'onion'), sonu, 20, 520, 90 * 60 * 1000));
    s.offers.add(offer('of_2', productFor('f_suresh', 'onion'), mohan, 10, 260, 60 * 60 * 1000));
    s.offers.add(offer('of_3', productFor('f_suresh', 'tomato'), amol, 10, 220, 20 * 60 * 1000));
    s.offers
        .add(offer('of_4', productFor('f_lata', 'capsicum'), anshul, 12, 500, 3 * hour, status: OfferStatus.accepted));

    // One conversation between the demo farmer and the demo buyer.
    final thread = ChatThread(
      id: 'b_anshul__f_suresh',
      participants: ['b_anshul', 'f_suresh'],
      names: {'b_anshul': anshul.name, 'f_suresh': DemoUsers.farmer.name},
    );
    final chat = [
      ['b_anshul', 'Namaste Suresh ji, are the potatoes from this week\'s harvest?', 80],
      ['f_suresh', 'Yes, dug out two days ago. Grade A, no cuts.', 75],
      ['b_anshul', 'Great, I have placed an order for 50 kg. Can it reach Wakad by tomorrow morning?', 52],
      ['f_suresh', 'Yes, pickup at 6 am, you will get it before 10.', 45],
    ];
    for (var i = 0; i < chat.length; i++) {
      final at = nowMs - (chat[i][2] as int) * 60 * 1000;
      s.messages.add(ChatMessage(
          id: 'm_$i', threadId: thread.id, senderId: chat[i][0] as String, text: chat[i][1] as String, createdAt: at));
      thread
        ..lastMessage = chat[i][1] as String
        ..lastAt = at
        ..lastSenderId = chat[i][0] as String;
    }
    s.threads.add(thread);

    AppNotification note(String id, String user, String title, String body, String type, int ago) =>
        AppNotification(id: id, userId: user, title: title, body: body, type: type, createdAt: nowMs - ago);
    s.notifications.addAll([
      note('n_1', 'f_suresh', 'New order', 'Ausaf Shaikh ordered 40 kg Onion', 'order', 12 * 60 * 1000),
      note(
          'n_2', 'f_suresh', 'New price offer', 'Amol Deshmukh offered ₹220 for 10 kg Tomato', 'offer', 20 * 60 * 1000),
      note('n_3', 'f_suresh', 'New order', 'Mohan Kulkarni ordered 25 kg Tomato', 'order', 35 * 60 * 1000),
      note('n_4', 'b_anshul', 'Offer accepted', 'Lata Shinde accepted ₹500 for 12 kg Capsicum', 'offer', 2 * hour),
      note('n_5', 'b_anshul', 'Order picked up', 'Your 15 kg Carrot left the farm in Junnar', 'order', 3 * hour),
    ]);
    return s;
  }
}
