class Player {
  final String id;
  final String name;
  final String avatar;
  int score;
  List<Answer> answers;

  Player({
    required this.id,
    required this.name,
    required this.avatar,
    this.score = 0,
    this.answers = const [],
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'avatar': avatar,
    'score': score,
    'answers': answers.map((a) => a.toJson()).toList(),
  };

  factory Player.fromJson(Map<String, dynamic> json) => Player(
    id: json['id'],
    name: json['name'],
    avatar: json['avatar'],
    score: json['score'],
    answers: (json['answers'] as List).map((a) => Answer.fromJson(a)).toList(),
  );
}

class Answer {
  final String questionId;
  final String answerId;
  final bool isCorrect;
  final int points;
  final int timeSpent;

  Answer({
    required this.questionId,
    required this.answerId,
    required this.isCorrect,
    required this.points,
    required this.timeSpent,
  });

  Map<String, dynamic> toJson() => {
    'questionId': questionId,
    'answerId': answerId,
    'isCorrect': isCorrect,
    'points': points,
    'timeSpent': timeSpent,
  };

  factory Answer.fromJson(Map<String, dynamic> json) => Answer(
    questionId: json['questionId'],
    answerId: json['answerId'],
    isCorrect: json['isCorrect'],
    points: json['points'],
    timeSpent: json['timeSpent'],
  );
}
