import '../core/format.dart';
import '../data/catalog.dart';
import '../models/models.dart';
import 'gemini_service.dart';
import 'pricing_service.dart';

class ChatReply {
  const ChatReply(this.text, {required this.fromAI, this.error});
  final String text;
  final bool fromAI;
  final String? error;
}

/// "Kisan Mitra", Farmlink's assistant. Uses Gemini (free key) when one is
/// set and falls back to built-in answers in English, Hindi and Marathi.
class ChatbotService {
  ChatbotService({required this.apiKey, required this.user, required this.lang});

  final String apiKey;
  final AppUser user;
  final String lang;

  static String _languageName(String code) => switch (code) { 'hi' => 'Hindi', 'mr' => 'Marathi', _ => 'English' };

  String _system(String context) {
    final prices = crops
        .map((c) => '${c.en} (${c.hi}/${c.mr}): APMC ₹${c.mandiRate.toStringAsFixed(0)}/kg, '
            'suggested direct ₹${PricingService.suggest(c.key).best.toStringAsFixed(0)}/kg, '
            'trend ${c.trend >= 0 ? '+' : ''}${c.trend.toStringAsFixed(0)}%')
        .join('\n');
    final role =
        user.isFarmer ? 'a farmer who sells vegetables' : 'a buyer (retailer, hotel or household) who buys vegetables';
    return '''
You are Kisan Mitra, the friendly assistant inside Farmlink, an app that lets farmers around Pune sell vegetables directly to buyers without middlemen.
The person you are talking to is ${user.name} from ${user.area}, $role.
Always reply in ${_languageName(lang)} unless they write in another language, then use theirs. Keep answers short (under 120 words), practical and warm. Use simple words a farmer understands. Use ₹ and kg.

How Farmlink works:
- Farmers list produce with a live photo, quantity and price. The AI quality check grades produce A/B/C. Smart pricing suggests a price from APMC rates, trend and grade.
- Buyers browse, see ratings, send enquiries, negotiate a price (offer), and place orders.
- Payment: UPI, card or cash on delivery through a trusted gateway; online payments are collected in advance so the farmer is paid in full.
- Farmlink charges farmers a 2% convenience fee. Buyers pay a small doorstep delivery fee (₹30 + ₹1/kg, max ₹150). Delivery within 24 hours.
- Orders go: placed → accepted → picked up → on the way → delivered. Farmers accept or decline in Incoming Orders.
- Other screens: Sales Analytics, Inventory, Inventory Suggestions, Market prices and MSP, Profit calculator, Messages, Notifications.

Today's illustrative Pune APMC rates:
$prices

What you know about this user right now:
$context

If asked about things outside farming, selling, buying, prices, weather-related crop care or the app, answer briefly and steer back. Never invent order details you were not given. Prices are illustrative; suggest checking Agmarknet for official rates.''';
  }

  Future<ChatReply> reply(List<GeminiTurn> history, String context) async {
    final last = history.isEmpty ? '' : history.last.text;
    if (apiKey.isNotEmpty) {
      try {
        final text = await GeminiService(apiKey).generate(
          system: _system(context),
          turns: history.length > 16 ? history.sublist(history.length - 16) : history,
        );
        return ChatReply(text, fromAI: true);
      } catch (e) {
        return ChatReply(_offline(last), fromAI: false, error: '$e');
      }
    }
    return ChatReply(_offline(last), fromAI: false);
  }

  // ------------------------------------------------------ offline answers

  static const _intents = <String, List<String>>{
    'greet': ['hello', 'hi ', 'hey', 'namaste', 'नमस्ते', 'नमस्कार', 'राम राम'],
    'msp': ['msp', 'support price', 'समर्थन', 'हमीभाव', 'एमएसपी'],
    'price': ['price', 'rate', 'bhav', 'cost', 'भाव', 'दाम', 'कीमत', 'रेट', 'दर', 'किंमत', 'किमत'],
    'sell': ['sell', 'list', 'add product', 'upload', 'बेच', 'बेचना', 'लिस्ट', 'विक', 'विक्री'],
    'quality': ['quality', 'grade', 'fresh', 'गुणवत्ता', 'ग्रेड', 'दर्जा', 'ताज'],
    'negotiate': ['negotiat', 'offer', 'bargain', 'discount', 'मोलभाव', 'ऑफर', 'सौदा', 'घासाघीस'],
    'fee': ['fee', 'commission', 'charge', 'शुल्क', 'कमीशन', 'फीस', 'कमिशन'],
    'delivery': ['deliver', 'transport', 'pickup', 'pick up', 'truck', 'डिलीवरी', 'ट्रांसपोर्ट', 'वाहतूक', 'पिकअप'],
    'payment': ['pay', 'upi', 'money', 'cash', 'भुगतान', 'पेमेंट', 'पैसे', 'पैसा', 'रक्कम'],
    'order': ['order', 'ऑर्डर', 'मागणी'],
    'profit': ['profit', 'income', 'earn', 'मुनाफा', 'कमाई', 'नफा', 'उत्पन्न'],
    'storage': ['store', 'storage', 'spoil', 'rot', 'भंडार', 'खराब', 'साठव', 'सड'],
  };

