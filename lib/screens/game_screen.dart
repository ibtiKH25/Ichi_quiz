import 'dart:async';
import 'package:flutter/material.dart';
import '../services/game_service.dart';
import '../models/player.dart';
import 'leaderboard_screen.dart';

class GameScreen extends StatefulWidget {
  final String gameCode;
  final String playerId;
  final String playerName;
  final String playerAvatar;
  final bool isHost;
  final String quizTitle;
  final List<Map<String, dynamic>> questions;

  const GameScreen({
    Key? key,
    required this.gameCode,
    required this.playerId,
    required this.playerName,
    required this.playerAvatar,
    required this.isHost,
    required this.quizTitle,
    required this.questions,
  }) : super(key: key);

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  Timer? _timer;
  int _currentQuestionIndex = -1;
  int _timeLeft = 0;
  bool _hasAnswered = false;
  String? _selectedAnswerId;
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    _refreshGameState();
    _refreshTimer = Timer.periodic(const Duration(milliseconds: 500), (timer) {
      _refreshGameState();
    });
  }

  void _refreshGameState() {
    final game = GameService.getGame(widget.gameCode);
    if (game != null && mounted) {
      if (game.status == GameStatus.ended) {
        _refreshTimer?.cancel();
        _timer?.cancel();
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => LeaderboardScreen(gameCode: widget.gameCode, playerId: widget.playerId),
          ),
        );
      } else if (game.currentQuestionIndex != _currentQuestionIndex && game.currentQuestionIndex >= 0) {
        setState(() {
          _currentQuestionIndex = game.currentQuestionIndex;
          _timeLeft = widget.questions[_currentQuestionIndex]['timeLimit'] ?? 30;
          _hasAnswered = false;
          _selectedAnswerId = null;
          _startTimer();
        });
      }
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeLeft > 0) {
        setState(() {
          _timeLeft--;
        });
      } else {
        timer.cancel();
        if (!_hasAnswered) {
          _submitAnswer(null);
        }
      }
    });
  }

  void _submitAnswer(String? answerId) {
    if (_hasAnswered) return;
    
    setState(() {
      _hasAnswered = true;
      _selectedAnswerId = answerId;
    });
    
    _timer?.cancel();
    
    final question = widget.questions[_currentQuestionIndex];
    final correctAnswer = question['answers'].firstWhere((a) => a['isCorrect'] == true);
    final isCorrect = answerId != null && answerId == correctAnswer['id'];
    
    int points = 0;
    if (isCorrect) {
      final timeBonus = _timeLeft / question['timeLimit'];
      points = (1000 * timeBonus).round();
    }
    
    GameService.submitAnswer(
      widget.gameCode,
      widget.playerId,
      _currentQuestionIndex.toString(),
      answerId ?? '',
      isCorrect,
      points,
      question['timeLimit'] - _timeLeft,
    );
    
    // Afficher feedback
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(isCorrect ? '✓ Correct! +$points pts' : '✗ Wrong answer!'),
        backgroundColor: isCorrect ? Colors.green : Colors.red,
        duration: const Duration(seconds: 1),
      ),
    );
    
    // Si host, passer à la question suivante après un délai
    if (widget.isHost) {
      Future.delayed(const Duration(seconds: 2), () {
        final currentGame = GameService.getGame(widget.gameCode);
        if (currentGame != null && _currentQuestionIndex < widget.questions.length - 1) {
          GameService.nextQuestion(widget.gameCode);
        } else if (currentGame != null && _currentQuestionIndex >= widget.questions.length - 1) {
          GameService.endGame(widget.gameCode);
        }
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _refreshTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_currentQuestionIndex < 0) {
      return Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF6C63FF), Color(0xFF3F3D99)],
            ),
          ),
          child: const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(color: Colors.white),
                SizedBox(height: 20),
                Text('Waiting for host to start...', style: TextStyle(color: Colors.white)),
              ],
            ),
          ),
        ),
      );
    }

    final question = widget.questions[_currentQuestionIndex];
    
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF6C63FF), Color(0xFF3F3D99)],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Column(
                children: [
                  // Header avec timer
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Q${_currentQuestionIndex + 1}/${widget.questions.length}',
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white24,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '${question['timeLimit']} pts',
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        LinearProgressIndicator(
                          value: _timeLeft / question['timeLimit'],
                          backgroundColor: Colors.white24,
                          valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$_timeLeft s',
                          style: const TextStyle(color: Colors.white, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  // Question
                  Expanded(
                    flex: 2,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: SingleChildScrollView(
                          child: Text(
                            question['text'],
                            style: TextStyle(
                              fontSize: constraints.maxWidth > 600 ? 28 : 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Réponses
                  Expanded(
                    flex: 3,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: GridView.builder(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: constraints.maxWidth > 500 ? 2 : 1,
                          childAspectRatio: constraints.maxWidth > 500 ? 2.5 : 3.5,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                        itemCount: question['answers'].length,
                        itemBuilder: (context, index) {
                          final answer = question['answers'][index];
                          final isSelected = _selectedAnswerId == answer['id'];
                          final isCorrect = answer['isCorrect'];
                          
                          Color buttonColor;
                          if (_hasAnswered) {
                            if (isCorrect) {
                              buttonColor = Colors.green;
                            } else if (isSelected && !isCorrect) {
                              buttonColor = Colors.red;
                            } else {
                              buttonColor = Colors.grey;
                            }
                          } else {
                            buttonColor = _getAnswerColor(index);
                          }
                          
                          return ElevatedButton(
                            onPressed: _hasAnswered ? null : () => _submitAnswer(answer['id']),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: buttonColor,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                            child: Text(
                              answer['text'],
                              style: TextStyle(
                                fontSize: constraints.maxWidth > 600 ? 16 : 14,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Color _getAnswerColor(int index) {
    const colors = [Color(0xFFE74C3C), Color(0xFF3498DB), Color(0xFFF1C40F), Color(0xFF2ECC71)];
    return colors[index % colors.length];
  }
}
