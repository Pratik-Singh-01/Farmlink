import 'dart:convert';

import 'package:farmlink/app.dart';
import 'package:farmlink/data/local_repository.dart';
import 'package:farmlink/data/seed.dart';
import 'package:farmlink/screens/buyer/browse_screen.dart';
import 'package:farmlink/state/app_state.dart';
import 'package:farmlink/widgets/bottom_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Walks through every screen on a phone-sized display. Layout overflows and
/// exceptions fail the test, so this catches problems the analyzer cannot.
Future<AppState> startApp(WidgetTester t, Map<String, Object> prefs) async {
  t.view.physicalSize = const Size(1080, 2340); // 360 x 780 logical, a typical Android phone
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
  SharedPreferences.setMockInitialValues(prefs);
  final repo = await LocalRepository.open();
  final state = AppState(repo: repo);
  await state.init();
  await t.pumpWidget(ChangeNotifierProvider.value(value: state, child: const FarmlinkApp()));
  await t.pumpAndSettle();
  return state;
}

/// Scrolls until [f] can be tapped, then taps it.
Future<void> tapVisible(WidgetTester t, Finder f, {bool settle = true}) async {
  var target = f.hitTestable();
  for (var i = 0; i < 10 && target.evaluate().isEmpty; i++) {
    await t.drag(find.byType(Scrollable).hitTestable().first, const Offset(0, -300));
    await t.pumpAndSettle();
    target = f.hitTestable();
  }
  expect(target, findsWidgets, reason: 'could not find $f');
  await t.tap(target.first);
  if (settle) {
    await t.pumpAndSettle();
  } else {
    // A spinner keeps running behind a dialog, so pump frames instead of waiting for it to stop.
    for (var i = 0; i < 10; i++) {
      await t.pump(const Duration(milliseconds: 200));
    }
  }
}

Future<void> open(WidgetTester t, String text) => tapVisible(t, find.text(text));

/// Scrolls until [text] is on screen.
Future<void> see(WidgetTester t, String text) async {
  for (var i = 0; i < 10 && find.text(text).hitTestable().evaluate().isEmpty; i++) {
    await t.drag(find.byType(Scrollable).hitTestable().first, const Offset(0, -300));
    await t.pumpAndSettle();
  }
  expect(find.text(text).hitTestable(), findsOneWidget);
}

Future<void> tab(WidgetTester t, String label) async {
  await t.tap(find.descendant(of: find.byType(FarmlinkBottomBar), matching: find.text(label)));
  await t.pumpAndSettle();
}

Future<void> back(WidgetTester t) async {
  t.state<NavigatorState>(find.byType(Navigator).first).pop();
  await t.pumpAndSettle();
}

String userPref(dynamic u) => jsonEncode(u.toMap());

