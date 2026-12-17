import 'dart:convert';

import 'package:http/http.dart' as http;

class GroqService {
  GroqService({http.Client? client}) : _client = client ?? http.Client();

  static const String apiKey = String.fromEnvironment('GROQ_API_KEY');
  static const String _model = 'openai/gpt-oss-20b';
  static const int _maxRetries = 3;

  final http.Client _client;

  Future<String> getFortune(String language) async {
    if (apiKey.isEmpty) {
      throw const AIServiceException(
        'Add your Groq key with --dart-define=GROQ_API_KEY=your_key to enable predictions.',
      );
    }

    final prompt =
        'Generate only ONE short, mysterious, and personalized fortune-telling '
        'sentence (maximum 20–25 words). Make it intriguing, emotional, and '
        'specific. No explanations, no titles, no extra text. The sentence must '
        'fit perfectly inside a small circular crystal ball. Write in $language only.';
    final uri = Uri.https('api.groq.com', '/openai/v1/chat/completions');

    try {
      http.Response response;
      for (var attempt = 0; ; attempt++) {
        response = await _client
            .post(
              uri,
              headers: {
                'Content-Type': 'application/json',
                'Authorization': 'Bearer $apiKey',
              },
              body: jsonEncode({
                'model': _model,
                'messages': [
                  {'role': 'user', 'content': prompt},
                ],
                // GPT-OSS counts internal reasoning against this limit too.
                'max_completion_tokens': 1024,
                'reasoning_effort': 'low',
                'include_reasoning': false,
              }),
            )
            .timeout(const Duration(seconds: 30));

        final isTemporaryError =
            response.statusCode == 429 ||
            response.statusCode == 500 ||
            response.statusCode == 502 ||
            response.statusCode == 503 ||
            response.statusCode == 504;
        if (!isTemporaryError) break;
        if (attempt >= _maxRetries) {
          throw AIServiceException(
            'Groq is temporarily busy. Please try again in a little while. (${response.statusCode})',
          );
        }
        await Future<void>.delayed(Duration(seconds: 1 << attempt));
      }

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw AIServiceException(_apiError(response));
      }

      final result = GroqResponse.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
      if (result.text.isEmpty) {
        throw const AIServiceException(
          'Groq returned an empty prediction. Please try again.',
        );
      }
      return result.text;
    } on AIServiceException {
      rethrow;
    } catch (_) {
      throw const AIServiceException(
        'Could not reach Groq. Check your connection and try again.',
      );
    }
  }

  String _apiError(http.Response response) {
    try {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final message = (data['error'] as Map<String, dynamic>?)?['message'];
      if (message is String && message.isNotEmpty) {
        return 'Groq error (${response.statusCode}): $message';
      }
    } catch (_) {
      // Use the HTTP status if Groq returned a non-JSON error body.
    }
    return 'Groq request failed (${response.statusCode}). Please try again.';
  }
}

class GroqResponse {
  const GroqResponse({required this.text});

  final String text;

  factory GroqResponse.fromJson(Map<String, dynamic> json) {
    final choices = json['choices'];
    if (choices is! List || choices.isEmpty) {
      return const GroqResponse(text: '');
    }
    final message = choices.first['message'];
    if (message is! Map<String, dynamic>) {
      return const GroqResponse(text: '');
    }
    final content = message['content'];
    return GroqResponse(text: content is String ? content.trim() : '');
  }
}

class AIServiceException implements Exception {
  const AIServiceException(this.message);

  final String message;

  @override
  String toString() => message;
}
