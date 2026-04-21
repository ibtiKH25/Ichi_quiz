class Avatar {
  final String id;
  final String name;
  final String imageUrl;
  final int colorValue;

  const Avatar({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.colorValue,
  });

  static List<Avatar> getAvatars() {
    return const [
      Avatar(id: '1', name: 'Smart Fox', imageUrl: '🦊', colorValue: 0xFFFF9800),
      Avatar(id: '2', name: 'Clever Owl', imageUrl: '🦉', colorValue: 0xFF795548),
      Avatar(id: '3', name: 'Fast Rabbit', imageUrl: '🐰', colorValue: 0xFFE91E63),
      Avatar(id: '4', name: 'Wise Elephant', imageUrl: '🐘', colorValue: 0xFF607D8B),
      Avatar(id: '5', name: 'Brave Lion', imageUrl: '🦁', colorValue: 0xFFFFC107),
      Avatar(id: '6', name: 'Playful Monkey', imageUrl: '🐒', colorValue: 0xFF8D6E63),
      Avatar(id: '7', name: 'Gentle Panda', imageUrl: '🐼', colorValue: 0xFF9E9E9E),
      Avatar(id: '8', name: 'Mysterious Cat', imageUrl: '🐱', colorValue: 0xFF9C27B0),
    ];
  }
}
