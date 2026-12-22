# Farmlink: direct market access for farmers

Smart India Hackathon 2024 · Problem statement **1637**, "Mobile app for direct market access for farmers" · Theme: Agriculture, Food Tech & Rural Development · Team Farmlink (15176)

Farmlink lets a farmer list vegetables with a live photo, get an AI quality grade and a smart price, and sell straight to buyers (retailers, hotels, households) with doorstep pickup and delivery within 24 hours. There is no middleman, only a 2% convenience fee.

Built with **Flutter & Dart** and **Firebase**, as in the proposal. The chatbot and the AI quality check use **Google Gemini** (a free API key is enough).

## Features

Every item from the SIH deck is implemented.

**Farmer app** (Home · Stock · Add Product · Messages · Account)
- Dashboard with the deck's tiles: Listings, View Inventory, Sales Analytics, Incoming Orders, Check estimate Quality (Using AI), Inventory Suggestion, Negotiate product price, Live MSP & Market, Profit calculator
- **Add product** in four steps: select the vegetable, enter the quantity, capture a live photo, choose single vegetable or all in the bunch
- **AI quality check**: Gemini vision grades the photo A/B/C with a score, freshness, defects, shelf life and advice. Without a key, an offline colour-based estimate is used
- **Smart pricing** from the APMC rate, weekly trend, season and quality grade
- **Incoming orders** with ACCEPT / DECLINE, then *picked up → on the way → delivered* (stock is deducted on accept)
- **Sales analytics**: today's revenue vs yesterday, last month, a 7-day chart, most-sold products, sales today, total quantity sold, earnings after the fee, ratings
- **Negotiation**: "Sonu wants 20 kg onions at ₹520 instead of ₹560", accept or decline
- **Inventory suggestions**: restock, sell-fast (shelf life), re-price and in-season crops to add
- **Market prices & MSP**: Pune APMC rates next to the Farmlink direct price, plus MSP for field crops
- **Profit calculator**: the deck's Ramesh (mandi) vs Suresh (Farmlink) comparison with your own numbers

**Buyer app** (Home · Orders · Offers · Messages · Account)
- Browse vegetables with search, crop filters and sorting; see the photo, grade, rating, farmer and village
- Product page with reviews and the farmer's rating; **send an enquiry**, **negotiate the price** or **buy now**
- Checkout with quantity, a delivery slot within 24 hours, **payment modes** (UPI, card, cash on delivery), a bill and the saving vs the local market
- Order tracking timeline, cancellation, and **farmer & vegetable feedback** (stars and a review)
- Accepted offers can be ordered at the agreed price

**Shared**
- **Kisan Mitra chatbot**: Gemini-powered and aware of your own listings and orders, with built-in offline answers as a fallback
- Farmer ↔ buyer chat with quick replies, notifications with a bell badge
- **English, Hindi and Marathi** throughout (the deck's "simple, regional language UI")
- Simplified sign-in: name, mobile, village and role, no paperwork

## Run it

1. Install the Flutter SDK: <https://docs.flutter.dev/get-started/install/windows>
2. In this folder, run the one-time setup:

   ```powershell
   .\setup.ps1
   ```

   It generates the `android/`, `ios/` and `web/` folders around the existing `lib/` code, adds the camera and internet permissions, and runs `flutter pub get`.
3. Start the app:

   ```powershell
   flutter run -d chrome     # quickest, in the browser
   flutter run               # Android phone or emulator
   ```

On first launch, pick a language, then tap **Demo farmer: Suresh Patil** or **Demo buyer: Anshul Mehta**. The demo data includes 3 farmers, 5 buyers, 15 listings, 35 days of sales, pending orders, price offers and a chat.

## Turn on the AI (free Gemini key)

1. Open <https://aistudio.google.com/apikey>, sign in and click **Create API key**.
2. Either paste it in the app under **Account → AI assistant (Gemini key) → Save & test**, or build it in:

   ```powershell
   flutter run --dart-define=GEMINI_API_KEY=your_key_here
   ```

The default model is `gemini-2.5-flash`. To change it, add `--dart-define=GEMINI_MODEL=...`. Without a key, the chatbot gives built-in answers and the quality check gives an offline estimate, so the app always works.

## Connect Firebase (cloud mode)

The app starts in **demo mode**, with all data saved on the device. To connect farmers and buyers on different phones:

1. Create a project at <https://console.firebase.google.com>.
2. Enable **Authentication → Sign-in method → Anonymous**, and create a **Cloud Firestore** database.
3. Paste [`firestore.rules`](firestore.rules) into Firestore → Rules.
4. In this folder:

   ```powershell
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```

   This replaces `lib/firebase_options.dart`. On the next launch the app is in cloud mode (Account shows "Cloud mode") and loads the demo data into an empty database.

## Project structure

```
lib/
  main.dart                 picks Firebase (cloud) or local (demo) storage
  app.dart                  routing: language → sign-in → farmer or buyer app
  core/                     theme (deck colours), translations, formatting, config
  models/models.dart        user, product, order, offer, chat, notification
  data/
    catalog.dart            16 vegetables with APMC rates, trends, seasons; MSP list
    repository.dart         storage interface
    local_repository.dart   demo mode (shared_preferences)
    firestore_repository.dart  cloud mode (Firestore + anonymous auth)
    seed.dart               demo farmers, buyers, listings, orders, offers, chat
  state/
    app_state.dart          signed-in user, language, Gemini key
    marketplace.dart        business rules: orders, stock, offers, chat, notifications
  services/
    gemini_service.dart     Gemini REST client
    chatbot_service.dart    Kisan Mitra prompt + offline answers (EN/HI/MR)
    quality_service.dart    AI quality grading + offline estimate
    pricing_service.dart    smart pricing, profit comparison, sales stats
    suggestion_service.dart inventory suggestions
  screens/  auth/, farmer/, buyer/, common/
  widgets/  header, tiles, bottom bar, images, charts
test/       unit tests for pricing, money and demo data; a widget test
```

Run the tests with `flutter test`.

## Before a real launch

- **Payments** are simulated. Connect Razorpay, PhonePe or another gateway in `checkout_screen.dart`.
- **Market rates** are illustrative. Pull live prices from Agmarknet / data.gov.in into `catalog.dart`.
- **Sign-in** is anonymous plus a profile. Switch to Firebase phone OTP and tighten the Firestore rules per collection.
- **Photos** are stored compressed inside Firestore documents. Move them to Firebase Storage at scale.
- **Voice input** (from the deck's multilingual and voice support) can be added with the `speech_to_text` package.
