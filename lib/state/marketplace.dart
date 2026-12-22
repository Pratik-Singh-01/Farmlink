import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/catalog.dart';
import '../data/repository.dart';
import '../data/seed.dart';
import '../models/models.dart';

/// All of Farmlink's business rules, on top of a [FarmRepository].
/// Screens read live data from here and call its actions.
class Marketplace {
  Marketplace(this.repo);

  final FarmRepository repo;
  final Map<String, _Live<dynamic>> _live = {};

  int get _now => DateTime.now().millisecondsSinceEpoch;
  String newId(String collection) => repo.newId(collection);

  /// Streams are shared and replay their latest value, so rebuilding a
  /// screen never flashes a loading state.
  Stream<T> _cached<T>(String key, Stream<T> Function() create) {
    final live = _live.putIfAbsent(key, () => _Live<T>(create())) as _Live<T>;
    return live.stream;
  }

  void clearCache() {
    for (final l in _live.values) {
      l.dispose();
    }
    _live.clear();
  }

  // ---------------------------------------------------------------- setup

  Future<void> seedIfEmpty() async {
    final existing = await repo.query('products');
    if (existing.isNotEmpty) return;
    await loadDemoData();
  }

  Future<void> loadDemoData() async {
    final s = SeedData.build();
    for (final u in s.users) {
      await repo.set('users', u.id, u.toMap());
    }
    for (final p in s.products) {
      await repo.set('products', p.id, p.toMap());
    }
    for (final o in s.orders) {
      await repo.set('orders', o.id, o.toMap());
    }
    for (final o in s.offers) {
      await repo.set('offers', o.id, o.toMap());
    }
    for (final t in s.threads) {
      await repo.set('threads', t.id, t.toMap());
    }
    for (final m in s.messages) {
      await repo.set('messages', m.id, m.toMap());
    }
    for (final n in s.notifications) {
      await repo.set('notifications', n.id, n.toMap());
    }
  }

  Future<void> saveUser(AppUser u) => repo.set('users', u.id, u.toMap());

  // ------------------------------------------------------------- products

