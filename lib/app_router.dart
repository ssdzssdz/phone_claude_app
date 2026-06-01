import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'pages/splash_page.dart';
import 'pages/pairing_page.dart';
import 'pages/session_list_page.dart';
import 'pages/chat_page.dart';
import 'pages/settings_page.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const SplashPage(),
    ),
    GoRoute(
      path: '/pair',
      builder: (context, state) => const PairingPage(),
    ),
    GoRoute(
      path: '/sessions',
      builder: (context, state) => const SessionListPage(),
    ),
    GoRoute(
      path: '/chat/:sessionId',
      builder: (context, state) {
        final sessionId = state.pathParameters['sessionId']!;
        return ChatPage(sessionId: sessionId);
      },
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsPage(),
    ),
  ],
);
