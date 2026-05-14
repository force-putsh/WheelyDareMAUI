import '../../core/utils/enums.dart';

class Challenge {
  final int? id;
  final ChallengeType type;
  final ChallengeDifficulty difficulty;
  final ChallengeCategory category;
  final String text;
  final bool isCustom;
  final DateTime createdAt;

  const Challenge({
    this.id,
    required this.type,
    required this.difficulty,
    required this.category,
    required this.text,
    this.isCustom = false,
    required this.createdAt,
  });

  Challenge copyWith({
    int? id,
    ChallengeType? type,
    ChallengeDifficulty? difficulty,
    ChallengeCategory? category,
    String? text,
    bool? isCustom,
    DateTime? createdAt,
  }) =>
      Challenge(
        id: id ?? this.id,
        type: type ?? this.type,
        difficulty: difficulty ?? this.difficulty,
        category: category ?? this.category,
        text: text ?? this.text,
        isCustom: isCustom ?? this.isCustom,
        createdAt: createdAt ?? this.createdAt,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'type': type.db,
        'difficulty': difficulty.db,
        'category': category.db,
        'text': text,
        'is_custom': isCustom ? 1 : 0,
        'created_at': createdAt.toIso8601String(),
      };

  factory Challenge.fromMap(Map<String, dynamic> map) => Challenge(
        id: map['id'] as int?,
        type: ChallengeTypeX.from(map['type'] as String),
        difficulty: ChallengeDifficultyX.from(map['difficulty'] as String),
        category: ChallengeCategoryX.from(map['category'] as String),
        text: map['text'] as String,
        isCustom: (map['is_custom'] as int? ?? 0) == 1,
        createdAt: DateTime.parse(map['created_at'] as String),
      );

  Map<String, dynamic> toJson() => {
        'type': type.db,
        'difficulty': difficulty.db,
        'category': category.db,
        'text': text,
      };

  factory Challenge.fromJson(Map<String, dynamic> json) => Challenge(
        type: ChallengeTypeX.from(json['type'] as String),
        difficulty: ChallengeDifficultyX.from(json['difficulty'] as String),
        category: ChallengeCategoryX.from(
          (json['category'] ?? 'soft') as String,
        ),
        text: json['text'] as String,
        isCustom: true,
        createdAt: DateTime.now(),
      );
}
