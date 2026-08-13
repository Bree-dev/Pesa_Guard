import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_ai_toolkit/flutter_ai_toolkit.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

/// A bridge between Google Generative AI SDK and Flutter AI Toolkit
/// dynamically synchronized with live Pesa Guard user state.
class GeminiProvider extends LlmProvider with ChangeNotifier {
  final GenerativeModel _model;
  final List<ChatMessage> _history;
  ChatSession? _chatSession;

  GeminiProvider({
    required GenerativeModel model,
    Iterable<ChatMessage>? history,
  })  : _model = model,
        _history = history?.toList() ?? [] {
    _initializeChatSession();
  }

  /// Initializes or resets the active chat session from history.
  void _initializeChatSession() {
    _chatSession = _model.startChat(
      history: _history
          .map(
            (m) => Content(
          m.origin.isUser ? 'user' : 'model',
          [TextPart(m.text ?? '')],
        ),
      )
          .toList(),
    );
  }

  @override
  Iterable<ChatMessage> get history => List.unmodifiable(_history);

  @override
  set history(Iterable<ChatMessage> newHistory) {
    _history.clear();
    _history.addAll(newHistory);
    _initializeChatSession();
    notifyListeners();
  }

  @override
  Stream<String> generateStream(
      String prompt, {
        Iterable<Attachment>? attachments,
      }) {
    if (prompt.trim().isEmpty) return const Stream.empty();

    final content = Content.text(prompt.trim());
    return _model
        .generateContentStream([content])
        .map((response) => response.text ?? '')
        .handleError((error) {
      debugPrint("Gemini generateStream Error: $error");
      return "I encountered an issue processing that request. Please try again.";
    });
  }

  @override
  Stream<String> sendMessageStream(
      String prompt, {
        Iterable<Attachment>? attachments,
      }) async* {
    if (prompt.trim().isEmpty) return;

    final trimmedPrompt = prompt.trim();
    final userMessage = ChatMessage.user(trimmedPrompt, attachments ?? []);
    final llmMessage = ChatMessage.llm();

    _history.add(userMessage);
    _history.add(llmMessage);
    notifyListeners();

    try {
      if (_chatSession == null) {
        _initializeChatSession();
      }

      final responseStream = _chatSession!.sendMessageStream(
        Content.text(trimmedPrompt),
      );

      await for (final chunk in responseStream) {
        final text = chunk.text;
        if (text != null && text.isNotEmpty) {
          llmMessage.append(text);
          yield text;
        }
      }
    } catch (e) {
      debugPrint("Gemini sendMessageStream Error: $e");
      const errorMessage =
          "\n[Connection Notice]: I couldn't reach the AI engine. Please verify your internet connection.";
      llmMessage.append(errorMessage);
      yield errorMessage;
    } finally {
      notifyListeners();
    }
  }

  /// Dynamically resets conversation memory locally and in state
  void clearHistory() {
    _history.clear();
    _initializeChatSession();
    notifyListeners();
  }
}