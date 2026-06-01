enum BlockType { markdown, code, thinking, toolCall, toolResult, error }

class MessageBlock {
  final BlockType type;
  final String content;
  final Map<String, dynamic>? metadata;

  const MessageBlock({
    required this.type,
    required this.content,
    this.metadata,
  });

  factory MessageBlock.fromJson(Map<String, dynamic> json) {
    return MessageBlock(
      type: BlockType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => BlockType.markdown,
      ),
      content: json['content'] as String? ?? '',
      metadata: json['metadata'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() => {
        'type': type.name,
        'content': content,
        if (metadata != null) 'metadata': metadata,
      };
}

class ChatMessage {
  final String id;
  final String sessionId;
  final String role;
  final List<MessageBlock> blocks;
  final int timestamp;
  final bool isStreaming;

  const ChatMessage({
    required this.id,
    required this.sessionId,
    required this.role,
    this.blocks = const [],
    required this.timestamp,
    this.isStreaming = false,
  });

  ChatMessage copyWith({
    List<MessageBlock>? blocks,
    bool? isStreaming,
  }) {
    return ChatMessage(
      id: id,
      sessionId: sessionId,
      role: role,
      blocks: blocks ?? this.blocks,
      timestamp: timestamp,
      isStreaming: isStreaming ?? this.isStreaming,
    );
  }
}

class MessageEnvelope {
  final String id;
  final String type;
  final int ts;
  final Map<String, dynamic> payload;

  const MessageEnvelope({
    required this.id,
    required this.type,
    required this.ts,
    required this.payload,
  });

  factory MessageEnvelope.fromJson(Map<String, dynamic> json) {
    return MessageEnvelope(
      id: json['id'] as String,
      type: json['type'] as String,
      ts: json['ts'] as int,
      payload: json['payload'] as Map<String, dynamic>,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'ts': ts,
        'payload': payload,
      };
}
