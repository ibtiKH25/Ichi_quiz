import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/auth/auth_cubit.dart';
import '../services/game_service.dart';
import '../models/avatar.dart';
import 'lobby_screen.dart';

class JoinGameScreen extends StatefulWidget {
  const JoinGameScreen({Key? key}) : super(key: key);

  @override
  State<JoinGameScreen> createState() => _JoinGameScreenState();
}

class _JoinGameScreenState extends State<JoinGameScreen> {
  final TextEditingController _pinController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  String _selectedAvatarId = '1';
  bool _isJoining = false;
  List<Avatar> _avatars = [];

  @override
  void initState() {
    super.initState();
    _avatars = Avatar.getAvatars();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Join Game'),
        backgroundColor: const Color(0xFF6C63FF),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 20),
            const Icon(Icons.gamepad, size: 60, color: Color(0xFF6C63FF)),
            const SizedBox(height: 16),
            const Text('Enter Game PIN', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            TextField(
              controller: _pinController,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, letterSpacing: 4),
              keyboardType: TextInputType.number,
              maxLength: 6,
              decoration: InputDecoration(
                hintText: 'XXXXXX',
                hintStyle: const TextStyle(fontSize: 28, letterSpacing: 4),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                counterText: '',
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'Your Name',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                prefixIcon: const Icon(Icons.person, color: Color(0xFF6C63FF)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
            const SizedBox(height: 16),
            const Text('Choose your avatar', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            SizedBox(
              height: 90,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _avatars.length,
                itemBuilder: (context, index) {
                  final avatar = _avatars[index];
                  final isSelected = _selectedAvatarId == avatar.id;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedAvatarId = avatar.id),
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      padding: const EdgeInsets.all(6),
                      width: 70,
                      decoration: BoxDecoration(
                        color: Color(avatar.colorValue).withOpacity(0.2),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected ? const Color(0xFF6C63FF) : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(avatar.imageUrl, style: const TextStyle(fontSize: 36)),
                          Text(avatar.name, style: const TextStyle(fontSize: 10)),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isJoining ? null : _joinGame,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6C63FF),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: _isJoining
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation(Colors.white)))
                    : const Text('Join Game', style: TextStyle(fontSize: 16)),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Future<void> _joinGame() async {
    final pin = _pinController.text.trim();
    final playerName = _nameController.text.trim();

    if (pin.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter a valid 6-digit PIN'), backgroundColor: Colors.red));
      return;
    }
    if (playerName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter your name'), backgroundColor: Colors.red));
      return;
    }

    setState(() => _isJoining = true);

    final game = GameService.joinGame(pin, DateTime.now().millisecondsSinceEpoch.toString(), playerName, _selectedAvatarId);
    
    if (game != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Joined game: ${game.quizTitle}'), backgroundColor: Colors.green));
      
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => LobbyScreen(
              gameCode: pin,
              playerId: DateTime.now().millisecondsSinceEpoch.toString(),
              playerName: playerName,
              playerAvatar: _selectedAvatarId,
              isHost: false,
              quizTitle: game.quizTitle,
              questions: game.questions,
            ),
          ),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Game not found or already started'), backgroundColor: Colors.red));
      setState(() => _isJoining = false);
    }
  }
}
