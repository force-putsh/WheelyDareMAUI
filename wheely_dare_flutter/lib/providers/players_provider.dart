import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/player.dart';
import '../data/repositories/player_repository.dart';
import 'database_provider.dart';

class PlayersNotifier extends AsyncNotifier<List<Player>> {
  late final PlayerRepository _repo = ref.read(playerRepositoryProvider);

  @override
  Future<List<Player>> build() => _repo.getAll();

  Future<void> addPlayer(String name, {String? emoji}) async {
    final current = state.value ?? const <Player>[];
    final newPlayer = await _repo.insert(name, avatarEmoji: emoji);
    state = AsyncData([...current, newPlayer]);
  }

  Future<void> removePlayer(int id) async {
    final current = state.value ?? const <Player>[];
    await _repo.delete(id);
    state = AsyncData(current.where((p) => p.id != id).toList());
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = AsyncData(await _repo.getAll());
  }
}

final playersProvider =
    AsyncNotifierProvider<PlayersNotifier, List<Player>>(PlayersNotifier.new);
