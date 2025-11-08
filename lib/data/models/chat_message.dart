enum MessageType {
  user,
  bot,
  system;

  static MessageType fromString(String value) {
    switch (value.toLowerCase()) {
      case 'user':
        return MessageType.user;
      case 'bot':
        return MessageType.bot;
      case 'system':
        return MessageType.system;
      default:
        return MessageType.bot;
    }
  }

  String toJson() {
    return name;
  }
}

class ChatMessage {
  final String id;
  final String text;
  final MessageType type;
  final DateTime timestamp;
  final List<String>? suggestedBins;

  ChatMessage({
    required this.id,
    required this.text,
    required this.type,
    DateTime? timestamp,
    this.suggestedBins,
  }) : timestamp = timestamp ?? DateTime.now();

  // Create from JSON
  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] as String,
      text: json['text'] as String,
      type: MessageType.fromString(json['type'] as String),
      timestamp: DateTime.parse(json['timestamp'] as String),
      suggestedBins: (json['suggested_bins'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
    );
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'text': text,
      'type': type.toJson(),
      'timestamp': timestamp.toIso8601String(),
      'suggested_bins': suggestedBins,
    };
  }

  // Create a user message
  factory ChatMessage.user(String text) {
    return ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: text,
      type: MessageType.user,
    );
  }

  // Create a bot message
  factory ChatMessage.bot(String text, {List<String>? suggestedBins}) {
    return ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: text,
      type: MessageType.bot,
      suggestedBins: suggestedBins,
    );
  }

  // Create a system message
  factory ChatMessage.system(String text) {
    return ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: text,
      type: MessageType.system,
    );
  }

  @override
  String toString() {
    return 'ChatMessage(type: $type, text: $text)';
  }
}
