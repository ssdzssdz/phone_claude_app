import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/session.dart';

class ApiService {
  final String baseUrl;
  final String token;

  ApiService({required this.baseUrl, required this.token});

  Map<String, String> get _headers => {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      };

  Future<Map<String, dynamic>> requestPair(String deviceName) async {
    final resp = await http.post(
      Uri.parse('$baseUrl/api/v1/auth/pair'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'device_name': deviceName}),
    );
    return jsonDecode(resp.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> verifyPin(
      String pin, String deviceName) async {
    final resp = await http.post(
      Uri.parse('$baseUrl/api/v1/auth/verify'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'pin': pin, 'device_name': deviceName}),
    );
    return jsonDecode(resp.body) as Map<String, dynamic>;
  }

  Future<List<SessionInfo>> listSessions() async {
    final resp = await http.get(
      Uri.parse('$baseUrl/api/v1/sessions'),
      headers: _headers,
    );
    final data = jsonDecode(resp.body) as Map<String, dynamic>;
    final list = data['sessions'] as List<dynamic>;
    return list
        .map((s) => SessionInfo.fromJson(s as Map<String, dynamic>))
        .toList();
  }

  Future<SessionInfo> createSession(String name, String workDir) async {
    final resp = await http.post(
      Uri.parse('$baseUrl/api/v1/sessions'),
      headers: _headers,
      body: jsonEncode({'name': name, 'work_dir': workDir}),
    );
    final data = jsonDecode(resp.body) as Map<String, dynamic>;
    return SessionInfo(
      id: data['id'] as String,
      name: data['name'] as String,
      workDir: '',
      status: 'running',
      lastActive: 0,
    );
  }

  Future<void> deleteSession(String id) async {
    await http.delete(
      Uri.parse('$baseUrl/api/v1/sessions/$id'),
      headers: _headers,
    );
  }

  Future<List<Map<String, dynamic>>> listFiles(String path) async {
    final resp = await http.post(
      Uri.parse('$baseUrl/api/v1/fs/list'),
      headers: _headers,
      body: jsonEncode({'path': path}),
    );
    final data = jsonDecode(resp.body) as Map<String, dynamic>;
    final entries = data['entries'] as List<dynamic>? ?? [];
    return entries.cast<Map<String, dynamic>>();
  }

  Future<bool> healthCheck() async {
    try {
      final resp = await http.get(Uri.parse('$baseUrl/api/v1/health'));
      return resp.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
}
