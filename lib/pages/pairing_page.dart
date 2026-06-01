import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/connection_provider.dart';
import '../services/api_service.dart';

class PairingPage extends ConsumerStatefulWidget {
  const PairingPage({super.key});

  @override
  ConsumerState<PairingPage> createState() => _PairingPageState();
}

class _PairingPageState extends ConsumerState<PairingPage> {
  final _hostController = TextEditingController();
  final _pinController = TextEditingController();
  final _deviceNameController = TextEditingController(text: 'My Phone');
  String? _currentPin;
  bool _loading = false;

  @override
  void dispose() {
    _hostController.dispose();
    _pinController.dispose();
    _deviceNameController.dispose();
    super.dispose();
  }

  Future<void> _requestPair() async {
    setState(() => _loading = true);
    final api = ApiService(
      baseUrl: 'http://${_hostController.text.trim()}',
      token: '',
    );

    try {
      final result = await api.requestPair(_deviceNameController.text.trim());
      setState(() => _currentPin = result['pin'] as String?);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Connection failed: $e')),
        );
      }
    }
    setState(() => _loading = false);
  }

  Future<void> _verifyPin() async {
    setState(() => _loading = true);
    final api = ApiService(
      baseUrl: 'http://${_hostController.text.trim()}',
      token: '',
    );

    try {
      final result = await api.verifyPin(
        _pinController.text.trim(),
        _deviceNameController.text.trim(),
      );
      final token = result['token'] as String;
      await ref.read(connectionProvider.notifier).saveConnection(
            _hostController.text.trim(),
            token,
          );
      if (mounted) context.go('/sessions');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Verification failed: $e')),
        );
      }
    }
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Connect to Bridge')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: _hostController,
              decoration: const InputDecoration(
                labelText: 'Bridge Address',
                hintText: '100.x.x.x:9527',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.url,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _deviceNameController,
              decoration: const InputDecoration(
                labelText: 'Device Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            if (_currentPin == null)
              ElevatedButton(
                onPressed: _loading ? null : _requestPair,
                child: const Text('Request PIN'),
              )
            else ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'PIN: $_currentPin',
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _pinController,
                decoration: const InputDecoration(
                  labelText: 'Enter PIN',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                maxLength: 4,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loading ? null : _verifyPin,
                child: const Text('Verify & Connect'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
