import 'dart:math';
import '../models/player.dart';

class GameService {
  static final Map<String, GameSession> _games = {};
  
  static String generateGameCode() {
    final random = Random();
    return List.generate(6, (_) => random.nextInt(10)).join();
  }
  
  static GameSession createGame(String quizId, String quizTitle, List<Map<String, dynamic>> questions, String hostId, String hostName, String hostAvatar) {
    final code = generateGameCode();
    final game = GameSession(
      code: code,
      quizId: quizId,
      quizTitle: quizTitle,
      questions: questions,
      hostId: hostId,
      players: [Player(id: hostId, name: hostName, avatar: hostAvatar, score: 0)],
      status: GameStatus.waiting,
    );
    _games[code] = game;
    return game;
  }
  
  static GameSession? joinGame(String code, String playerId, String playerName, String playerAvatar) {
    final game = _games[code];
    if (game != null && game.status == GameStatus.waiting) {
      if (!game.players.any((p) => p.id == playerId)) {
        game.players.add(Player(id: playerId, name: playerName, avatar: playerAvatar, score: 0));
      }
      return game;
    }
    return null;
  }
  
  static GameSession? getGame(String code) {
    return _games[code];
  }
  
  static void startGame(String code) {
    final game = _games[code];
    if (game != null) {
      game.status = GameStatus.active;
      game.currentQuestionIndex = 0;
    }
  }
  
  static void nextQuestion(String code) {
    final game = _games[code];
    if (game != null && game.currentQuestionIndex < game.questions.length - 1) {
      game.currentQuestionIndex++;
    } else if (game != null && game.currentQuestionIndex >= game.questions.length - 1) {
      game.status = GameStatus.ended;
    }
  }
  
  static void submitAnswer(String code, String playerId, String questionId, String answerId, bool isCorrect, int points, int timeSpent) {
    final game = _games[code];
    if (game != null) {
      final player = game.players.firstWhere((p) => p.id == playerId);
      if (isCorrect) {
        player.score += points;
      }
      player.answers.add(Answer(
        questionId: questionId,
        answerId: answerId,
        isCorrect: isCorrect,
        points: isCorrect ? points : 0,
        timeSpent: timeSpent,
      ));
    }
  }
  
  static List<Player> getLeaderboard(String code) {
    final game = _games[code];
    if (game != null) {
      final sorted = List<Player>.from(game.players);
      sorted.sort((a, b) => b.score.compareTo(a.score));
      return sorted;
    }
    return [];
  }
  
  static void endGame(String code) {
    final game = _games[code];
    if (game != null) {
      game.status = GameStatus.ended;
    }
  }
}

enum GameStatus { waiting, active, ended }

class GameSession {
  final String code;
  final String quizId;
  final String quizTitle;
  final List<Map<String, dynamic>> questions;
  final String hostId;
  List<Player> players;
  GameStatus status;
  int currentQuestionIndex;
  DateTime? startTime;
  
  GameSession({
    required this.code,
    required this.quizId,
    required this.quizTitle,
    required this.questions,
    required this.hostId,
    required this.players,
    required this.status,
    this.currentQuestionIndex = -1,
    this.startTime,
  });
}
