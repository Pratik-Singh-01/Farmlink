import '../core/config.dart';

double _d(Object? v, [double fallback = 0]) => v is num ? v.toDouble() : (double.tryParse('${v ?? ''}') ?? fallback);
int _i(Object? v, [int fallback = 0]) => v is num ? v.toInt() : (int.tryParse('${v ?? ''}') ?? fallback);
String _s(Object? v, [String fallback = '']) => v == null ? fallback : '$v';
String? _sn(Object? v) => v == null || '$v'.isEmpty ? null : '$v';

class AppUser {
  AppUser({
    required this.id,
    required this.name,
    required this.phone,
    required this.role,
    required this.area,
  });

  final String id;
  final String name;
  final String phone;
  final String role; // farmer | buyer
  final String area; // village for farmers, locality for buyers

  bool get isFarmer => role == 'farmer';

  Map<String, dynamic> toMap() => {'id': id, 'name': name, 'phone': phone, 'role': role, 'area': area};

  factory AppUser.fromMap(Map<String, dynamic> m) => AppUser(
        id: _s(m['id']),
        name: _s(m['name']),
        phone: _s(m['phone']),
        role: _s(m['role'], 'buyer'),
        area: _s(m['area']),
      );
}

class Product {
  Product({
    required this.id,
    required this.farmerId,
    required this.farmerName,
    required this.farmerArea,
    required this.cropKey,
    required this.quantityKg,
    required this.pricePerKg,
    required this.createdAt,
    this.grade = '',
    this.qualityScore = 0,
    this.unitType = 'single',
    this.photoBase64,
    this.description = '',
    this.active = true,
    this.ratingSum = 0,
    this.ratingCount = 0,
    this.harvestedAt,
  });

  final String id;
  final String farmerId;
  final String farmerName;
  final String farmerArea;
  final String cropKey;
  double quantityKg;
  double pricePerKg;
  final int createdAt;
  String grade; // A, B, C or '' when not checked
  int qualityScore; // 0-100
  String unitType; // single | bunch
  String? photoBase64;
  String description;
  bool active;
  double ratingSum;
  int ratingCount;
  int? harvestedAt;

  double get rating => ratingCount == 0 ? 0 : ratingSum / ratingCount;
  double get stockValue => quantityKg * pricePerKg;

  Map<String, dynamic> toMap() => {
        'id': id,
        'farmerId': farmerId,
        'farmerName': farmerName,
        'farmerArea': farmerArea,
        'cropKey': cropKey,
        'quantityKg': quantityKg,
        'pricePerKg': pricePerKg,
        'createdAt': createdAt,
        'grade': grade,
        'qualityScore': qualityScore,
        'unitType': unitType,
        'photoBase64': photoBase64,
        'description': description,
        'active': active,
        'ratingSum': ratingSum,
        'ratingCount': ratingCount,
        'harvestedAt': harvestedAt,
      };

  factory Product.fromMap(Map<String, dynamic> m) => Product(
        id: _s(m['id']),
        farmerId: _s(m['farmerId']),
        farmerName: _s(m['farmerName']),
        farmerArea: _s(m['farmerArea']),
        cropKey: _s(m['cropKey'], 'onion'),
        quantityKg: _d(m['quantityKg']),
        pricePerKg: _d(m['pricePerKg']),
        createdAt: _i(m['createdAt']),
        grade: _s(m['grade']),
        qualityScore: _i(m['qualityScore']),
        unitType: _s(m['unitType'], 'single'),
        photoBase64: _sn(m['photoBase64']),
        description: _s(m['description']),
        active: m['active'] != false,
        ratingSum: _d(m['ratingSum']),
        ratingCount: _i(m['ratingCount']),
        harvestedAt: m['harvestedAt'] == null ? null : _i(m['harvestedAt']),
      );
}

class OrderStatus {
  static const placed = 'placed';
  static const accepted = 'accepted';
  static const pickedUp = 'picked_up';
  static const inTransit = 'in_transit';
  static const delivered = 'delivered';
  static const declined = 'declined';
  static const cancelled = 'cancelled';

  /// The delivery journey, in order.
  static const flow = [placed, accepted, pickedUp, inTransit, delivered];

  static String label(String s) => switch (s) {
        placed => 'Order placed',
        accepted => 'Accepted by farmer',
        pickedUp => 'Picked up from farm',
        inTransit => 'On the way',
        delivered => 'Delivered',
        declined => 'Declined',
        cancelled => 'Cancelled',
        _ => s,
      };

