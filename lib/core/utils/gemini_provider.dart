import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_ai_toolkit/flutter_ai_toolkit.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

/// A bridge between the Google Generative AI SDK and the Flutter AI Toolkit.
class GeminiProvider extends LlmProvider with ChangeNotifier {
  final GenerativeModel _model;
  final List<ChatMessage> _history;
  ChatSession? _chatSession;

  GeminiProvider({
    required GenerativeModel model,
    Iterable<ChatMessage>? history,
  })  : _model = model,
        _history = history?.toList() ?? [] {
    _chatSession = _model.startChat(
      history: _history.map((m) => Content(
        m.origin.isUser ? 'user' : 'model',
        [TextPart(m.text ?? '')],
      )).toList(),
    );
  }

  @override
  Iterable<ChatMessage> get history => _history;

  @override
  set history(Iterable<ChatMessage> history) {
    _history.clear();
    _history.addAll(history);
    _chatSession = _model.startChat(
      history: _history.map((m) => Content(
        m.origin.isUser ? 'user' : 'model',
        [TextPart(m.text ?? '')],
      )).toList(),
    );
    notifyListeners();
  }

  @override
  Stream<String> generateStream(String prompt, {Iterable<Attachment>? attachments}) {
    final content = Content.text(prompt);
    return _model.generateContentStream([content]).map((response) => response.text ?? '');
  }

  @override
  Stream<String> sendMessageStream(String prompt, {Iterable<Attachment>? attachments}) async* {
    final userMessage = ChatMessage.user(prompt, attachments ?? []);
    final llmMessage = ChatMessage.llm();
    
    _history.add(userMessage);
    _history.add(llmMessage);
    notifyListeners();

    final responseStream = _chatSession!.sendMessageStream(Content.text(prompt));

    await for (final chunk in responseStream) {
      final text = chunk.text ?? '';
      llmMessage.append(text);
      yield text;
    }
    
    notifyListeners();
  }
}
