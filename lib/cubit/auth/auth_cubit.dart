import 'package:flutter_bloc/flutter_bloc.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(AuthInitial()) {
    signInAnonymously();
  }
  
  Future<void> signInAnonymously() async {
    try {
      emit(AuthLoading());
      // Simuler une connexion
      await Future.delayed(const Duration(milliseconds: 500));
      emit(AuthAuthenticated('demo_user_${DateTime.now().millisecondsSinceEpoch}'));
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }
  
  Future<void> completeProfile(String userId, String name, String avatarId) async {
    // Simuler la sauvegarde du profil
    await Future.delayed(const Duration(milliseconds: 300));
    emit(AuthAuthenticated(userId, userName: name, avatarId: avatarId));
  }
  
  Future<void> signOut() async {
    emit(AuthUnauthenticated());
  }
  
  String? getCurrentUserId() {
    final state = this.state;
    if (state is AuthAuthenticated) {
      return state.userId;
    }
    return null;
  }
}
