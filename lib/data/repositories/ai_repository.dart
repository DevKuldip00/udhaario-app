import 'dart:typed_data';
import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';

class AiRepository {
  final GenerativeModel _model;

  AiRepository()
      : _model = GenerativeModel(
    model: 'gemini-1.5-flash',
    apiKey: const String.fromEnvironment('//not a key'),
  );

  Future<Map<String, dynamic>> parseReceipt(
      Uint8List imageBytes) async {
    try {
      final prompt = '''
You are a receipt parser. Look at this receipt image carefully and extract:
1. The total amount (just the number)
2. The title/name of the place or expense
3. List of items with prices if visible

Respond ONLY in this exact JSON format with no extra text:
{
  "title": "Restaurant or Store Name",
  "total": 250.00,
  "items": [
    {"name": "Item 1", "price": 100.00},
    {"name": "Item 2", "price": 150.00}
  ]
}

If you cannot read the receipt clearly, respond with:
{"title": "Receipt", "total": 0, "items": []}
''';

      final response = await _model.generateContent([
        Content.multi([
          DataPart('image/jpeg', imageBytes),
          TextPart(prompt),
        ])
      ]);

      final text = response.text ?? '{}';
      final clean = text
          .replaceAll('```json', '')
          .replaceAll('```', '')
          .trim();

      return jsonDecode(clean) as Map<String, dynamic>;
    } catch (e) {
      throw Exception('Failed to parse receipt: $e');
    }
  }
}