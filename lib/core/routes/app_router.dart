import 'package:go_router/go_router.dart';

import '../../features/meditation/data/meditation_sessions.dart';
import '../../features/meditation/models/meditation_session.dart';
import '../../features/meditation/screens/home_screen.dart';
import '../../features/meditation/screens/result_screen.dart';
import '../../features/meditation/screens/session_screen.dart';
import '../../features/meditation/screens/session_selection_screen.dart';
import '../../features/meditation/screens/session_history_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/sessions',
      builder: (context, state) => const SessionSelectionScreen(),
    ),
    GoRoute(
      path: '/session',
      builder: (context, state) {
        final selectedSession =
            state.extra as MeditationSession?;

        return SessionScreen(
          session: selectedSession ?? meditationSessions.first,
        );
      },
    ),
    GoRoute(
      path: '/result',
      builder: (context, state) {
        final result = state.extra as SessionResult?;

        return ResultScreen(
          result: result,
        );
      },
    ),
    GoRoute(
      path: '/history',
      builder: (context, state) =>
          const SessionHistoryScreen(),
    ),
  ],
);