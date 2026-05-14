import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  static const _dbName = 'wheely_dare.db';
  static const _dbVersion = 1;

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _open();
    return _db!;
  }

  Future<Database> _open() async {
    if (!kIsWeb &&
        (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    final dir = await getApplicationDocumentsDirectory();
    final path = p.join(dir.path, _dbName);

    return openDatabase(
      path,
      version: _dbVersion,
      onConfigure: (db) async => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE players (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE,
        avatar_emoji TEXT,
        is_active INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE challenges (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        type TEXT NOT NULL CHECK(type IN ('truth','dare')),
        difficulty TEXT NOT NULL CHECK(difficulty IN ('easy','medium','hard')),
        category TEXT NOT NULL DEFAULT 'soft' CHECK(category IN ('soft','party','couple','family')),
        text TEXT NOT NULL,
        is_custom INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute(
      'CREATE INDEX idx_challenges_filter ON challenges(type, difficulty, category)',
    );

    await db.execute('''
      CREATE TABLE game_events (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        player_id INTEGER NOT NULL,
        challenge_id INTEGER NOT NULL,
        outcome TEXT NOT NULL CHECK(outcome IN ('completed','skipped','refused')),
        played_at TEXT NOT NULL,
        FOREIGN KEY(player_id) REFERENCES players(id) ON DELETE CASCADE,
        FOREIGN KEY(challenge_id) REFERENCES challenges(id) ON DELETE CASCADE
      )
    ''');

    await _seedChallenges(db);
  }

  Future<void> _seedChallenges(Database db) async {
    try {
      final raw = await rootBundle.loadString('assets/data/challenges_seed.json');
      final List<dynamic> data = jsonDecode(raw) as List<dynamic>;
      final now = DateTime.now().toIso8601String();
      final batch = db.batch();
      for (final entry in data) {
        final map = entry as Map<String, dynamic>;
        batch.insert('challenges', {
          'type': map['type'],
          'difficulty': map['difficulty'],
          'category': map['category'] ?? 'soft',
          'text': map['text'],
          'is_custom': 0,
          'created_at': now,
        });
      }
      await batch.commit(noResult: true);
    } catch (e) {
      debugPrint('Seed challenges failed: $e');
    }
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }
}
