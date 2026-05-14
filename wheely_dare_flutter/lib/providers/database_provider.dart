import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database/database_helper.dart';
import '../data/repositories/challenge_repository.dart';
import '../data/repositories/player_repository.dart';
import '../data/repositories/stats_repository.dart';

final databaseProvider = Provider<DatabaseHelper>((_) => DatabaseHelper.instance);

final playerRepositoryProvider =
    Provider<PlayerRepository>((ref) => PlayerRepository(ref.read(databaseProvider)));

final challengeRepositoryProvider = Provider<ChallengeRepository>(
  (ref) => ChallengeRepository(ref.read(databaseProvider)),
);

final statsRepositoryProvider =
    Provider<StatsRepository>((ref) => StatsRepository(ref.read(databaseProvider)));
