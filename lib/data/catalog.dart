import '../core/l10n.dart';

/// Vegetables Farmlink supports. Rates are illustrative Pune APMC wholesale
/// prices in ₹/kg for December; a live build would pull them from Agmarknet.
class Crop {
  const Crop({
    required this.key,
    required this.emoji,
    required this.en,
    required this.hi,
    required this.mr,
    required this.mandiRate,
    required this.trend,
    required this.peakMonths,
    required this.shelfDays,
  });

  final String key;
  final String emoji;
  final String en;
  final String hi;
  final String mr;

  /// Typical APMC wholesale rate in ₹/kg.
  final double mandiRate;

  /// Week-on-week price movement in percent (illustrative).
  final double trend;

  /// Months when demand and prices are best for this crop.
  final List<int> peakMonths;

  /// Rough shelf life after harvest, in days.
  final int shelfDays;

  String get name => switch (Lang.current) {
        'hi' => hi,
        'mr' => mr,
        _ => en,
      };

  /// Price a buyer typically pays at retail: what middlemen add on top.
  double get retailRate => mandiRate * 1.6;
}

const crops = <Crop>[
  Crop(
      key: 'onion',
      emoji: '🧅',
      en: 'Onion',
      hi: 'प्याज',
      mr: 'कांदा',
      mandiRate: 25,
      trend: 4,
      peakMonths: [9, 10, 11, 12],
      shelfDays: 60),
  Crop(
      key: 'potato',
      emoji: '🥔',
      en: 'Potato',
      hi: 'आलू',
      mr: 'बटाटा',
      mandiRate: 18,
      trend: -2,
      peakMonths: [12, 1, 2, 3],
      shelfDays: 45),
  Crop(
      key: 'tomato',
      emoji: '🍅',
      en: 'Tomato',
      hi: 'टमाटर',
      mr: 'टोमॅटो',
      mandiRate: 20,
      trend: 9,
      peakMonths: [6, 7, 8, 12],
      shelfDays: 7),
  Crop(
      key: 'spinach',
      emoji: '🥬',
      en: 'Spinach',
      hi: 'पालक',
      mr: 'पालक',
      mandiRate: 30,
      trend: 3,
      peakMonths: [11, 12, 1, 2],
      shelfDays: 3),
  Crop(
      key: 'methi',
      emoji: '🌱',
      en: 'Fenugreek (Methi)',
      hi: 'मेथी',
      mr: 'मेथी',
      mandiRate: 35,
      trend: 5,
      peakMonths: [11, 12, 1, 2],
      shelfDays: 3),
  Crop(
      key: 'coriander',
      emoji: '🌿',
      en: 'Coriander',
      hi: 'धनिया',
      mr: 'कोथिंबीर',
      mandiRate: 40,
      trend: -6,
      peakMonths: [11, 12, 1],
      shelfDays: 3),
  Crop(
      key: 'cauliflower',
      emoji: '🥦',
      en: 'Cauliflower',
      hi: 'फूलगोभी',
      mr: 'फुलकोबी',
      mandiRate: 22,
      trend: -4,
      peakMonths: [11, 12, 1, 2],
      shelfDays: 7),
  Crop(
      key: 'cabbage',
      emoji: '🥬',
      en: 'Cabbage',
      hi: 'पत्तागोभी',
      mr: 'कोबी',
      mandiRate: 14,
      trend: -3,
      peakMonths: [11, 12, 1, 2],
      shelfDays: 14),
  Crop(
      key: 'brinjal',
      emoji: '🍆',
      en: 'Brinjal',
      hi: 'बैंगन',
      mr: 'वांगी',
      mandiRate: 30,
      trend: 2,
      peakMonths: [10, 11, 12, 1],
      shelfDays: 6),
  Crop(
      key: 'okra',
      emoji: '🫛',
      en: 'Okra (Bhindi)',
      hi: 'भिंडी',
      mr: 'भेंडी',
      mandiRate: 40,
      trend: 6,
      peakMonths: [3, 4, 5, 6],
      shelfDays: 4),
  Crop(
      key: 'chilli',
      emoji: '🌶️',
      en: 'Green chilli',
      hi: 'हरी मिर्च',
      mr: 'हिरवी मिरची',
      mandiRate: 45,
      trend: 1,
      peakMonths: [9, 10, 11, 12],
      shelfDays: 7),
  Crop(
      key: 'carrot',
      emoji: '🥕',
      en: 'Carrot',
      hi: 'गाजर',
      mr: 'गाजर',
      mandiRate: 30,
      trend: -5,
      peakMonths: [12, 1, 2],
      shelfDays: 14),
  Crop(
      key: 'peas',
      emoji: '🫛',
      en: 'Green peas',
      hi: 'मटर',
      mr: 'वाटाणा',
      mandiRate: 45,
      trend: -8,
      peakMonths: [12, 1, 2],
      shelfDays: 5),
  Crop(
      key: 'cucumber',
      emoji: '🥒',
      en: 'Cucumber',
      hi: 'खीरा',
      mr: 'काकडी',
      mandiRate: 20,
      trend: 2,
      peakMonths: [3, 4, 5],
      shelfDays: 6),
  Crop(
      key: 'capsicum',
      emoji: '🫑',
      en: 'Capsicum',
      hi: 'शिमला मिर्च',
      mr: 'ढोबळी मिरची',
      mandiRate: 40,
      trend: 3,
      peakMonths: [11, 12, 1],
      shelfDays: 8),
  Crop(
      key: 'garlic',
      emoji: '🧄',
      en: 'Garlic',
      hi: 'लहसुन',
      mr: 'लसूण',
      mandiRate: 110,
      trend: -2,
      peakMonths: [3, 4, 5],
      shelfDays: 90),
];

