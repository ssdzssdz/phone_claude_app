import 'dart:async';
import 'dart:convert';
import 'package:uuid/uuid.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../models/message.dart';

class WebSocketService {
  WebSocketChannel? _channel;
  final String baseUrl;
  final String token;
  final _messageController = StreamController<MessageEnvelope>.broadcast();
  final _uuid = const Uuid();

  Stream<MessageEnvelope> get messages => _messageController.stream;

  WebSocketService({required this.baseUrl, required this.token});

  String get wsUrl => baseUrl
      .replaceFirst('http://', 'ws://')
      .replaceFirst('https://', 'wss://');

  Future<void> connect(String sessionId) async {
    disconnect();
    final uri = Uri.parse('$wsUrl/ws?token=$token&session_id=$sessionId');
    _channel = WebSocketChannel.connect(uri);

    _channel!.stream.listen(
      (data) {
        final json = jsonDecode(data as String) as Map<String, dynamic>;
        final envelope = MessageEnvelope.fromJson(json);
        _messageController.add(envelope);
      },
      onDone: () {},
      onError: (error) {},
    );
  }

  void sendMessage(String sessionId, String text) {
    if (_channel == null) return;
    final envelope = {
      'id': _uuid.v4(),
      'type': 'chat',
      'ts': DateTime.now().millisecondsSinceEpoch ~/ 1000,
      'payload': {
        'action': 'send',
        'session_id': sessionId,
        'message': text,
      },
    };
    _channel!.sink.add(jsonEncode(envelope));
  }

  void interruptSession(String sessionId) {
    if (_channel == null) return;
    final envelope = {
      'id': _uuid.v4(),
      'type': 'control',
      'ts': DateTime.now().millisecondsSinceEpoch ~/ 1000,
      'payload': {
        'action': 'interrupt',
        'session_id': sessionId,
      },
    };
    _channel!.sink.add(jsonEncode(envelope));
  }

  void sendPing() {
    if (_channel == null) return;
    final envelope = {
      'id': _uuid.v4(),
      'type': 'system',
      'ts': DateTime.now().millisecondsSinceEpoch ~/ 1000,
      'payload': {'action': 'ping', 'message': 'ping'},
    };
    _channel!.sink.add(jsonEncode(envelope));
  }

  void disconnect() {
    _channel?.sink.close();
    _channel = null;
  }

  void dispose() {
    disconnect();
    _messageController.close();
  }
}
