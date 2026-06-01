import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/message.dart';
import 'connection_provider.dart';

class ChatNotifier extends StateNotifier<List<ChatMessage>> {
  final String sessionId;
  final Ref _ref;
  StreamSubscription? _subscription;

  ChatNotifier(this.sessionId, this._ref) : super([]);

  void connectAndListen() {
    final conn = _ref.read(connectionProvider.notifier);
    if (conn.wsService == null) return;

    conn.wsService!.connect(sessionId);

    _subscription?.cancel();
    _subscription = conn.wsService!.messages.listen((envelope) {
      if (envelope.type != 'chat') return;

      final action = envelope.payload['action'] as String?;
      final content = envelope.payload['content'] as String? ?? '';
      final msgSessionId = envelope.payload['session_id'] as String?;
      if (msgSessionId != sessionId) return;

      if (action == 'delta') {
        if (state.isNotEmpty && state.last.isStreaming) {
          final lastMsg = state.last;
          final blocks = List<MessageBlock>.from(lastMsg.blocks);
          if (blocks.isNotEmpty && blocks.last.type == BlockType.markdown) {
            blocks.last = MessageBlock(
              type: blocks.last.type,
              content: blocks.last.content + content,
            );
          } else {
            blocks.add(MessageBlock(
              type: BlockType.markdown,
              content: content,
            ));
          }
          state = [
            ...state.sublist(0, state.length - 1),
            lastMsg.copyWith(blocks: blocks),
          ];
        } else {
          state = [
            ...state,
            ChatMessage(
              id: envelope.id,
              sessionId: sessionId,
              role: 'assistant',
              blocks: [
                MessageBlock(type: BlockType.markdown, content: content)
              ],
              timestamp: envelope.ts,
              isStreaming: true,
            ),
          ];
        }
      } else if (action == 'done') {
        if (state.isNotEmpty && state.last.isStreaming) {
          state = [
            ...state.sublist(0, state.length - 1),
            state.last.copyWith(isStreaming: false),
          ];
        }
      } else if (action == 'error') {
        state = [
          ...state,
          ChatMessage(
            id: envelope.id,
            sessionId: sessionId,
            role: 'system',
            blocks: [MessageBlock(type: BlockType.error, content: content)],
            timestamp: envelope.ts,
          ),
        ];
      }
    });
  }

  void sendMessage(String text) {
    final conn = _ref.read(connectionProvider.notifier);
    if (conn.wsService == null) return;

    state = [
      ...state,
      ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        sessionId: sessionId,
        role: 'user',
        blocks: [
          MessageBlock(type: BlockType.markdown, content: text)
        ],
        timestamp: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      ),
    ];

    conn.wsService!.sendMessage(sessionId, text);
  }

  void interrupt() {
    final conn = _ref.read(connectionProvider.notifier);
    conn.wsService?.interruptSession(sessionId);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}

final chatProviderFamily =
    StateNotifierProvider.family<ChatNotifier, List<ChatMessage>, String>(
  (ref, sessionId) => ChatNotifier(sessionId, ref),
);
