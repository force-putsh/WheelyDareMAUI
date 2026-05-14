import '../../core/utils/enums.dart';
import '../database/database_helper.dart';
import '../models/game_event.dart';

class StatsRepository {
  StatsRepository(this._db);
  final DatabaseHelper _db;

  Future<int> recordEvent({
    required int playerId,
    required int challengeId,
    required ChallengeOutcome outcome,
  }) async {
    final db = await _db.database;
    return db.insert('game_events', {
      'player_id': playerId,
      'challenge_id': challengeId,
      'outcome': outcome.db,
      'played_at': DateTime.now().toIso8601String(),
    });
  }

  Future<List<PlayerStats>> getAllPlayerStats() async {
    final db = await _db.database;
    final rows = await db.rawQuery('''
      SELECT
        p.id AS player_id,
        p.name AS player_name,
        COUNT(e.id) AS total_turns,
        SUM(CASE WHEN e.outcome = 'completed' THEN 1 ELSE 0 END) AS completed,
        SUM(CASE WHEN e.outcome = 'skipped'   THEN 1 ELSE 0 END) AS skipped,
        SUM(CASE WHEN e.outcome = 'refused'   THEN 1 ELSE 0 END) AS refused,
        SUM(CASE WHEN c.type = 'truth' THEN 1 ELSE 0 END) AS truth_count,
        SUM(CASE WHEN c.type = 'dare'  THEN 1 ELSE 0 END) AS dare_count
      FROM players p
      LEFT JOIN game_events e ON e.player_id = p.id
      LEFT JOIN challenges c  ON c.id = e.challenge_id
      GROUP BY p.id, p.name
      ORDER BY total_turns DESC, p.name ASC
    ''');

    return rows
        .map(
          (r) => PlayerStats(
            playerId: r['player_id'] as int,
            playerName: r['player_name'] as String,
            totalTurns: (r['total_turns'] as int?) ?? 0,
            completed: (r['completed'] as int?) ?? 0,
            skipped: (r['skipped'] as int?) ?? 0,
            refused: (r['refused'] as int?) ?? 0,
            truthCount: (r['truth_count'] as int?) ?? 0,
            dareCount: (r['dare_count'] as int?) ?? 0,
          ),
        )
        .toList();
  }

  Future<void> reset() async {
    final db = await _db.database;
    await db.delete('game_events');
  }
}
