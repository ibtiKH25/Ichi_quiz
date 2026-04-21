part of 'quiz_cubit.dart';

abstract class QuizState {
  const QuizState();
}

class QuizInitial extends QuizState {}
class QuizLoading extends QuizState {}
class QuizCreated extends QuizState {
  final String quizId;
  const QuizCreated(this.quizId);
}
class QuizError extends QuizState {
  final String message;
  const QuizError(this.message);
}
