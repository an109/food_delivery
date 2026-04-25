import 'package:ecommerceapp/bloc/auth/auth_bloc.dart';
import 'package:ecommerceapp/screens/login_screen.dart';
import 'package:ecommerceapp/screens/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/auth/auth_state.dart';
import '../bottom_bar/bottom_bar.dart';
import '../repository/auth_repository.dart';

class AuthWrapper extends StatelessWidget {
  final AuthRepository authRepository;

  const AuthWrapper({super.key, required this.authRepository});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AuthBloc>(
      create: (context) => AuthBloc(authRepository: authRepository),
      child: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          if (state is Authenticated) {
            return const MainBottomNav();
          } else if (state is AuthLoading) {
            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator(),
              ),
            );
          } else if (state is AuthError) {
            return Scaffold(
              body: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Error: ${state.message}'),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (context) => const LoginScreen()),
                        );
                      },
                      child: const Text('Go to Login'),
                    ),
                  ],
                ),
              ),
            );
          } else {
            return const LoginScreen();
          }
        },
      ),
    );
  }
}