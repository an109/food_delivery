import 'package:ecommerceapp/ui_helper/responsive_extension.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/auth/auth_bloc.dart';
import '../bloc/auth/auth_state.dart';
import '../bottom_bar/bottom_bar.dart';
import '../repository/auth_repository.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Use WidgetsBinding to ensure context is ready
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _navigateToNext();
    });
  }

  _navigateToNext() async {
    await Future.delayed(const Duration(seconds: 3));

    if (!mounted) return;

    final authRepo = context.read<AuthRepository>();
    final isLocallyLoggedIn = await authRepo.isUserLoggedIn();

    if (isLocallyLoggedIn) {
      // If locally logged in, check Firebase
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        // User is still logged in with Firebase
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const MainBottomNav()),
        );
        return;
      }
    }

    // Get the AuthBloc from context (now it exists!)
    final authBloc = context.read<AuthBloc>();

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (newContext) => BlocProvider<AuthBloc>.value(
          value: authBloc,
          child: BlocBuilder<AuthBloc, AuthState>(
            builder: (blocContext, state) {
              if (state is Authenticated) {
                return const MainBottomNav();
              } else {
                return const LoginScreen();
              }
            },
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.orange.shade400,
              Colors.orange.shade700,
            ],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: context.rw(30),
              height: context.rw(30),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Icon(
                Icons.restaurant_menu,
                size: context.rw(15),
                color: Colors.orange.shade700,
              ),
            ),
            SizedBox(height: context.rh(3)),
            Text(
              'Foodie Express',
              style: context.headlineLarge.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: context.rh(1)),
            Text(
              'Delivering Happiness',
              style: context.titleMedium.copyWith(
                color: Colors.white.withOpacity(0.9),
              ),
            ),
            SizedBox(height: context.rh(5)),
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              strokeWidth: 3,
            ),
          ],
        ),
      ),
    );
  }
}