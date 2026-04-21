import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/auth/auth_cubit.dart';
import '../services/game_service.dart';
import 'lobby_screen.dart';

class CreateQuizScreen extends StatefulWidget {
  const CreateQuizScreen({Key? key}) : super(key: key);

  @override
  State<CreateQuizScreen> createState() => _CreateQuizScreenState();
}

class _CreateQuizScreenState extends State<CreateQuizScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  List<Map<String, dynamic>> _questions = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Quiz'),
        backgroundColor: const Color(0xFF6C63FF),
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _titleController,
                    decoration: InputDecoration(
                      labelText: 'Quiz Title',
                      prefixIcon: const Icon(Icons.title, color: Color(0xFF6C63FF)),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _descController,
                    decoration: InputDecoration(
                      labelText: 'Description',
                      prefixIcon: const Icon(Icons.description, color: Color(0xFF6C63FF)),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Questions',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  ..._questions.asMap().entries.map((entry) {
                    int index = entry.key;
                    var q = entry.value;
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: const Color(0xFF6C63FF),
                          child: Text('${index + 1}', style: const TextStyle(color: Colors.white)),
                        ),
                        title: Text(q['text'], maxLines: 1, overflow: TextOverflow.ellipsis),
                        subtitle: Text('${q['answers'].length} answers • ${q['timeLimit'] ?? 30}s'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () => _editQuestion(index),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => setState(() => _questions.removeAt(index)),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                  if (_questions.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(40),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          Icon(Icons.question_mark, size: 64, color: Colors.grey.shade400),
                          const SizedBox(height: 16),
                          Text('No questions yet', style: TextStyle(color: Colors.grey.shade600)),
                          const SizedBox(height: 8),
                          Text('Tap + to add questions', style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.2), blurRadius: 10)],
            ),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _addQuestion,
                    icon: const Icon(Icons.add),
                    label: const Text('Add Question'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6C63FF),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _startGame,
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('Start Game'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _addQuestion() {
    showDialog(
      context: context,
      builder: (context) => _QuestionDialog(
        onSave: (question) => setState(() => _questions.add(question)),
      ),
    );
  }

  void _editQuestion(int index) {
    showDialog(
      context: context,
      builder: (context) => _QuestionDialog(
        initialQuestion: _questions[index],
        onSave: (question) => setState(() => _questions[index] = question),
      ),
    );
  }

  void _startGame() {
    if (_titleController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter a quiz title')));
      return;
    }
    if (_questions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please add at least one question')));
      return;
    }

    final authState = context.read<AuthCubit>().state;
    if (authState is AuthAuthenticated) {
      final game = GameService.createGame(
        DateTime.now().millisecondsSinceEpoch.toString(),
        _titleController.text,
        _questions,
        authState.userId,
        'Host',
        '1',
      );
      
      _showGameCodeDialog(game.code);
    }
  }

  void _showGameCodeDialog(String gameCode) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Game Created!',
          style: TextStyle(fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Share this code with your friends:',
              style: TextStyle(fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF6C63FF).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF6C63FF), width: 2),
              ),
              child: Text(
                gameCode,
                style: const TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 8,
                  color: Color(0xFF6C63FF),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'The code will expire in 5 minutes',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => LobbyScreen(
                    gameCode: gameCode,
                    playerId: 'host_${DateTime.now().millisecondsSinceEpoch}',
                    playerName: 'Host',
                    playerAvatar: '1',
                    isHost: true,
                    quizTitle: _titleController.text,
                    questions: _questions,
                  ),
                ),
              );
            },
            child: const Text('Enter Lobby'),
          ),
        ],
      ),
    );
  }
}

class _QuestionDialog extends StatefulWidget {
  final Map<String, dynamic>? initialQuestion;
  final Function(Map<String, dynamic>) onSave;

  const _QuestionDialog({this.initialQuestion, required this.onSave});

  @override
  State<_QuestionDialog> createState() => _QuestionDialogState();
}

class _QuestionDialogState extends State<_QuestionDialog> {
  late TextEditingController _questionController;
  late List<Map<String, dynamic>> _answers;
  late int _timeLimit;
  int? _correctIndex;

  @override
  void initState() {
    super.initState();
    if (widget.initialQuestion != null) {
      _questionController = TextEditingController(text: widget.initialQuestion!['text']);
      _answers = List.from(widget.initialQuestion!['answers']);
      _timeLimit = widget.initialQuestion!['timeLimit'] ?? 30;
      _correctIndex = _answers.indexWhere((a) => a['isCorrect'] == true);
    } else {
      _questionController = TextEditingController();
      _answers = [
        {'text': '', 'isCorrect': true},
        {'text': '', 'isCorrect': false},
        {'text': '', 'isCorrect': false},
        {'text': '', 'isCorrect': false},
      ];
      _timeLimit = 30;
      _correctIndex = 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        padding: const EdgeInsets.all(20),
        width: MediaQuery.of(context).size.width * 0.9,
        constraints: const BoxConstraints(maxWidth: 500),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Question', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              TextField(
                controller: _questionController,
                decoration: const InputDecoration(labelText: 'Question text', border: OutlineInputBorder()),
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                value: _timeLimit,
                decoration: const InputDecoration(labelText: 'Time Limit', border: OutlineInputBorder()),
                items: [10, 15, 20, 30, 45, 60].map((time) {
                  return DropdownMenuItem(value: time, child: Text('$time seconds'));
                }).toList(),
                onChanged: (value) => setState(() => _timeLimit = value!),
              ),
              const SizedBox(height: 20),
              const Text('Answers', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              ..._answers.asMap().entries.map((entry) {
                int idx = entry.key;
                var a = entry.value;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(color: _getColor(idx), shape: BoxShape.circle),
                        child: Center(child: Text(String.fromCharCode(65 + idx), style: const TextStyle(color: Colors.white))),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          onChanged: (value) => setState(() => _answers[idx]['text'] = value),
                          decoration: InputDecoration(hintText: 'Answer ${idx + 1}', border: const OutlineInputBorder()),
                        ),
                      ),
                      IconButton(
                        icon: Icon(_correctIndex == idx ? Icons.check_circle : Icons.radio_button_unchecked, color: Colors.green),
                        onPressed: () {
                          setState(() {
                            _correctIndex = idx;
                            for (int i = 0; i < _answers.length; i++) {
                              _answers[i]['isCorrect'] = (i == idx);
                            }
                          });
                        },
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: () {
                      if (_questionController.text.isNotEmpty && _answers.every((a) => a['text'].isNotEmpty) && _correctIndex != null) {
                        widget.onSave({
                          'text': _questionController.text,
                          'answers': _answers,
                          'timeLimit': _timeLimit,
                        });
                        Navigator.pop(context);
                      }
                    },
                    child: const Text('Save'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getColor(int index) {
    const colors = [Colors.red, Colors.blue, Colors.orange, Colors.green];
    return colors[index % colors.length];
  }
}
