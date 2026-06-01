import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/session.dart';
import 'connection_provider.dart';

class SessionListNotifier
    extends StateNotifier<AsyncValue<List<SessionInfo>>> {
  final Ref _ref;

  SessionListNotifier(this._ref) : super(const AsyncValue.loading());

  Future<void> loadSessions() async {
    final conn = _ref.read(connectionProvider.notifier);
    if (conn.apiService == null) {
      state = AsyncValue.error('Not connected', StackTrace.current);
      return;
    }

    state = const AsyncValue.loading();
    try {
      final sessions = await conn.apiService!.listSessions();
      state = AsyncValue.data(sessions);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<SessionInfo?> createSession(String name, String workDir) async {
    final conn = _ref.read(connectionProvider.notifier);
    if (conn.apiService == null) return null;

    try {
      final session = await conn.apiService!.createSession(name, workDir);
      await loadSessions();
      return session;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return null;
    }
  }

  Future<void> deleteSession(String id) async {
    final conn = _ref.read(connectionProvider.notifier);
    if (conn.apiService == null) return;

    try {
      await conn.apiService!.deleteSession(id);
      await loadSessions();
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final sessionListProvider = StateNotifierProvider<SessionListNotifier,
    AsyncValue<List<SessionInfo>>>((ref) {
  return SessionListNotifier(ref);
});
