class Player {
  final int? id;
  final String name;
  final String? avatarEmoji;
  final bool isActive;
  final DateTime createdAt;

  const Player({
    this.id,
    required this.name,
    this.avatarEmoji,
    this.isActive = true,
    required this.createdAt,
  });

  Player copyWith({
    int? id,
    String? name,
    String? avatarEmoji,
    bool? isActive,
    DateTime? createdAt,
  }) =>
      Player(
        id: id ?? this.id,
        name: name ?? this.name,
        avatarEmoji: avatarEmoji ?? this.avatarEmoji,
        isActive: isActive ?? this.isActive,
        createdAt: createdAt ?? this.createdAt,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'avatar_emoji': avatarEmoji,
        'is_active': isActive ? 1 : 0,
        'created_at': createdAt.toIso8601String(),
      };

  factory Player.fromMap(Map<String, dynamic> map) => Player(
        id: map['id'] as int?,
        name: map['name'] as String,
        avatarEmoji: map['avatar_emoji'] as String?,
        isActive: (map['is_active'] as int? ?? 1) == 1,
        createdAt: DateTime.parse(map['created_at'] as String),
      );
}
