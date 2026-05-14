import 'package:sqflite/sqflite.dart';

import '../database/database_helper.dart';
import '../models/player.dart';

class PlayerRepository {
  PlayerRepository(this._db);
  final DatabaseHelper _db;

  Future<List<Player>> getAll() async {
    final db = await _db.database;
    final rows = await db.query('players', orderBy: 'created_at ASC');
    return rows.map(Player.fromMap).toList();
  }

  Future<Player> insert(String name, {String? avatarEmoji}) async {
    final db = await _db.database;
    final now = DateTime.now();
    try {
      final id = await db.insert(
        'players',
        {
          'name': name.trim(),
          'avatar_emoji': avatarEmoji,
          'is_active': 1,
          'created_at': now.toIso8601String(),
        },
        conflictAlgorithm: ConflictAlgorithm.abort,
      );
      return Player(
        id: id,
        name: name.trim(),
        avatarEmoji: avatarEmoji,
        createdAt: now,
      );
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) {
        throw const DuplicatePlayerException();
      }
      rethrow;
    }
  }

  Future<int> delete(int id) async {
    final db = await _db.database;
    return db.delete('players', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> update(Player player) async {
    final db = await _db.database;
    return db.update(
      'players',
      player.toMap(),
      where: 'id = ?',
      whereArgs: [player.id],
    );
  }
}

class DuplicatePlayerException implements Exception {
  const DuplicatePlayerException();
  @override
  String toString() => 'Ce nom de joueur existe déjà.';
}
