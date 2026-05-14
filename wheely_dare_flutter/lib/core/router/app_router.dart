import 'package:go_router/go_router.dart';

import '../../features/challenges_editor/challenges_editor_page.dart';
import '../../features/difficulty/difficulty_page.dart';
import '../../features/game/game_page.dart';
import '../../features/players/players_page.dart';
import '../../features/splash/splash_page.dart';
import '../../features/stats/stats_page.dart';

class AppRoutes {
  static const splash = '/';
  static const players = '/players';
  static const difficulty = '/difficulty';
  static const game = '/game';
  static const stats = '/stats';
  static const editor = '/editor';
}

final appRouter = GoRouter(
  initialLocation: AppRoutes.splash,
  routes: [
    GoRoute(
      path: AppRoutes.splash,
      builder: (_, __) => const SplashPage(),
    ),
    GoRoute(
      path: AppRoutes.players,
      builder: (_, state) => PlayersPage(
        fromGame: state.uri.queryParameters['from'] == 'game',
      ),
    ),
    GoRoute(
      path: AppRoutes.difficulty,
      builder: (_, __) => const DifficultyPage(),
    ),
    GoRoute(
      path: AppRoutes.game,
      builder: (_, __) => const GamePage(),
    ),
    GoRoute(
      path: AppRoutes.stats,
      builder: (_, __) => const StatsPage(),
    ),
    GoRoute(
      path: AppRoutes.editor,
      builder: (_, __) => const ChallengesEditorPage(),
    ),
  ],
);
