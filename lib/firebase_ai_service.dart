import 'dart:async';
import 'package:firebase_ai/firebase_ai.dart';
import 'ai_service.dart';

class FirebaseAiService implements AiService {
  FirebaseAiService({String model = 'gemini-3.5-flash-lite'})
      : _model = FirebaseAI.googleAI().generativeModel(model: model);

  final GenerativeModel _model;

  @override
  Future<String> ask(String prompt) async {
    final cleaned = prompt.trim();
    if (cleaned.isEmpty) {
      throw AiException('Please enter a question first.');
    }

    try {
      final response = await _model
          .generateContent([Content.text(cleaned)])
          .timeout(const Duration(seconds: 20));

      final text = response.text?.trim() ?? '';
      if (text.isEmpty) {
        throw AiException('No answer was returned. Try asking in another way.');
      }
      return text;
    } on TimeoutException {
      throw AiException('The request timed out after 20 seconds. Try again.');
    } on FirebaseAIException catch (e) {
      final msg = e.message.toLowerCase();
      if (msg.contains('quota') ||
          msg.contains('resource_exhausted') ||
          msg.contains('429')) {
        throw RateLimitException();
      }
      throw AiException(e.message.isNotEmpty ? e.message : 'AI service error.');
    } catch (_) {
      throw AiException('Could not reach the AI service. Please try again.');
    }
  }
}