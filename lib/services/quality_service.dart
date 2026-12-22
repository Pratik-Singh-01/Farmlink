import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import '../data/catalog.dart';
import 'gemini_service.dart';

class QualityResult {
  QualityResult({
    required this.grade,
    required this.score,
    required this.freshness,
    required this.defects,
    required this.shelfLifeDays,
    required this.advice,
    required this.fromAI,
    this.cropKey,
    this.isProduce = true,
    this.note,
  });

  final String grade; // A | B | C
  final int score; // 0-100
  final String freshness;
  final List<String> defects;
  final int shelfLifeDays;
  final String advice;
  final bool fromAI;
  final String? cropKey;
  final bool isProduce;
  final String? note;
}

/// The deck's "AI-Powered Quality Check": grade a photo of the produce.
/// With a Gemini key it uses Gemini vision; without one it falls back to a
/// rough colour-based estimate on the device.
class QualityService {
  static String gradeFor(int score) => score >= 75 ? 'A' : (score >= 55 ? 'B' : 'C');

  static Future<QualityResult> analyze(
    Uint8List jpeg, {
    required String apiKey,
    String? cropKey,
    String lang = 'en',
  }) async {
    if (apiKey.isNotEmpty) {
      try {
        return await _withGemini(jpeg, apiKey, cropKey, lang);
      } catch (e) {
        final offline = await _offline(jpeg, cropKey);
        return QualityResult(
          grade: offline.grade,
          score: offline.score,
          freshness: offline.freshness,
          defects: offline.defects,
          shelfLifeDays: offline.shelfLifeDays,
          advice: offline.advice,
          fromAI: false,
          cropKey: cropKey,
          note: 'AI check failed ($e). Showing the offline estimate.',
        );
      }
    }
    return _offline(jpeg, cropKey);
  }

  static Future<QualityResult> _withGemini(
    Uint8List jpeg,
    String apiKey,
    String? cropKey,
    String lang,
  ) async {
    final language = switch (lang) { 'hi' => 'Hindi', 'mr' => 'Marathi', _ => 'English' };
    final keys = crops.map((c) => c.key).join(', ');
    final hint = cropKey == null ? '' : ' The farmer says this is ${cropFor(cropKey).en}.';
    final system = 'You are an agricultural produce quality inspector for Indian vegetable markets. '
        'Grade the vegetables in the photo the way an APMC trader would: A (premium, uniform, fresh, no damage), '
        'B (good, minor blemishes or size variation), C (visible damage, wilting, rot or heavy soil). '
        'Reply only with JSON.';
    final prompt = 'Inspect this photo.$hint Return JSON with keys: '
        '"is_produce" (boolean, false if no vegetable is visible), '
        '"crop" (one of: $keys, or "other"), '
        '"grade" ("A", "B" or "C"), "score" (0-100), '
        '"freshness" (short phrase in $language), '
        '"defects" (array of short phrases in $language, empty if none), '
        '"shelf_life_days" (integer), '
        '"advice" (one or two sentences in $language for the farmer about sorting, storage or pricing).';

    final text = await GeminiService(apiKey).generate(
      system: system,
      turns: [GeminiTurn(true, prompt)],
      imageBase64: base64Encode(jpeg),
      json: true,
      temperature: 0.2,
    );
    final cleaned = text.replaceAll(RegExp(r'^```(json)?|```$', multiLine: true), '').trim();
    final m = jsonDecode(cleaned) as Map<String, dynamic>;
    final int score = ((m['score'] as num?) ?? 60).round().clamp(0, 100).toInt();
    var grade = '${m['grade'] ?? ''}'.toUpperCase();
    if (!['A', 'B', 'C'].contains(grade)) grade = gradeFor(score);
    final crop = '${m['crop'] ?? ''}';
    return QualityResult(
      grade: grade,
      score: score,
      freshness: '${m['freshness'] ?? ''}',
      defects: ((m['defects'] as List?) ?? const []).map((e) => '$e').toList(),
      shelfLifeDays: ((m['shelf_life_days'] as num?) ?? 5).round(),
      advice: '${m['advice'] ?? ''}',
      fromAI: true,
      isProduce: m['is_produce'] != false,
      cropKey: crops.any((c) => c.key == crop) ? crop : cropKey,
    );
  }

  /// Colour statistics: vivid, even colour scores high; dark or brown
  /// patches (bruises, rot, soil) pull the score down. A rough estimate only.
  static Future<QualityResult> _offline(Uint8List jpeg, String? cropKey) async {
    final codec = await ui.instantiateImageCodec(jpeg, targetWidth: 64);
    final frame = await codec.getNextFrame();
    final data = await frame.image.toByteData(format: ui.ImageByteFormat.rawRgba);
    frame.image.dispose();
    if (data == null) throw StateError('Could not read the photo');

    var satSum = 0.0;
    var dark = 0;
    var brown = 0;
    var pixels = 0;
    for (var i = 0; i + 3 < data.lengthInBytes; i += 4) {
      final r = data.getUint8(i) / 255;
      final g = data.getUint8(i + 1) / 255;
      final b = data.getUint8(i + 2) / 255;
      final mx = [r, g, b].reduce((a, c) => a > c ? a : c);
      final mn = [r, g, b].reduce((a, c) => a < c ? a : c);
      final v = mx;
      final s = mx == 0 ? 0.0 : (mx - mn) / mx;
      double h = 0;
      if (mx != mn) {
        if (mx == r) {
          h = 60 * (((g - b) / (mx - mn)) % 6);
        } else if (mx == g) {
          h = 60 * (((b - r) / (mx - mn)) + 2);
        } else {
          h = 60 * (((r - g) / (mx - mn)) + 4);
        }
      }
      pixels++;
      satSum += s;
      if (v < 0.22) dark++;
      if (h >= 15 && h <= 45 && s > 0.35 && v < 0.5) brown++;
    }
    final double vivid = pixels == 0 ? 0 : satSum / pixels;
    final double darkFrac = pixels == 0 ? 0 : dark / pixels;
    final double brownFrac = pixels == 0 ? 0 : brown / pixels;
    final int score = (50 + vivid * 50 - darkFrac * 45 - brownFrac * 60).round().clamp(20, 95).toInt();
    final grade = gradeFor(score);
    final defects = <String>[
      if (brownFrac > 0.08) 'Brown patches (possible bruises or soil)',
      if (darkFrac > 0.2) 'Dark areas (possible rot or poor lighting)',
      if (vivid < 0.25) 'Dull colour (may be ageing)',
    ];
    final shelf = cropKey == null ? 5 : cropFor(cropKey).shelfDays;
    return QualityResult(
      grade: grade,
      score: score,
      freshness: switch (grade) { 'A' => 'Looks fresh', 'B' => 'Fair', _ => 'Needs sorting' },
      defects: defects,
      shelfLifeDays: grade == 'A' ? shelf : (grade == 'B' ? (shelf * 0.7).round() : (shelf * 0.4).round()),
      advice: switch (grade) {
        'A' => 'Keep it in shade and list it at the higher end of the suggested price.',
        'B' => 'Sort out the damaged pieces before listing; sell within a few days.',
        _ => 'Sort carefully and sell quickly at a lower price, or use the "All in the bunch" option.',
      },
      fromAI: false,
      cropKey: cropKey,
      note: 'Offline estimate from photo colours. Add a free Gemini key in Account for a full AI check.',
    );
  }
}
