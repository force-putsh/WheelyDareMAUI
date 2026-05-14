import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/utils/enums.dart';
import '../data/models/challenge.dart';
import '../data/repositories/challenge_repository.dart';
import 'database_provider.dart';

class ChallengesNotifier extends AsyncNotifier<List<Challenge>> {
  late final ChallengeRepository _repo = ref.read(challengeRepositoryProvider);

  @override
  Future<List<Challenge>> build() => _repo.getAll();

  Future<void> add(Challenge challenge) async {
    final id = await _repo.insert(challenge);
    final saved = challenge.copyWith(id: id, isCustom: true);
    state = AsyncData([saved, ...(state.value ?? const [])]);
  }

  Future<void> updateChallenge(Challenge challenge) async {
    await _repo.update(challenge);
    final list = (state.value ?? const <Challenge>[])
        .map((c) => c.id == challenge.id ? challenge : c)
        .toList();
    state = AsyncData(list);
  }

  Future<void> remove(int id) async {
    await _repo.delete(id);
    state = AsyncData(
      (state.value ?? const <Challenge>[]).where((c) => c.id != id).toList(),
    );
  }

  Future<void> reload() async {
    state = const AsyncLoading();
    state = AsyncData(await _repo.getAll());
  }
}

final challengesProvider =
    AsyncNotifierProvider<ChallengesNotifier, List<Challenge>>(
  ChallengesNotifier.new,
);

/// Tirage aléatoire en respectant les filtres (type/difficulté/catégories).
final randomChallengeProvider = FutureProvider.autoDispose
    .family<Challenge?, _PickArgs>((ref, args) async {
  final repo = ref.read(challengeRepositoryProvider);
  return repo.pickRandom(
    type: args.type,
    difficulty: args.difficulty,
    categories: args.categories,
  );
});

class _PickArgs {
  const _PickArgs(this.type, this.difficulty, this.categories);
  final ChallengeType type;
  final ChallengeDifficulty difficulty;
  final Set<ChallengeCategory> categories;

  @override
  bool operator ==(Object other) =>
      other is _PickArgs &&
      other.type == type &&
      other.difficulty == difficulty &&
      other.categories.length == categories.length &&
      other.categories.containsAll(categories);

  @override
  int get hashCode => Object.hash(type, difficulty, Object.hashAll(categories));
}

typedef PickArgs = _PickArgs;
PickArgs pickArgs(
  ChallengeType type,
  ChallengeDifficulty difficulty,
  Set<ChallengeCategory> categories,
) =>
    _PickArgs(type, difficulty, categories);