  Stream<List<Product>> products({String? farmerId}) => _cached(
        'products:$farmerId',
        () => repo
            .watch('products', field: farmerId == null ? null : 'farmerId', isEqualTo: farmerId)
            .map((l) => l.map(Product.fromMap).toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt))),
      );

  /// What buyers can see: active listings with stock left.
  Stream<List<Product>> marketProducts() => _cached(
        'market',
        () => products().map((l) => l.where((p) => p.active && p.quantityKg > 0).toList()),
      );

  Stream<Product?> product(String id) => _cached(
        'product:$id',
        () => products().map((l) {
          for (final p in l) {
            if (p.id == id) return p;
          }
          return null;
        }),
      );

  Future<void> saveProduct(Product p) => repo.set('products', p.id, p.toMap());
  Future<void> deleteProduct(String id) => repo.delete('products', id);
  Future<void> setStock(Product p, double kg) => repo.update('products', p.id, {'quantityKg': kg < 0 ? 0.0 : kg});
  Future<void> setActive(Product p, bool active) => repo.update('products', p.id, {'active': active});

  // --------------------------------------------------------------- orders

  Stream<List<FarmOrder>> orders({String? farmerId, String? buyerId}) => _cached(
        'orders:$farmerId:$buyerId',
        () => repo
            .watch('orders',
                field: farmerId != null ? 'farmerId' : (buyerId != null ? 'buyerId' : null),
                isEqualTo: farmerId ?? buyerId)
            .map((l) => l.map(FarmOrder.fromMap).toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt))),
      );

  Stream<FarmOrder?> order(String id) => _cached(
        'order:$id',
        () => repo.watch('orders', field: 'id', isEqualTo: id).map(
              (l) => l.isEmpty ? null : FarmOrder.fromMap(l.first),
            ),
      );

  Future<FarmOrder> placeOrder({
    required AppUser buyer,
    required Product product,
    required double quantityKg,
    required double pricePerKg,
    required double deliveryFee,
    required String paymentMethod,
    required String deliverySlot,
    Offer? offer,
  }) async {
    final now = _now;
    final o = FarmOrder(
      id: newId('orders'),
      productId: product.id,
      cropKey: product.cropKey,
      farmerId: product.farmerId,
      farmerName: product.farmerName,
      farmerArea: product.farmerArea,
      buyerId: buyer.id,
      buyerName: buyer.name,
      buyerArea: buyer.area,
      quantityKg: quantityKg,
      pricePerKg: pricePerKg,
      deliveryFee: deliveryFee,
      paymentMethod: paymentMethod,
      createdAt: now,
      paid: paymentMethod != 'cod',
      history: {OrderStatus.placed: now},
      deliverySlot: deliverySlot,
      offerId: offer?.id,
    );
    await repo.set('orders', o.id, o.toMap());
    if (offer != null) {
      await repo.update('offers', offer.id, {'status': OfferStatus.ordered});
    }
    await notify(
      product.farmerId,
      'New order',
      '${buyer.name} ordered ${_kg(quantityKg)} ${cropFor(product.cropKey).en}',
      'order',
    );
    return o;
  }

  Future<void> setOrderStatus(FarmOrder o, String status) async {
    final history = {...o.history, status: _now};
    final changes = <String, dynamic>{'status': status, 'history': history};
    if (status == OrderStatus.delivered) changes['paid'] = true;
    await repo.update('orders', o.id, changes);

    // Stock leaves the farmer's inventory once they accept.
    if (status == OrderStatus.accepted) {
      final raw = await repo.get('products', o.productId);
      if (raw != null) {
        final p = Product.fromMap(raw);
        await setStock(p, p.quantityKg - o.quantityKg);
      }
    }

    final crop = cropFor(o.cropKey).en;
    final (title, body) = switch (status) {
      OrderStatus.accepted => ('Order accepted', '${o.farmerName} accepted your ${_kg(o.quantityKg)} $crop order'),
      OrderStatus.declined => ('Order declined', '${o.farmerName} could not take your $crop order'),
      OrderStatus.pickedUp => ('Order picked up', 'Your ${_kg(o.quantityKg)} $crop left the farm in ${o.farmerArea}'),
      OrderStatus.inTransit => ('On the way', 'Your $crop will reach ${o.buyerArea} within 24 hours'),
      OrderStatus.delivered => ('Delivered', 'Your $crop was delivered. Please rate the farmer.'),
      _ => ('Order update', OrderStatus.label(status)),
    };
    await notify(o.buyerId, title, body, 'order');
    if (status == OrderStatus.cancelled) {
      await notify(o.farmerId, 'Order cancelled', '${o.buyerName} cancelled the $crop order', 'order');
    }
  }

  Future<void> rateOrder(FarmOrder o, int rating, String review) async {
    await repo.update('orders', o.id, {'rating': rating, 'review': review});
    final raw = await repo.get('products', o.productId);
    if (raw != null) {
      final p = Product.fromMap(raw);
      await repo.update('products', p.id, {
        'ratingSum': p.ratingSum + rating,
        'ratingCount': p.ratingCount + 1,
      });
    }
    await notify(o.farmerId, 'New rating', '${o.buyerName} rated your ${cropFor(o.cropKey).en} $rating★', 'info');
  }

  // --------------------------------------------------------------- offers

  Stream<List<Offer>> offers({String? farmerId, String? buyerId}) => _cached(
        'offers:$farmerId:$buyerId',
        () => repo
            .watch('offers', field: farmerId != null ? 'farmerId' : 'buyerId', isEqualTo: farmerId ?? buyerId)
            .map((l) => l.map(Offer.fromMap).toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt))),
      );

  Future<void> makeOffer({
    required AppUser buyer,
    required Product product,
    required double quantityKg,
    required double offeredTotal,
  }) async {
    final o = Offer(
      id: newId('offers'),
      productId: product.id,
      cropKey: product.cropKey,
      farmerId: product.farmerId,
      farmerName: product.farmerName,
      buyerId: buyer.id,
      buyerName: buyer.name,
      buyerArea: buyer.area,
      quantityKg: quantityKg,
      offeredTotal: offeredTotal,
      listedTotal: quantityKg * product.pricePerKg,
      createdAt: _now,
    );
    await repo.set('offers', o.id, o.toMap());
    await notify(
      product.farmerId,
      'New price offer',
      '${buyer.name} offered ₹${offeredTotal.round()} for ${_kg(quantityKg)} ${cropFor(product.cropKey).en}',
      'offer',
    );
  }

  Future<void> respondOffer(Offer o, bool accept) async {
    await repo.update('offers', o.id, {'status': accept ? OfferStatus.accepted : OfferStatus.declined});
    final crop = cropFor(o.cropKey).en;
    await notify(
      o.buyerId,
      accept ? 'Offer accepted' : 'Offer declined',
      accept
          ? '${o.farmerName} accepted ₹${o.offeredTotal.round()} for ${_kg(o.quantityKg)} $crop. Place your order now.'
          : '${o.farmerName} declined your offer for $crop',
      'offer',
    );
  }

  // ----------------------------------------------------------------- chat

  static String threadIdFor(String a, String b) {
    final ids = [a, b]..sort();
    return '${ids[0]}__${ids[1]}';
  }

  Stream<List<ChatThread>> threads(String userId) => _cached(
        'threads:$userId',
        () => repo
            .watch('threads', field: 'participants', isEqualTo: userId, arrayContains: true)
            .map((l) => l.map(ChatThread.fromMap).toList()..sort((a, b) => b.lastAt.compareTo(a.lastAt))),
      );

  Stream<List<ChatMessage>> messages(String threadId) => _cached(
        'messages:$threadId',
        () => repo
            .watch('messages', field: 'threadId', isEqualTo: threadId)
            .map((l) => l.map(ChatMessage.fromMap).toList()..sort((a, b) => a.createdAt.compareTo(b.createdAt))),
      );

  Future<ChatThread> openThread(AppUser me, String otherId, String otherName) async {
    final id = threadIdFor(me.id, otherId);
    final raw = await repo.get('threads', id);
    if (raw != null) return ChatThread.fromMap(raw);
    final t = ChatThread(
      id: id,
      participants: [me.id, otherId],
      names: {me.id: me.name, otherId: otherName},
      lastAt: _now,
    );
    await repo.set('threads', id, t.toMap());
    return t;
  }

  Future<void> sendMessage(ChatThread t, AppUser me, String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    final now = _now;
    final m = ChatMessage(
      id: newId('messages'),
      threadId: t.id,
      senderId: me.id,
      text: trimmed,
      createdAt: now,
    );
    await repo.set('messages', m.id, m.toMap());
    await repo.update('threads', t.id, {
      'lastMessage': trimmed,
      'lastAt': now,
      'lastSenderId': me.id,
      'participants': t.participants,
      'names': {...t.names, me.id: me.name},
    });
    await notify(t.otherId(me.id), 'Message from ${me.name}', trimmed, 'message');
  }

  // -------------------------------------------------------- notifications

  Stream<List<AppNotification>> notifications(String userId) => _cached(
        'notifications:$userId',
        () => repo
            .watch('notifications', field: 'userId', isEqualTo: userId)
            .map((l) => l.map(AppNotification.fromMap).toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt))),
      );

  Future<void> notify(String userId, String title, String body, String type) async {
    final n = AppNotification(
      id: newId('notifications'),
      userId: userId,
      title: title,
      body: body,
      type: type,
      createdAt: _now,
    );
    try {
      await repo.set('notifications', n.id, n.toMap());
    } catch (e) {
      debugPrint('Notification not saved: $e');
    }
  }

  Future<void> markAllRead(String userId) async {
    final list = await repo.query('notifications', field: 'userId', isEqualTo: userId);
    for (final n in list) {
      if (n['read'] != true) {
        await repo.update('notifications', '${n['id']}', {'read': true});
      }
    }
  }

  String _kg(double v) => v == v.roundToDouble() ? '${v.toInt()} kg' : '${v.toStringAsFixed(1)} kg';
}

/// A stream that remembers its latest value and replays it to new listeners.
class _Live<T> {
  _Live(Stream<T> source) {
    _sub = source.listen(
      (v) {
        _last = v;
        _has = true;
        for (final c in List.of(_listeners)) {
          c.add(v);
        }
      },
      onError: (Object e, StackTrace st) {
        for (final c in List.of(_listeners)) {
          c.addError(e, st);
        }
      },
    );
    stream = Stream<T>.multi((c) {
      _listeners.add(c);
      if (_has) c.add(_last as T);
      c.onCancel = () {
        _listeners.remove(c);
      };
    });
  }

  late final StreamSubscription<T> _sub;
  late final Stream<T> stream;
  final _listeners = <MultiStreamController<T>>[];
  T? _last;
  bool _has = false;

  void dispose() => _sub.cancel();
}
