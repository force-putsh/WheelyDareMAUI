import '../../core/utils/enums.dart';

class GameEvent {
  final int? id;
  final int playerId;
  final int challengeId;
  final ChallengeOutcome outcome;
  final DateTime playedAt;

  const GameEvent({
    this.id,
    required this.playerId,
    required this.challengeId,
    required this.outcome,
    required this.playedAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'player_id': playerId,
        'challenge_id': challengeId,
        'outcome': outcome.db,
        'played_at': playedAt.toIso8601String(),
      };

  factory GameEvent.fromMap(Map<String, dynamic> map) => GameEvent(
        id: map['id'] as int?,
        playerId: map['player_id'] as int,
        challengeId: map['challenge_id'] as int,
        outcome: ChallengeOutcome.values.firstWhere(
          (o) => o.db == map['outcome'],
          orElse: () => ChallengeOutcome.completed,
        ),
        playedAt: DateTime.parse(map['played_at'] as String),
      );
}

class PlayerStats {
  final int playerId;
  final String playerName;
  final int totalTurns;
  final int completed;
  final int skipped;
  final int refused;
  final int truthCount;
  final int dareCount;

  const PlayerStats({
    required this.playerId,
    required this.playerName,
    required this.totalTurns,
    required this.completed,
    required this.skipped,
    required this.refused,
    required this.truthCount,
    required this.dareCount,
  });

  double get completionRate => totalTurns == 0 ? 0 : completed / totalTurns;
}
