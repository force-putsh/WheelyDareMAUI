import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/utils/enums.dart';
import '../data/models/challenge.dart';
import '../data/models/player.dart';
import 'database_provider.dart';
import 'players_provider.dart';
import 'settings_provider.dart';

enum GamePhase { idle, spinning, selected, presenting, finished }

class GameState {
  final GamePhase phase;
  final Player? currentPlayer;
  final Challenge? currentChallenge;
  final int round;
  final String? error;

  const GameState({
    this.phase = GamePhase.idle,
    this.currentPlayer,
    this.currentChallenge,
    this.round = 0,
    this.error,
  });

  GameState copyWith({
    GamePhase? phase,
    Player? currentPlayer,
    Challenge? currentChallenge,
    int? round,
    String? error,
    bool clearChallenge = false,
    bool clearPlayer = false,
  }) =>
      GameState(
        phase: phase ?? this.phase,
        currentPlayer: clearPlayer ? null : (currentPlayer ?? this.currentPlayer),
        currentChallenge:
            clearChallenge ? null : (currentChallenge ?? this.currentChallenge),
        round: round ?? this.round,
        error: error,
      );
}

class GameController extends Notifier<GameState> {
  @override
  GameState build() => const GameState();

  void startSpin() {
    state = state.copyWith(
      phase: GamePhase.spinning,
      clearChallenge: true,
      clearPlayer: true,
    );
  }

  void onSpinCompleted(Player selected) {
    state = state.copyWith(
      phase: GamePhase.selected,
      currentPlayer: selected,
      round: state.round + 1,
    );
  }

  Future<void> pickChallenge(ChallengeType type) async {
    final settings = ref.read(settingsProvider);
    final repo = ref.read(challengeRepositoryProvider);
    final challenge = await repo.pickRandom(
      type: type,
      difficulty: settings.difficulty,
      categories: settings.categories,
    );
    if (challenge == null) {
      state = state.copyWith(error: 'Aucun défi disponible pour ces filtres.');
      return;
    }
    state = state.copyWith(
      phase: GamePhase.presenting,
      currentChallenge: challenge,
    );
  }

  Future<void> resolve(ChallengeOutcome outcome) async {
    final player = state.currentPlayer;
    final challenge = state.currentChallenge;
    if (player?.id != null && challenge?.id != null) {
      await ref.read(statsRepositoryProvider).recordEvent(
            playerId: player!.id!,
            challengeId: challenge!.id!,
            outcome: outcome,
          );
    }
    state = state.copyWith(
      phase: GamePhase.finished,
      clearChallenge: true,
    );
  }

  void reset() {
    state = const GameState();
  }
}

final gameControllerProvider =
    NotifierProvider<GameController, GameState>(GameController.new);

/// Sélectionne le joueur à partir de l'angle final de la roue.
///
/// Convention :
///   - Les segments sont dessinés à partir de 0° (3 h) en sens horaire.
///   - L'aiguille est ancrée en haut → elle pointe à 270° (12 h).
///   - Le segment sous l'aiguille est celui dont l'intervalle après rotation
///     contient 270°, ce qui donne i = floor(((270 - rot) mod 360) / segment).
Player playerFromAngle(double angleDegrees, List<Player> players) {
  if (players.isEmpty) {
    throw StateError('No players');
  }
  final segment = 360.0 / players.length;
  final normalized = (270 - angleDegrees) % 360;
  final index = (normalized / segment).floor() % players.length;
  return players[index];
}

final activePlayersProvider = Provider<List<Player>>((ref) {
  final list = ref.watch(playersProvider).value ?? const <Player>[];
  return list.where((p) => p.isActive).toList();
});
