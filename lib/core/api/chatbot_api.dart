import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../constants/prompt_constants.dart';
import '../utils/logger.dart';

final chatbotApiProvider = Provider<ChatbotApi>((ref) => ChatbotApi());

class ChatbotMessage {
  final String role;
  final String content;
  final DateTime timestamp;

  ChatbotMessage({
    required this.role,
    required this.content,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();
}

class ChatbotApi {
  final List<Map<String, String>> _messages = [];

  void _initSystemPrompt() {
    if (_messages.isEmpty || _messages.first['role'] != 'system') {
      _messages.insert(
          0, {'role': 'system', 'content': ChatbotConfig.systemPrompt});
    }
  }

  Future<ChatbotMessage> ask(String question) async {
    _initSystemPrompt();
    _messages.add({'role': 'user', 'content': question});

    try {
      final response = await http
          .post(
            Uri.parse(ChatbotConfig.apiUrl),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer ${ChatbotConfig.apiKey}',
            },
            body: jsonEncode({
              'model': ChatbotConfig.model,
              'messages': _messages,
            }),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final choices = data['choices'] as List;
        if (choices.isEmpty) {
          return ChatbotMessage(
            role: 'assistant',
            content:
                'I received an unexpected response. Please try asking again.',
          );
        }
        final choice = choices.first as Map<String, dynamic>;
        final message = choice['message'] as Map<String, dynamic>;
        final content = message['content'] as String? ?? '';
        _messages.add({'role': 'assistant', 'content': content});
        return ChatbotMessage(role: 'assistant', content: content);
      } else {
        String errorMsg = '';
        try {
          final errorBody =
              jsonDecode(response.body) as Map<String, dynamic>;
          errorMsg = errorBody['error']?['message'] as String? ?? '';
        } catch (_) {}
        AppLogger.e('Chatbot API error ${response.statusCode}: $errorMsg');
        return ChatbotMessage(
          role: 'assistant',
          content:
              'I\'m having trouble processing your request right now. Please try again.',
        );
      }
    } catch (e) {
      AppLogger.e('Chatbot API request failed: $e');
      return ChatbotMessage(
        role: 'assistant',
        content:
            'I\'m having trouble connecting. Please check your internet connection and try again.',
      );
    }
  }

  void reset() {
    _messages.clear();
  }
}