void main() {
  testWidgets('farmer: every dashboard screen, accept an order and an offer', (t) async {
    final state = await startApp(t, {'lang': 'en'});
    await open(t, 'Demo farmer: Suresh Patil');
    expect(find.text('Namaste, Suresh 🙏'), findsOneWidget);

    await open(t, 'Listings');
    expect(find.text('Onion').hitTestable(), findsWidgets);
    await back(t);

    await open(t, 'Sales Analytics');
    expect(find.text('REVENUE GENERATED'), findsOneWidget);
    await back(t);

    await open(t, 'Incoming Orders');
    expect(find.text('Accept').hitTestable(), findsWidgets);
    await t.tap(find.text('Accept').hitTestable().first);
    await t.pumpAndSettle();
    expect(find.text('Order accepted. Pickup will be arranged.'), findsOneWidget);
    await t.tap(find.text('Active (3)'));
    await t.pumpAndSettle();
    await tapVisible(t, find.textContaining('Mark as'));
    await back(t);

    await open(t, 'Check estimate Quality');
    expect(find.text('Tap to capture a live photo'), findsOneWidget);
    await back(t);

    await open(t, 'Inventory Suggestion');
    await back(t);

    await open(t, 'Negotiate product price');
    await t.tap(find.text('Accept').hitTestable().first);
    await t.pumpAndSettle();
    await see(t, 'Earlier offers');
    await back(t);

    await open(t, 'Live MSP & Market');
    await t.tap(find.text('MSP'));
    await t.pumpAndSettle();
    expect(find.text('Wheat'), findsOneWidget);
    await back(t);

    await open(t, 'Profit calculator');
    await see(t, 'Extra earning with Farmlink');
    await back(t);

    await tab(t, 'Stock');
    expect(find.text('Total stock').hitTestable(), findsOneWidget);
    await tab(t, 'Add Product');
    expect(find.text('Select the product to be added').hitTestable(), findsOneWidget);
    await tab(t, 'Messages');
    await tapVisible(t, find.text('Anshul Mehta'));
    await t.enterText(find.byType(TextField), 'Pickup confirmed');
    await t.tap(find.byIcon(Icons.send));
    await t.pumpAndSettle();
    expect(find.text('Pickup confirmed'), findsWidgets);
    await back(t);

    await tab(t, 'Account');
    expect(find.text('Demo mode (data on this phone)').hitTestable(), findsOneWidget);

    // Stock went down by the newest pending order (40 kg onion) that was accepted.
    final onion = await state.repo.get('products', 'p_onion_f_suresh');
    expect(onion!['quantityKg'], 135);
  });

  testWidgets('buyer: negotiate, order with cash on delivery, chat, Kisan Mitra', (t) async {
    await startApp(t, {'lang': 'en', 'user': userPref(DemoUsers.buyer)});
    expect(find.text('Namaste, Anshul 👋'), findsOneWidget);

    await t.tap(find.byType(ProductCard).first);
    await t.pumpAndSettle();
    expect(find.text('Reviews'), findsOneWidget);

    await t.tap(find.text('Negotiate'));
    await t.pumpAndSettle();
    await t.tap(find.text('Send offer'));
    await t.pumpAndSettle();
    expect(find.text('Offer sent. You will be notified when the farmer replies.'), findsOneWidget);
    await t.pump(const Duration(seconds: 5)); // let the message slide away from the buttons
    await t.pumpAndSettle();

    await t.tap(find.text('Buy now'));
    await t.pumpAndSettle();
    await tapVisible(t, find.text('Cash on delivery'));
    await tapVisible(t, find.textContaining('Place order •'), settle: false);
    expect(find.text('Order placed!'), findsOneWidget);
    await t.tap(find.text('Track order'));
    await t.pumpAndSettle();
    expect(find.text('Logistics Tracking'), findsOneWidget);
    await back(t); // order detail replaced checkout
    await back(t); // product page

    await tab(t, 'Orders');
    expect(find.text('My Orders').hitTestable(), findsOneWidget);
    await tab(t, 'Offers');
    await tapVisible(t, find.text('Order at ₹500'));
    expect(find.text('Negotiated price: ₹41.7/kg'), findsOneWidget);
    await back(t);

    await tab(t, 'Messages');
    await tapVisible(t, find.text('Kisan Mitra'));
    await t.enterText(find.byType(TextField), 'onion price');
    await t.tap(find.byIcon(Icons.send));
    await t.pumpAndSettle();
    expect(find.textContaining('Pune APMC'), findsOneWidget);
    await back(t);

    await t.tap(find.byIcon(Icons.notifications_none_rounded).hitTestable().first);
    await t.pumpAndSettle();
    expect(find.text('Offer accepted'), findsOneWidget);
    await back(t);
  });

  testWidgets('Hindi farmer and Marathi buyer screens lay out without overflow', (t) async {
    await startApp(t, {'lang': 'hi', 'user': userPref(DemoUsers.farmer)});
    expect(find.text('आने वाले ऑर्डर'), findsOneWidget);
    await open(t, 'बिक्री विश्लेषण');
    await back(t);
    await open(t, 'आने वाले ऑर्डर');
    await back(t);
    await tab(t, 'माल जोड़ें');
    await tab(t, 'खाता');
  });

  testWidgets('Marathi buyer screens lay out without overflow', (t) async {
    await startApp(t, {'lang': 'mr', 'user': userPref(DemoUsers.buyer)});
    expect(find.text('भाजी, शेतकरी किंवा गाव शोधा'), findsOneWidget);
    await t.tap(find.byType(ProductCard).first);
    await t.pumpAndSettle();
    await t.tap(find.text('आता खरेदी करा'));
    await t.pumpAndSettle();
    await back(t);
    await back(t);
    await tab(t, 'ऑर्डर');
    await tab(t, 'ऑफर');
  });
}