Crop cropFor(String key) => crops.firstWhere((c) => c.key == key, orElse: () => crops.first);

/// Minimum Support Prices (₹ per quintal). Vegetables have no MSP, so the deck's
/// "Live MSP details" covers the field crops many vegetable farmers also grow.
/// Kharif 2025-26 and Rabi 2026-27 figures; check the official CACP notification.
class MspItem {
  const MspItem(this.en, this.hi, this.mr, this.season, this.perQuintal);
  final String en;
  final String hi;
  final String mr;
  final String season;
  final int perQuintal;

  String get name => switch (Lang.current) {
        'hi' => hi,
        'mr' => mr,
        _ => en,
      };
}

const mspList = <MspItem>[
  MspItem('Paddy (common)', 'धान (सामान्य)', 'भात (सामान्य)', 'Kharif 2025-26', 2369),
  MspItem('Jowar (hybrid)', 'ज्वार (हाइब्रिड)', 'ज्वारी (संकरित)', 'Kharif 2025-26', 3699),
  MspItem('Bajra', 'बाजरा', 'बाजरी', 'Kharif 2025-26', 2775),
  MspItem('Maize', 'मक्का', 'मका', 'Kharif 2025-26', 2400),
  MspItem('Tur (arhar)', 'तुअर (अरहर)', 'तूर', 'Kharif 2025-26', 8000),
  MspItem('Moong', 'मूंग', 'मूग', 'Kharif 2025-26', 8768),
  MspItem('Urad', 'उड़द', 'उडीद', 'Kharif 2025-26', 7800),
  MspItem('Groundnut', 'मूंगफली', 'भुईमूग', 'Kharif 2025-26', 7263),
  MspItem('Soybean', 'सोयाबीन', 'सोयाबीन', 'Kharif 2025-26', 5328),
  MspItem('Cotton (medium staple)', 'कपास (मध्यम रेशा)', 'कापूस (मध्यम धागा)', 'Kharif 2025-26', 7710),
  MspItem('Wheat', 'गेहूं', 'गहू', 'Rabi 2026-27', 2585),
  MspItem('Gram (chana)', 'चना', 'हरभरा', 'Rabi 2026-27', 5875),
];