  static String? next(String s) {
    final i = flow.indexOf(s);
    if (i < 0 || i == flow.length - 1) return null;
    return flow[i + 1];
  }
}

class FarmOrder {
  FarmOrder({
    required this.id,
    required this.productId,
    required this.cropKey,
    required this.farmerId,
    required this.farmerName,
    required this.farmerArea,
    required this.buyerId,
    required this.buyerName,
    required this.buyerArea,
    required this.quantityKg,
    required this.pricePerKg,
    required this.deliveryFee,
    required this.paymentMethod,
    required this.createdAt,
    this.status = OrderStatus.placed,
    this.paid = false,
    this.history = const {},
    this.deliverySlot = '',
    this.rating = 0,
    this.review = '',
    this.offerId,
  });

  final String id;
  final String productId;
  final String cropKey;
  final String farmerId;
  final String farmerName;
  final String farmerArea;
  final String buyerId;
  final String buyerName;
  final String buyerArea;
  final double quantityKg;
  final double pricePerKg;
  final double deliveryFee;
  final String paymentMethod; // upi | card | cod
  final int createdAt;
  String status;
  bool paid;
  Map<String, int> history;
  String deliverySlot;
  int rating;
  String review;
  String? offerId;

  double get itemTotal => quantityKg * pricePerKg;
  double get convenienceFee => itemTotal * AppConfig.convenienceFeeRate;
  double get buyerTotal => itemTotal + deliveryFee;
  double get farmerEarning => itemTotal - convenienceFee;

  /// Accepted or later counts as a sale for the farmer's analytics.
  bool get isSale => OrderStatus.flow.indexOf(status) >= 1;
  bool get isOpen =>
      status != OrderStatus.delivered && status != OrderStatus.declined && status != OrderStatus.cancelled;

  int get saleTime => history[OrderStatus.accepted] ?? createdAt;

  Map<String, dynamic> toMap() => {
        'id': id,
        'productId': productId,
        'cropKey': cropKey,
        'farmerId': farmerId,
        'farmerName': farmerName,
        'farmerArea': farmerArea,
        'buyerId': buyerId,
        'buyerName': buyerName,
        'buyerArea': buyerArea,
        'quantityKg': quantityKg,
        'pricePerKg': pricePerKg,
        'deliveryFee': deliveryFee,
        'paymentMethod': paymentMethod,
        'createdAt': createdAt,
        'status': status,
        'paid': paid,
        'history': history,
        'deliverySlot': deliverySlot,
        'rating': rating,
        'review': review,
        'offerId': offerId,
      };

  factory FarmOrder.fromMap(Map<String, dynamic> m) {
    final rawHistory = m['history'];
    final history = <String, int>{};
    if (rawHistory is Map) {
      rawHistory.forEach((k, v) => history['$k'] = _i(v));
    }
    return FarmOrder(
      id: _s(m['id']),
      productId: _s(m['productId']),
      cropKey: _s(m['cropKey'], 'onion'),
      farmerId: _s(m['farmerId']),
      farmerName: _s(m['farmerName']),
      farmerArea: _s(m['farmerArea']),
      buyerId: _s(m['buyerId']),
      buyerName: _s(m['buyerName']),
      buyerArea: _s(m['buyerArea']),
      quantityKg: _d(m['quantityKg']),
      pricePerKg: _d(m['pricePerKg']),
      deliveryFee: _d(m['deliveryFee']),
      paymentMethod: _s(m['paymentMethod'], 'upi'),
      createdAt: _i(m['createdAt']),
      status: _s(m['status'], OrderStatus.placed),
      paid: m['paid'] == true,
      history: history,
      deliverySlot: _s(m['deliverySlot']),
      rating: _i(m['rating']),
      review: _s(m['review']),
      offerId: _sn(m['offerId']),
    );
  }
}

class OfferStatus {
  static const pending = 'pending';
  static const accepted = 'accepted';
  static const declined = 'declined';
  static const ordered = 'ordered';
}

class Offer {
  Offer({
    required this.id,
    required this.productId,
    required this.cropKey,
    required this.farmerId,
    required this.farmerName,
    required this.buyerId,
    required this.buyerName,
    required this.buyerArea,
    required this.quantityKg,
    required this.offeredTotal,
    required this.listedTotal,
    required this.createdAt,
    this.status = OfferStatus.pending,
  });

