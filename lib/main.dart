import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app_router.dart';

void main() {
  runApp(const ProviderScope(child: PhoneClaudeApp()));
}

class PhoneClaudeApp extends StatelessWidget {
  const PhoneClaudeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Phone Claude',
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFFD97757),
        brightness: Brightness.dark,
        useMaterial3: true,
      ),
      routerConfig: appRouter,
    );
  }
}
