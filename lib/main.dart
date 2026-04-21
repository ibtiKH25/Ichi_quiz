import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'cubit/auth/auth_cubit.dart';
import 'cubit/quiz/quiz_cubit.dart';
import 'screens/home_screen.dart';
import 'screens/avatar_selection_screen.dart';

void main() {
  runApp(const IChiApp());
}

class IChiApp extends StatelessWidget {
  const IChiApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AuthCubit()),
        BlocProvider(create: (_) => QuizCubit()),
      ],
      child: MaterialApp(
        title: 'IChi Quiz',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.deepPurple,
          useMaterial3: true,
        ),
        home: BlocBuilder<AuthCubit, AuthState>(
          builder: (context, state) {
            if (state is AuthAuthenticated) {
              if (state.userName == null) {
                return AvatarSelectionScreen(userId: state.userId);
              }
              return const HomeScreen();
            }
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          },
        ),
      ),
    );
  }
}