  final String id;
  final String productId;
  final String cropKey;
  final String farmerId;
  final String farmerName;
  final String buyerId;
  final String buyerName;
  final String buyerArea;
  final double quantityKg;
  final double offeredTotal;
  final double listedTotal;
  final int createdAt;
  String status;

  double get offeredPerKg => quantityKg == 0 ? 0 : offeredTotal / quantityKg;

  Map<String, dynamic> toMap() => {
        'id': id,
        'productId': productId,
        'cropKey': cropKey,
        'farmerId': farmerId,
        'farmerName': farmerName,
        'buyerId': buyerId,
        'buyerName': buyerName,
        'buyerArea': buyerArea,
        'quantityKg': quantityKg,
        'offeredTotal': offeredTotal,
        'listedTotal': listedTotal,
        'createdAt': createdAt,
        'status': status,
      };

  factory Offer.fromMap(Map<String, dynamic> m) => Offer(
        id: _s(m['id']),
        productId: _s(m['productId']),
        cropKey: _s(m['cropKey'], 'onion'),
        farmerId: _s(m['farmerId']),
        farmerName: _s(m['farmerName']),
        buyerId: _s(m['buyerId']),
        buyerName: _s(m['buyerName']),
        buyerArea: _s(m['buyerArea']),
        quantityKg: _d(m['quantityKg']),
        offeredTotal: _d(m['offeredTotal']),
        listedTotal: _d(m['listedTotal']),
        createdAt: _i(m['createdAt']),
        status: _s(m['status'], OfferStatus.pending),
      );
}

class ChatThread {
  ChatThread({
    required this.id,
    required this.participants,
    required this.names,
    this.lastMessage = '',
    this.lastAt = 0,
    this.lastSenderId = '',
  });

  final String id;
  final List<String> participants;
  final Map<String, String> names;
  String lastMessage;
  int lastAt;
  String lastSenderId;

  String otherId(String me) => participants.firstWhere((p) => p != me, orElse: () => me);
  String otherName(String me) => names[otherId(me)] ?? 'User';

  Map<String, dynamic> toMap() => {
        'id': id,
        'participants': participants,
        'names': names,
        'lastMessage': lastMessage,
        'lastAt': lastAt,
        'lastSenderId': lastSenderId,
      };

  factory ChatThread.fromMap(Map<String, dynamic> m) {
    final names = <String, String>{};
    final raw = m['names'];
    if (raw is Map) raw.forEach((k, v) => names['$k'] = '$v');
    return ChatThread(
      id: _s(m['id']),
      participants: (m['participants'] as List? ?? const []).map((e) => '$e').toList(),
      names: names,
      lastMessage: _s(m['lastMessage']),
      lastAt: _i(m['lastAt']),
      lastSenderId: _s(m['lastSenderId']),
    );
  }
}

class ChatMessage {
  ChatMessage({
    required this.id,
    required this.threadId,
    required this.senderId,
    required this.text,
    required this.createdAt,
  });

  final String id;
  final String threadId;
  final String senderId;
  final String text;
  final int createdAt;

  Map<String, dynamic> toMap() => {
        'id': id,
        'threadId': threadId,
        'senderId': senderId,
        'text': text,
        'createdAt': createdAt,
      };

  factory ChatMessage.fromMap(Map<String, dynamic> m) => ChatMessage(
        id: _s(m['id']),
        threadId: _s(m['threadId']),
        senderId: _s(m['senderId']),
        text: _s(m['text']),
        createdAt: _i(m['createdAt']),
      );
}

class AppNotification {
  AppNotification({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    required this.type,
    required this.createdAt,
    this.read = false,
  });

  final String id;
  final String userId;
  final String title;
  final String body;
  final String type; // order | offer | message | info
  final int createdAt;
  bool read;

  Map<String, dynamic> toMap() => {
        'id': id,
        'userId': userId,
        'title': title,
        'body': body,
        'type': type,
        'createdAt': createdAt,
        'read': read,
      };

  factory AppNotification.fromMap(Map<String, dynamic> m) => AppNotification(
        id: _s(m['id']),
        userId: _s(m['userId']),
        title: _s(m['title']),
        body: _s(m['body']),
        type: _s(m['type'], 'info'),
        createdAt: _i(m['createdAt']),
        read: m['read'] == true,
      );
}
