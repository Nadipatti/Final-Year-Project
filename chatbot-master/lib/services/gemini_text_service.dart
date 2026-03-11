import 'dart:convert';
import 'package:http/http.dart' as http;

class GeminiTextService {
  final String apiKey;

  GeminiTextService(this.apiKey);

  Future<String> analyzeText(String prompt) async {
    if (prompt.trim().isEmpty) {
      throw Exception('Prompt cannot be empty');
    }

    final url = Uri.parse(
      "https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash-latest:generateContent?key=$apiKey",
    );

    final requestBody = {
      'contents': [
        {
          'parts': [
            {'text': prompt},
          ],
        },
      ],
    };

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: json.encode(requestBody),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final text = data['candidates']?[0]?['content']?['parts']?[0]?['text'];
      if (text != null) {
        return text;
      } else {
        throw Exception('Unexpected response format: $data');
      }
    } else {
      throw Exception(
        'Failed to generate response: ${response.statusCode} - ${response.body}',
      );
    }
  }
}
