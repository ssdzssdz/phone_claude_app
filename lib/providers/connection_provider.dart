import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/connection.dart';
import '../services/api_service.dart';
import '../services/ws_service.dart';

class ConnectionNotifier extends StateNotifier<ConnectionState> {
  ConnectionNotifier() : super(const ConnectionState());

  ApiService? apiService;
  WebSocketService? wsService;

  Future<void> loadSavedConnection() async {
    final prefs = await SharedPreferences.getInstance();
    final host = prefs.getString('bridge_host');
    final token = prefs.getString('bridge_token');
    if (host != null && token != null) {
      state = state.copyWith(
        status: ConnectionStatus.paired,
        host: host,
        token: token,
      );
      apiService = ApiService(baseUrl: 'http://$host', token: token);
      wsService = WebSocketService(baseUrl: 'http://$host', token: token);
    }
  }

  Future<void> saveConnection(String host, String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('bridge_host', host);
    await prefs.setString('bridge_token', token);
    state = state.copyWith(
      status: ConnectionStatus.paired,
      host: host,
      token: token,
      error: null,
    );
    apiService = ApiService(baseUrl: 'http://$host', token: token);
    wsService = WebSocketService(baseUrl: 'http://$host', token: token);
  }

  void setConnecting(String host) {
    state = state.copyWith(status: ConnectionStatus.connecting, host: host);
  }

  void setConnected() {
    state = state.copyWith(status: ConnectionStatus.connected);
  }

  void setError(String error) {
    state = state.copyWith(
      status: ConnectionStatus.disconnected,
      error: error,
    );
  }

  void disconnect() {
    wsService?.disconnect();
    state = const ConnectionState(status: ConnectionStatus.disconnected);
  }
}

final connectionProvider =
    StateNotifierProvider<ConnectionNotifier, ConnectionState>((ref) {
  return ConnectionNotifier();
});
