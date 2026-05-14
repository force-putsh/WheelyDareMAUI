import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/utils/enums.dart';

class GameSettings {
  final ChallengeDifficulty difficulty;
  final Set<ChallengeCategory> categories;
  final bool hapticsEnabled;
  final bool soundEnabled;
  final int actionTimerSeconds;

  const GameSettings({
    this.difficulty = ChallengeDifficulty.medium,
    this.categories = const {ChallengeCategory.soft, ChallengeCategory.party},
    this.hapticsEnabled = true,
    this.soundEnabled = true,
    this.actionTimerSeconds = 30,
  });

  GameSettings copyWith({
    ChallengeDifficulty? difficulty,
    Set<ChallengeCategory>? categories,
    bool? hapticsEnabled,
    bool? soundEnabled,
    int? actionTimerSeconds,
  }) =>
      GameSettings(
        difficulty: difficulty ?? this.difficulty,
        categories: categories ?? this.categories,
        hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
        soundEnabled: soundEnabled ?? this.soundEnabled,
        actionTimerSeconds: actionTimerSeconds ?? this.actionTimerSeconds,
      );
}

class SettingsNotifier extends StateNotifier<GameSettings> {
  SettingsNotifier() : super(const GameSettings()) {
    _load();
  }

  static const _kDifficulty = 'settings.difficulty';
  static const _kCategories = 'settings.categories';
  static const _kHaptics = 'settings.haptics';
  static const _kSound = 'settings.sound';
  static const _kTimer = 'settings.timer';

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final diff = prefs.getString(_kDifficulty);
    final cats = prefs.getStringList(_kCategories);
    state = state.copyWith(
      difficulty: diff != null ? ChallengeDifficultyX.from(diff) : null,
      categories: cats != null && cats.isNotEmpty
          ? cats.map(ChallengeCategoryX.from).toSet()
          : null,
      hapticsEnabled: prefs.getBool(_kHaptics),
      soundEnabled: prefs.getBool(_kSound),
      actionTimerSeconds: prefs.getInt(_kTimer),
    );
  }

  Future<void> setDifficulty(ChallengeDifficulty d) async {
    state = state.copyWith(difficulty: d);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kDifficulty, d.db);
  }

  Future<void> toggleCategory(ChallengeCategory c) async {
    final next = {...state.categories};
    if (next.contains(c)) {
      if (next.length > 1) next.remove(c);
    } else {
      next.add(c);
    }
    state = state.copyWith(categories: next);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_kCategories, next.map((e) => e.db).toList());
  }

  Future<void> setHaptics(bool v) async {
    state = state.copyWith(hapticsEnabled: v);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kHaptics, v);
  }

  Future<void> setSound(bool v) async {
    state = state.copyWith(soundEnabled: v);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kSound, v);
  }

  Future<void> setTimer(int seconds) async {
    state = state.copyWith(actionTimerSeconds: seconds);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kTimer, seconds);
  }
}

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, GameSettings>((_) => SettingsNotifier());
