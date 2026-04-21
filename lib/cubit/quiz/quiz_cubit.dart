import 'package:flutter_bloc/flutter_bloc.dart';

part 'quiz_state.dart';

class QuizCubit extends Cubit<QuizState> {
  QuizCubit() : super(QuizInitial());
  
  Future<void> createQuiz(Map<String, dynamic> quizData, String userId) async {
    try {
      emit(QuizLoading());
      // Simuler la création
      await Future.delayed(const Duration(seconds: 1));
      final quizId = 'quiz_${DateTime.now().millisecondsSinceEpoch}';
      print('✅ Quiz created: ${quizData['title']} by $userId');
      emit(QuizCreated(quizId));
    } catch (e) {
      emit(QuizError(e.toString()));
    }
  }
}
