import 'dart:async';
import 'package:flutter/material.dart';
import '../services/game_service.dart';
import '../models/player.dart';
import 'game_screen.dart';

class LobbyScreen extends StatefulWidget {
  final String gameCode;
  final String playerId;
  final String playerName;
  final String playerAvatar;
  final bool isHost;
  final String quizTitle;
  final List<Map<String, dynamic>> questions;

  const LobbyScreen({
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
  State<LobbyScreen> createState() => _LobbyScreenState();
}

class _LobbyScreenState extends State<LobbyScreen> {
  Timer? _timer;
  List<Player> _players = [];

  @override
  void initState() {
    super.initState();
    _refreshPlayers();
    _timer = Timer.periodic(const Duration(milliseconds: 500), (timer) {
      _refreshPlayers();
    });
  }

  void _refreshPlayers() {
    final game = GameService.getGame(widget.gameCode);
    if (game != null && mounted) {
      setState(() {
        _players = List.from(game.players);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startGame() {
    GameService.startGame(widget.gameCode);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => GameScreen(
          gameCode: widget.gameCode,
          playerId: widget.playerId,
          playerName: widget.playerName,
          playerAvatar: widget.playerAvatar,
          isHost: widget.isHost,
          quizTitle: widget.quizTitle,
          questions: widget.questions,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
          child: Column(
            children: [
              Flexible(
                flex: 1,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'Game Lobby',
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white24,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            const Text('Game PIN', style: TextStyle(color: Colors.white70, fontSize: 12)),
                            Text(
                              widget.gameCode,
                              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, letterSpacing: 4, color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.quizTitle,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                flex: 3,
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(topLeft: Radius.circular(30), topRight: Radius.circular(30)),
                  ),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Players', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFF6C63FF),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '${_players.length}',
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            int crossAxisCount = constraints.maxWidth > 600 ? 4 : (constraints.maxWidth > 400 ? 3 : 2);
                            return GridView.builder(
                              padding: const EdgeInsets.all(12),
                              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: crossAxisCount,
                                childAspectRatio: 0.9,
                                crossAxisSpacing: 10,
                                mainAxisSpacing: 10,
                              ),
                              itemCount: _players.length,
                              itemBuilder: (context, index) {
                                final player = _players[index];
                                final isCurrentPlayer = player.id == widget.playerId;
                                return Container(
                                  decoration: BoxDecoration(
                                    color: isCurrentPlayer ? const Color(0xFF6C63FF).withOpacity(0.1) : Colors.grey.shade100,
                                    borderRadius: BorderRadius.circular(12),
                                    border: isCurrentPlayer ? Border.all(color: const Color(0xFF6C63FF), width: 2) : null,
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Container(
                                        width: 50,
                                        height: 50,
                                        decoration: BoxDecoration(
                                          color: Colors.grey.shade300,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Center(
                                          child: Text(
                                            _getAvatarIcon(player.avatar),
                                            style: const TextStyle(fontSize: 30),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Flexible(
                                        child: Text(
                                          player.name,
                                          style: TextStyle(
                                            fontWeight: isCurrentPlayer ? FontWeight.bold : FontWeight.normal,
                                            fontSize: 12,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      if (isCurrentPlayer)
                                        const Text('(You)', style: TextStyle(fontSize: 10, color: Color(0xFF6C63FF))),
                                    ],
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ),
                      if (widget.isHost)
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _players.length >= 1 ? _startGame : null,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              child: const Text('Start Game', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getAvatarIcon(String avatarId) {
    const avatars = ['🦊', '🦉', '🐰', '🐘', '🦁', '🐒', '🐼', '🐱'];
    return avatars[int.parse(avatarId) - 1];
  }
}
