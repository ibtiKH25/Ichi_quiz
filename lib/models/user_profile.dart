class UserProfile {
  final String id;
  final String name;
  final String avatarId;
  final int score;
  final DateTime createdAt;

  UserProfile({
    required this.id,
    required this.name,
    required this.avatarId,
    this.score = 0,
    required this.createdAt,
  });

  factory UserProfile.fromMap(Map<String, dynamic> map, String id) {
    return UserProfile(
      id: id,
      name: map['name'] ?? '',
      avatarId: map['avatarId'] ?? '1',
      score: map['score'] ?? 0,
      createdAt: (map['createdAt'] as dynamic).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'avatarId': avatarId,
      'score': score,
      'createdAt': createdAt,
    };
  }
}
