import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/config.dart';

class GeminiException implements Exception {
  GeminiException(this.message);
  final String message;
  @override
  String toString() => message;
}

class GeminiTurn {
  const GeminiTurn(this.fromUser, this.text);
  final bool fromUser;
  final String text;
}

/// Calls Google's Gemini API over REST. The free tier of a key from
/// https://aistudio.google.com/apikey is enough for Farmlink.
class GeminiService {
  GeminiService(this.apiKey, {this.model = AppConfig.geminiModel});

  final String apiKey;
  final String model;

  bool get available => apiKey.isNotEmpty;

  Future<String> generate({
    required String system,
    required List<GeminiTurn> turns,
    String? imageBase64,
    bool json = false,
    double temperature = 0.6,
  }) async {
    if (!available) throw GeminiException('No Gemini API key set');

    final contents = <Map<String, dynamic>>[];
    for (var i = 0; i < turns.length; i++) {
      final t = turns[i];
      final parts = <Map<String, dynamic>>[
        {'text': t.text},
      ];
      final isLast = i == turns.length - 1;
      if (isLast && imageBase64 != null) {
        parts.add({
          'inline_data': {'mime_type': 'image/jpeg', 'data': imageBase64},
        });
      }
      contents.add({'role': t.fromUser ? 'user' : 'model', 'parts': parts});
    }

    final body = {
      'system_instruction': {
        'parts': [
          {'text': system},
        ],
      },
      'contents': contents,
      'generationConfig': {
        'temperature': temperature,
        'maxOutputTokens': 4096,
        if (json) 'responseMimeType': 'application/json',
      },
    };

    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent',
    );
    final http.Response res;
    try {
      res = await http
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'x-goog-api-key': apiKey,
            },
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 40));
    } catch (e) {
      throw GeminiException('Could not reach Gemini: $e');
    }

    if (res.statusCode != 200) {
      var detail = res.body;
      try {
        detail = (jsonDecode(res.body) as Map)['error']['message'] as String;
      } catch (_) {}
      throw GeminiException('Gemini error ${res.statusCode}: $detail');
    }

    final data = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    final candidates = data['candidates'] as List?;
    if (candidates == null || candidates.isEmpty) {
      throw GeminiException('Gemini returned no answer');
    }
    final parts = (candidates.first['content']?['parts'] as List?) ?? const [];
    final text = parts.map((p) => (p as Map)['text'] ?? '').join().trim();
    if (text.isEmpty) throw GeminiException('Gemini returned an empty answer');
    return text;
  }
}
