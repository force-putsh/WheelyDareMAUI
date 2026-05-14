enum ChallengeType { truth, dare }

enum ChallengeDifficulty { easy, medium, hard }

enum ChallengeCategory { soft, party, couple, family }

extension ChallengeTypeX on ChallengeType {
  String get label => this == ChallengeType.truth ? 'Vérité' : 'Action';
  String get db => name;
  static ChallengeType from(String value) =>
      value.toLowerCase() == 'truth' ? ChallengeType.truth : ChallengeType.dare;
}

extension ChallengeDifficultyX on ChallengeDifficulty {
  String get label => switch (this) {
        ChallengeDifficulty.easy => 'Facile',
        ChallengeDifficulty.medium => 'Moyen',
        ChallengeDifficulty.hard => 'Difficile',
      };
  String get db => name;
  static ChallengeDifficulty from(String value) => switch (value.toLowerCase()) {
        'easy' => ChallengeDifficulty.easy,
        'hard' => ChallengeDifficulty.hard,
        _ => ChallengeDifficulty.medium,
      };
}

extension ChallengeCategoryX on ChallengeCategory {
  String get label => switch (this) {
        ChallengeCategory.soft => 'Soft',
        ChallengeCategory.party => 'Soirée',
        ChallengeCategory.couple => 'Couple',
        ChallengeCategory.family => 'Famille',
      };
  /// Caractère typographique discret remplaçant les emojis (registre boudoir).
  String get ornament => switch (this) {
        ChallengeCategory.soft => '◊',
        ChallengeCategory.party => '✦',
        ChallengeCategory.couple => '❦',
        ChallengeCategory.family => '✜',
      };
  String get db => name;
  static ChallengeCategory from(String value) => switch (value.toLowerCase()) {
        'party' => ChallengeCategory.party,
        'couple' => ChallengeCategory.couple,
        'family' => ChallengeCategory.family,
        _ => ChallengeCategory.soft,
      };
}

enum ChallengeOutcome { completed, skipped, refused }

extension ChallengeOutcomeX on ChallengeOutcome {
  String get db => name;
  String get label => switch (this) {
        ChallengeOutcome.completed => 'Réalisé',
        ChallengeOutcome.skipped => 'Passé',
        ChallengeOutcome.refused => 'Refusé',
      };
}
