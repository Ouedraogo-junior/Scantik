import 'package:go_router/go_router.dart';
import 'package:scantik/features/document/document_screen.dart';
import 'package:scantik/features/home/home_screen.dart';
import 'package:scantik/features/settings/settings_screen.dart';

final appRouter = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsScreen(),
    ),
    GoRoute(
      path: '/document/:id',
      builder: (context, state) => DocumentScreen(
        documentId: int.parse(state.pathParameters['id']!),
      ),
    ),
  ],
);