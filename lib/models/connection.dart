enum ConnectionStatus { disconnected, connecting, connected, paired }

class ConnectionState {
  final ConnectionStatus status;
  final String? host;
  final String? token;
  final String? error;

  const ConnectionState({
    this.status = ConnectionStatus.disconnected,
    this.host,
    this.token,
    this.error,
  });

  ConnectionState copyWith({
    ConnectionStatus? status,
    String? host,
    String? token,
    String? error,
  }) {
    return ConnectionState(
      status: status ?? this.status,
      host: host ?? this.host,
      token: token ?? this.token,
      error: error,
    );
  }
}
