import 'package:equatable/equatable.dart';

class Quiz extends Equatable {
  final String id;
  final String hostId;
  final String title;
  final String description;
  final List<Question> questions;
  final DateTime createdAt;
  final int plays;
  
  const Quiz({
    required this.id,
    required this.hostId,
    required this.title,
    required this.description,
    required this.questions,
    required this.createdAt,
    this.plays = 0,
  });
  
  factory Quiz.fromMap(Map<String, dynamic> map, String id) {
    return Quiz(
      id: id,
      hostId: map['hostId'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      questions: (map['questions'] as List?)
              ?.map((q) => Question.fromMap(q))
              .toList() ?? [],
      createdAt: (map['createdAt'] as dynamic).toDate(),
      plays: map['plays'] ?? 0,
    );
  }
  
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'questions': questions.map((q) => q.toMap()).toList(),
    };
  }
  
  @override
  List<Object?> get props => [id, title];
}

class Question extends Equatable {
  final String id;
  final String text;
  final List<Answer> answers;
  final int timeLimit;
  final int points;
  
  const Question({
    required this.id,
    required this.text,
    required this.answers,
    this.timeLimit = 30,
    this.points = 1000,
  });
  
  factory Question.fromMap(Map<String, dynamic> map) {
    return Question(
      id: map['id'] ?? '',
      text: map['text'] ?? '',
      answers: (map['answers'] as List?)
              ?.map((a) => Answer.fromMap(a))
              .toList() ?? [],
      timeLimit: map['timeLimit'] ?? 30,
      points: map['points'] ?? 1000,
    );
  }
  
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'text': text,
      'answers': answers.map((a) => a.toMap()).toList(),
      'timeLimit': timeLimit,
      'points': points,
    };
  }
  
  @override
  List<Object?> get props => [id, text];
}

class Answer extends Equatable {
  final String id;
  final String text;
  final bool isCorrect;
  
  const Answer({
    required this.id,
    required this.text,
    this.isCorrect = false,
  });
  
  factory Answer.fromMap(Map<String, dynamic> map) {
    return Answer(
      id: map['id'] ?? '',
      text: map['text'] ?? '',
      isCorrect: map['isCorrect'] ?? false,
    );
  }
  
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'text': text,
      'isCorrect': isCorrect,
    };
  }
  
  @override
  List<Object?> get props => [id, text];
}