  Crop? _findCrop(String text) {
    for (final c in crops) {
      final names = [c.key, c.en.toLowerCase().split(' (').first, c.hi, c.mr];
      if (names.any(text.contains)) return c;
    }
    return null;
  }

  String _offline(String raw) {
    final text = ' ${raw.toLowerCase()} ';
    final crop = _findCrop(text);
    String? intent;
    for (final e in _intents.entries) {
      if (e.value.any(text.contains)) {
        intent = e.key;
        break;
      }
    }
    if (crop != null && (intent == null || intent == 'price' || intent == 'sell')) {
      return _priceAnswer(crop);
    }
    return _answer(intent ?? 'help');
  }

  String _priceAnswer(Crop c) {
    final s = PricingService.suggest(c.key);
    final up = c.trend >= 0;
    final trend = c.trend.abs().toStringAsFixed(0);
    return switch (lang) {
      'hi' =>
        '${c.emoji} ${c.hi}: पुणे APMC भाव लगभग ${rupees(c.mandiRate)}/kg है (इस हफ्ते ${up ? 'बढ़त' : 'गिरावट'} $trend%)। '
            'Farmlink पर सीधे बेचने के लिए सुझाया दाम ${rupees(s.low)}–${rupees(s.high)}/kg है। ग्रेड A माल पर ऊपरी दाम रखें।',
      'mr' =>
        '${c.emoji} ${c.mr}: पुणे APMC दर सुमारे ${rupees(c.mandiRate)}/kg आहे (या आठवड्यात ${up ? 'वाढ' : 'घट'} $trend%)। '
            'Farmlink वर थेट विक्रीसाठी सुचवलेली किंमत ${rupees(s.low)}–${rupees(s.high)}/kg आहे. ग्रेड A मालाला वरची किंमत ठेवा.',
      _ => '${c.emoji} ${c.en}: Pune APMC is around ${rupees(c.mandiRate)}/kg (${up ? 'up' : 'down'} $trend% this week). '
          'For direct sale on Farmlink, a good price is ${rupees(s.low)}–${rupees(s.high)}/kg. Ask for the top of the range for grade A produce.',
    };
  }

  String _answer(String intent) {
    final a = _answers[intent] ?? _answers['help']!;
    return a[lang] ?? a['en']!;
  }

