import 'item.dart';

class ChatMessage {
  final String id;
  final String senderName;
  final String text;
  final DateTime timestamp;
  final bool isMe;

  ChatMessage({
    required this.id,
    required this.senderName,
    required this.text,
    required this.timestamp,
    required this.isMe,
  });
}

class ChatRoom {
  final String id;
  final Item item;
  final String opponentName;
  final double opponentMannerTemp;
  final List<ChatMessage> messages;

  ChatRoom({
    required this.id,
    required this.item,
    required this.opponentName,
    required this.opponentMannerTemp,
    required this.messages,
  });

  String get lastMessage {
    if (messages.isEmpty) return '대화 시작하기';
    return messages.last.text;
  }

  DateTime get lastMessageTime {
    if (messages.isEmpty) return DateTime.now();
    return messages.last.timestamp;
  }

  ChatRoom copyWith({
    String? id,
    Item? item,
    String? opponentName,
    double? opponentMannerTemp,
    List<ChatMessage>? messages,
  }) {
    return ChatRoom(
      id: id ?? this.id,
      item: item ?? this.item,
      opponentName: opponentName ?? this.opponentName,
      opponentMannerTemp: opponentMannerTemp ?? this.opponentMannerTemp,
      messages: messages ?? this.messages,
    );
  }
}
