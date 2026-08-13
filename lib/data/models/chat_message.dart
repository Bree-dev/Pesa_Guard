class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  ChatMessage({
    required this.text,
    required this.isUser,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  /// Converts ChatMessage instance into a Map for local storage (Hive/JSON)
  Map<String, dynamic> toMap() {
    return {
      'text': text,
      'isUser': isUser,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  /// Alias for JSON serialization
  Map<String, dynamic> toJson() => toMap();

  /// Restores a ChatMessage instance from local storage safely
  factory ChatMessage.fromMap(Map<dynamic, dynamic> map) {
    return ChatMessage(
      text: (map['text'] as String?) ?? '',
      isUser: (map['isUser'] as bool?) ?? false,
      timestamp: map['timestamp'] != null
          ? DateTime.tryParse(map['timestamp'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  /// Alias for JSON deserialization
  factory ChatMessage.fromJson(Map<dynamic, dynamic> json) =>
      ChatMessage.fromMap(json);
}