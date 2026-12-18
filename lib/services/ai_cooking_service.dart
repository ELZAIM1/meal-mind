import 'package:dio/dio.dart';

import '../models/recipe.dart';

class AiTurn {
  const AiTurn({required this.text, required this.fromUser});
  final String text;
  final bool fromUser;
}

class AiCookingService {
  AiCookingService([Dio? dio])
      : _dio = dio ??
            Dio(BaseOptions(
              baseUrl: 'https://generativelanguage.googleapis.com/v1beta',
              connectTimeout: const Duration(seconds: 15),
              receiveTimeout: const Duration(seconds: 25),
            ));

  static const _apiKey = String.fromEnvironment('GEMINI_API_KEY');
  static const _model = 'gemini-3.5-flash-lite';
  final Dio _dio;

  bool get isConfigured => _apiKey.isNotEmpty;

  Future<String> ask(List<AiTurn> conversation, {Recipe? recipe}) async {
    if (!isConfigured)
      throw StateError('Add a Gemini API key to enable the AI kitchen helper.');

    final recipeContext = recipe == null
        ? 'No specific recipe is selected.'
        : 'The user is cooking ${recipe.name}. Category: ${recipe.category}. Cuisine: ${recipe.area}. Ingredients: ${recipe.ingredients.join(', ')}.';
    final response = await _dio.post<Map<String, dynamic>>(
      '/models/$_model:generateContent',
      options: Options(headers: {'x-goog-api-key': _apiKey}),
      data: {
        'systemInstruction': {
          'parts': [
            {
              'text':
                  'You are MealMind, a warm and practical cooking companion. Help with cooking steps, ingredient swaps, serving ideas, and adjusting portions. Keep answers friendly, clear, and concise. Do not claim an ingredient is safe for an allergy; tell users to check labels and avoid ingredients they react to. $recipeContext'
            }
          ],
        },
        'contents': conversation
            .map((turn) => {
                  'role': turn.fromUser ? 'user' : 'model',
                  'parts': [
                    {'text': turn.text}
                  ],
                })
            .toList(),
        'generationConfig': {'temperature': 0.7, 'maxOutputTokens': 500},
      },
    );

    final candidates = response.data?['candidates'] as List<dynamic>? ?? [];
    if (candidates.isEmpty)
      throw const FormatException('The AI did not return a reply.');
    final content = candidates.first as Map<String, dynamic>;
    final message = content['content'] as Map<String, dynamic>?;
    final parts = message?['parts'] as List<dynamic>? ?? [];
    final answer = parts
        .map((part) => (part as Map<String, dynamic>)['text'] as String? ?? '')
        .join()
        .trim();
    if (answer.isEmpty)
      throw const FormatException('The AI returned an empty reply.');
    return answer;
  }
}