  static const _answers = <String, Map<String, String>>{
    'greet': {
      'en':
          'Namaste! I am Kisan Mitra. Ask me about vegetable prices, listing your produce, orders, payments or delivery.',
      'hi':
          'नमस्ते! मैं किसान मित्र हूँ। सब्ज़ियों के भाव, माल लिस्ट करना, ऑर्डर, भुगतान या डिलीवरी के बारे में पूछिए।',
      'mr': 'नमस्कार! मी किसान मित्र. भाजीपाल्याचे दर, माल लिस्ट करणे, ऑर्डर, पेमेंट किंवा डिलिव्हरीबद्दल विचारा.',
    },
    'msp': {
      'en':
          'Vegetables have no MSP. For field crops, open Market prices → MSP: for example wheat ₹2,585 and tur ₹8,000 per quintal. Check the official CACP notice before selling.',
      'hi':
          'सब्ज़ियों पर MSP नहीं होता। अनाज और दालों के लिए "बाज़ार भाव" → MSP देखें: जैसे गेहूं ₹2,585 और तुअर ₹8,000 प्रति क्विंटल। बेचने से पहले सरकारी सूचना ज़रूर देखें।',
      'mr':
          'भाजीपाल्याला MSP नसतो. धान्य व डाळींसाठी "बाजारभाव" → MSP पहा: उदा. गहू ₹2,585 आणि तूर ₹8,000 प्रति क्विंटल. विक्रीपूर्वी अधिकृत सूचना तपासा.',
    },
    'price': {
      'en':
          'Tell me the vegetable, for example "onion price", and I will give you today\'s APMC rate and a good Farmlink price. All rates are also under Market prices.',
      'hi':
          'सब्ज़ी का नाम बताइए, जैसे "प्याज का भाव", मैं आज का APMC भाव और Farmlink पर सही दाम बताऊँगा। सभी भाव "बाज़ार भाव" में भी हैं।',
      'mr':
          'भाजीचे नाव सांगा, उदा. "कांद्याचा दर", मी आजचा APMC दर आणि Farmlink वरील योग्य किंमत सांगेन. सर्व दर "बाजारभाव" मध्येही आहेत.',
    },
    'sell': {
      'en':
          'To sell: tap + Add Product, pick the vegetable, enter the quantity, take a live photo, run the AI quality check, then use the suggested price and save. Buyers see it right away.',
      'hi':
          'बेचने के लिए: + Add Product दबाएँ, सब्ज़ी चुनें, मात्रा लिखें, लाइव फोटो लें, AI गुणवत्ता जाँच करें, फिर सुझाया दाम चुनकर सेव करें। खरीदारों को तुरंत दिखेगा।',
      'mr':
          'विक्रीसाठी: + Add Product दाबा, भाजी निवडा, प्रमाण लिहा, लाईव्ह फोटो घ्या, AI गुणवत्ता तपासणी करा, सुचवलेली किंमत निवडून सेव्ह करा. खरेदीदारांना लगेच दिसेल.',
    },
    'quality': {
      'en':
          'Use Check estimate Quality on the home screen. Take a clear photo in daylight; the AI gives a grade A, B or C with tips. Grade A can be priced about 10% higher.',
      'hi':
          'होम स्क्रीन पर "गुणवत्ता जाँच" खोलें। दिन की रोशनी में साफ़ फोटो लें; AI ग्रेड A, B या C और सुझाव देगा। ग्रेड A का दाम लगभग 10% ज़्यादा रख सकते हैं।',
      'mr':
          'होम स्क्रीनवरील "गुणवत्ता तपासणी" उघडा. दिवसाच्या उजेडात स्पष्ट फोटो घ्या; AI ग्रेड A, B किंवा C आणि सूचना देईल. ग्रेड A ला सुमारे 10% जास्त किंमत ठेवता येते.',
    },
    'negotiate': {
      'en':
          'Buyers can send a price offer from a product page. Farmers see it under Negotiations and tap Accept or Decline. After acceptance the buyer orders at that price.',
      'hi':
          'खरीदार प्रोडक्ट पेज से दाम का ऑफर भेज सकते हैं। किसान "मोलभाव" में Accept या Decline दबाते हैं। मंज़ूरी के बाद खरीदार उसी दाम पर ऑर्डर करता है।',
      'mr':
          'खरेदीदार प्रॉडक्ट पेजवरून किमतीची ऑफर पाठवू शकतात. शेतकरी "घासाघीस" मध्ये Accept किंवा Decline दाबतात. मंजुरीनंतर खरेदीदार त्याच किमतीत ऑर्डर देतो.',
    },
    'fee': {
      'en':
          'Farmlink takes only a 2% convenience fee from the farmer. No commission agent, no hamali. The buyer pays the doorstep delivery fee.',
      'hi': 'Farmlink किसान से सिर्फ़ 2% सुविधा शुल्क लेता है। न आढ़तिया कमीशन, न हमाली। डिलीवरी शुल्क खरीदार देता है।',
      'mr':
          'Farmlink शेतकऱ्याकडून फक्त 2% सुविधा शुल्क घेते. अडत्याचे कमिशन नाही, हमाली नाही. डिलिव्हरी शुल्क खरेदीदार भरतो.',
    },
    'delivery': {
      'en':
          'Farmlink picks up from your farm and delivers within 24 hours. Delivery costs ₹30 + ₹1 per kg (max ₹150), paid by the buyer. Track every order in its timeline.',
      'hi':
          'Farmlink आपके खेत से माल उठाकर 24 घंटे में पहुँचाता है। डिलीवरी ₹30 + ₹1 प्रति kg (अधिकतम ₹150), खरीदार देता है। हर ऑर्डर की ट्रैकिंग देखें।',
      'mr':
          'Farmlink तुमच्या शेतातून माल उचलून 24 तासांत पोहोचवते. डिलिव्हरी ₹30 + ₹1 प्रति kg (कमाल ₹150), खरेदीदार भरतो. प्रत्येक ऑर्डरचे ट्रॅकिंग पहा.',
    },
    'payment': {
      'en':
          'Buyers pay by UPI, card or cash on delivery through a trusted gateway. Online payments are collected in advance, so the farmer always gets the full amount.',
      'hi':
          'खरीदार UPI, कार्ड या कैश ऑन डिलीवरी से भरोसेमंद गेटवे द्वारा भुगतान करते हैं। ऑनलाइन भुगतान पहले ही ले लिया जाता है, इसलिए किसान को पूरा पैसा मिलता है।',
      'mr':
          'खरेदीदार UPI, कार्ड किंवा कॅश ऑन डिलिव्हरीने विश्वासार्ह गेटवेद्वारे पैसे देतात. ऑनलाइन पेमेंट आधीच घेतले जाते, त्यामुळे शेतकऱ्याला पूर्ण रक्कम मिळते.',
    },
    'order': {
      'en':
          'Farmers: open Incoming Orders to accept or decline, then mark picked up, on the way and delivered. Buyers: open Orders to track and rate.',
      'hi':
          'किसान: "आने वाले ऑर्डर" में Accept या Decline करें, फिर पिकअप, रास्ते में और डिलीवर्ड चिह्नित करें। खरीदार: "ऑर्डर" में ट्रैक और रेटिंग करें।',
      'mr':
          'शेतकरी: "येणाऱ्या ऑर्डर" मध्ये Accept किंवा Decline करा, मग पिकअप, वाटेत आणि डिलिव्हर्ड नोंदवा. खरेदीदार: "ऑर्डर" मध्ये ट्रॅक आणि रेटिंग करा.',
    },
    'profit': {
      'en':
          'Selling direct usually earns 20-35% more than the mandi because there is no commission, hamali or transport cost. Try the Profit calculator to see your own numbers.',
      'hi':
          'सीधे बेचने पर आमतौर पर मंडी से 20-35% ज़्यादा कमाई होती है, क्योंकि कमीशन, हमाली और ढुलाई नहीं लगती। अपने आँकड़े "मुनाफा कैलकुलेटर" में देखें।',
      'mr':
          'थेट विक्रीमुळे सहसा बाजार समितीपेक्षा 20-35% जास्त कमाई होते, कारण कमिशन, हमाली आणि वाहतूक खर्च नसतो. स्वतःचे आकडे "नफा कॅल्क्युलेटर" मध्ये पहा.',
    },
    'storage': {
      'en':
          'Keep leafy vegetables in shade with a wet cloth and sell within 2-3 days. Onions and potatoes keep longer in a dry, airy place. Sort out damaged pieces before listing.',
      'hi':
          'पत्तेदार सब्ज़ियाँ छाँव में गीले कपड़े से ढककर रखें और 2-3 दिन में बेचें। प्याज-आलू सूखी, हवादार जगह पर ज़्यादा दिन टिकते हैं। लिस्ट करने से पहले खराब माल अलग करें।',
      'mr':
          'पालेभाज्या सावलीत ओल्या कापडाखाली ठेवा आणि 2-3 दिवसांत विका. कांदा-बटाटा कोरड्या, हवेशीर जागी जास्त टिकतात. लिस्ट करण्यापूर्वी खराब माल वेगळा करा.',
    },
    'help': {
      'en':
          'I can help with prices ("tomato price"), selling, quality check, offers, fees, delivery, payments and orders. What would you like to know?',
      'hi':
          'मैं भाव ("टमाटर का भाव"), बेचना, गुणवत्ता जाँच, ऑफर, शुल्क, डिलीवरी, भुगतान और ऑर्डर में मदद कर सकता हूँ। आप क्या जानना चाहते हैं?',
      'mr':
          'मी दर ("टोमॅटोचा दर"), विक्री, गुणवत्ता तपासणी, ऑफर, शुल्क, डिलिव्हरी, पेमेंट आणि ऑर्डरमध्ये मदत करू शकतो. तुम्हाला काय जाणून घ्यायचे आहे?',
    },
  };
}
