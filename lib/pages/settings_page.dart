import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../models/connection.dart';
import '../providers/connection_provider.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final conn = ref.watch(connectionProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          ListTile(
            title: const Text('Bridge Host'),
            subtitle: Text(conn.host ?? 'Not connected'),
          ),
          ListTile(
            title: const Text('Status'),
            subtitle: Text(conn.status.name),
            trailing: Icon(
              conn.status == ConnectionStatus.paired
                  ? Icons.check_circle
                  : Icons.error,
              color:
                  conn.status == ConnectionStatus.paired ? Colors.green : Colors.red,
            ),
          ),
          const Divider(),
          ListTile(
            title: const Text('Disconnect'),
            leading: const Icon(Icons.logout),
            onTap: () {
              ref.read(connectionProvider.notifier).disconnect();
              context.go('/pair');
            },
          ),
        ],
      ),
    );
  }
}
