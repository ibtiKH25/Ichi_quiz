import 'package:flutter/material.dart';
import '../services/game_service.dart';
import '../models/player.dart';
import 'home_screen.dart';

class LeaderboardScreen extends StatefulWidget {
  final String gameCode;
  final String playerId;

  const LeaderboardScreen({Key? key, required this.gameCode, required this.playerId}) : super(key: key);

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  List<Player> _players = [];

  @override
  void initState() {
    super.initState();
    _loadLeaderboard();
  }

  void _loadLeaderboard() {
    final players = GameService.getLeaderboard(widget.gameCode);
    setState(() {
      _players = players;
    });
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
              // Header
              Container(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    const Text(
                      'Game Over!',
                      style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Final Rankings',
                      style: TextStyle(fontSize: 18, color: Colors.white70),
                    ),
                    const SizedBox(height: 20),
                    // Podium pour les top 3
                    if (_players.isNotEmpty)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          // 2nd place
                          if (_players.length > 1)
                            _buildPodiumItem(_players[1], 2, 100),
                          // 1st place
                          _buildPodiumItem(_players[0], 1, 130),
                          // 3rd place
                          if (_players.length > 2)
                            _buildPodiumItem(_players[2], 3, 80),
                        ],
                      ),
                  ],
                ),
              ),
              // Liste des scores
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(topLeft: Radius.circular(30), topRight: Radius.circular(30)),
                  ),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _players.length,
                    itemBuilder: (context, index) {
                      final player = _players[index];
                      final isCurrentPlayer = player.id == widget.playerId;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isCurrentPlayer ? const Color(0xFF6C63FF).withOpacity(0.1) : Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(12),
                          border: isCurrentPlayer ? Border.all(color: const Color(0xFF6C63FF), width: 2) : null,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: _getRankColor(index + 1),
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  '${index + 1}',
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    player.name,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: isCurrentPlayer ? FontWeight.bold : FontWeight.normal,
                                    ),
                                  ),
                                  if (isCurrentPlayer)
                                    const Text('You', style: TextStyle(fontSize: 12, color: Color(0xFF6C63FF))),
                                ],
                              ),
                            ),
                            Text(
                              '${player.score} pts',
                              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF6C63FF)),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
              // Bouton play again
              Padding(
                padding: const EdgeInsets.all(24),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) => const HomeScreen()),
                        (route) => false,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF6C63FF),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Play Again', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPodiumItem(Player player, int rank, double height) {
    return Expanded(
      child: Column(
        children: [
          Container(
            height: height,
            decoration: BoxDecoration(
              color: _getRankColor(rank),
              borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(_getAvatarIcon(player.avatar), style: const TextStyle(fontSize: 40)),
                  const SizedBox(height: 4),
                  Text(
                    player.name,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    '${player.score}',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            rank == 1 ? '🥇' : (rank == 2 ? '🥈' : '🥉'),
            style: const TextStyle(fontSize: 24),
          ),
        ],
      ),
    );
  }

  String _getAvatarIcon(String avatarId) {
    const avatars = ['🦊', '🦉', '🐰', '🐘', '🦁', '🐒', '🐼', '🐱'];
    return avatars[int.parse(avatarId) - 1];
  }

  Color _getRankColor(int rank) {
    switch (rank) {
      case 1: return const Color(0xFFFFD700);
      case 2: return const Color(0xFFC0C0C0);
      case 3: return const Color(0xFFCD7F32);
      default: return Colors.grey;
    }
  }
}
