import 'dart:math';

import '../../core/utils/enums.dart';
import '../database/database_helper.dart';
import '../models/challenge.dart';

class ChallengeRepository {
  ChallengeRepository(this._db);
  final DatabaseHelper _db;
  final Random _random = Random();

  Future<List<Challenge>> getAll({
    ChallengeType? type,
    ChallengeDifficulty? difficulty,
    Set<ChallengeCategory>? categories,
  }) async {
    final db = await _db.database;
    final where = <String>[];
    final args = <Object?>[];
    if (type != null) {
      where.add('type = ?');
      args.add(type.db);
    }
    if (difficulty != null) {
      where.add('difficulty = ?');
      args.add(difficulty.db);
    }
    if (categories != null && categories.isNotEmpty) {
      final placeholders = List.filled(categories.length, '?').join(',');
      where.add('category IN ($placeholders)');
      args.addAll(categories.map((c) => c.db));
    }

    final rows = await db.query(
      'challenges',
      where: where.isEmpty ? null : where.join(' AND '),
      whereArgs: args,
      orderBy: 'created_at DESC',
    );
    return rows.map(Challenge.fromMap).toList();
  }

  Future<Challenge?> pickRandom({
    required ChallengeType type,
    required ChallengeDifficulty difficulty,
    Set<ChallengeCategory>? categories,
  }) async {
    var list = await getAll(
      type: type,
      difficulty: difficulty,
      categories: categories,
    );
    if (list.isEmpty) {
      // Fallback: relâcher la catégorie, puis la difficulté.
      list = await getAll(type: type, difficulty: difficulty);
    }
    if (list.isEmpty) {
      list = await getAll(type: type);
    }
    if (list.isEmpty) return null;
    return list[_random.nextInt(list.length)];
  }

  Future<int> insert(Challenge challenge) async {
    final db = await _db.database;
    return db.insert('challenges', challenge.toMap()..remove('id'));
  }

  Future<int> update(Challenge challenge) async {
    final db = await _db.database;
    return db.update(
      'challenges',
      challenge.toMap(),
      where: 'id = ?',
      whereArgs: [challenge.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await _db.database;
    return db.delete('challenges', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> count() async {
    final db = await _db.database;
    final result = await db.rawQuery('SELECT COUNT(*) AS c FROM challenges');
    if (result.isEmpty) return 0;
    final v = result.first.values.first;
    return v is int ? v : int.tryParse('$v') ?? 0;
  }
}
