import 'package:equatable/equatable.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:ichi_app/models/player.dart';
enum GameStatus {
  waiting,
  starting,
  active,
  question,
  answerReveal,
  betweenQuestions,
  ended,
}

class GameSession extends Equatable {
  final String id;
  final String quizId;
  final String hostId;
  final String pin;
  final GameStatus status;
  final int currentQuestionIndex;
  final DateTime startTime;
  final Map<String, Player> players;
  final Map<String, PlayerAnswer> answers;

  const GameSession({
    required this.id,
    required this.quizId,
    required this.hostId,
    required this.pin,
    required this.status,
    required this.currentQuestionIndex,
    required this.startTime,
    required this.players,
    required this.answers,
  });

  factory GameSession.fromMap(Map<String, dynamic> map, String id) {
    return GameSession(
      id: id,
      quizId: map['quizId'] ?? '',
      hostId: map['hostId'] ?? '',
      pin: map['pin'] ?? '',
      status: GameStatus.values.firstWhere(
            (e) => e.toString() == map['status'],
        orElse: () => GameStatus.waiting,
      ),
      currentQuestionIndex: map['currentQuestionIndex'] ?? 0,
      startTime: (map['startTime'] as dynamic).toDate(),
      players: {},
      answers: {},
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'quizId': quizId,
      'hostId': hostId,
      'pin': pin,
      'status': status.toString(),
      'currentQuestionIndex': currentQuestionIndex,
      'startTime': startTime,
    };
  }

  @override
  List<Object?> get props => [id, pin, status];
}

class PlayerAnswer extends Equatable {
  final String playerId;
  final String answerId;
  final int timestamp;
  final int points;

  const PlayerAnswer({
    required this.playerId,
    required this.answerId,
    required this.timestamp,
    required this.points,
  });

  factory PlayerAnswer.fromMap(Map<String, dynamic> map) {
    return PlayerAnswer(
      playerId: map['playerId'] ?? '',
      answerId: map['answerId'] ?? '',
      timestamp: map['timestamp'] ?? 0,
      points: map['points'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'playerId': playerId,
      'answerId': answerId,
      'timestamp': timestamp,
      'points': points,
    };
  }

  @override
  List<Object?> get props => [playerId, answerId, points];
}