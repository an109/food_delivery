import 'package:ecommerceapp/bloc/auth/auth_bloc.dart';
import 'package:ecommerceapp/repository/auth_repository.dart';
import 'package:ecommerceapp/screens/splash_screen.dart';
import 'package:ecommerceapp/storage/local_storage.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp();

  // Initialize LocalStorage
  await LocalStorageService().init();

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  final AuthRepository _authRepository = AuthRepository();

  MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        //  Provide AuthRepository so it can be accessed anywhere
        Provider<AuthRepository>.value(
          value: _authRepository,
        ),
        //  Provide AuthBloc which depends on AuthRepository
        BlocProvider<AuthBloc>(
          create: (context) => AuthBloc(
            authRepository: context.read<AuthRepository>(), // Now this works!
          ),
        ),
      ],
      child: MaterialApp(
        title: 'Foodie Express',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.orange,
          fontFamily: 'Poppins',
          scaffoldBackgroundColor: Colors.white,
          appBarTheme: const AppBarTheme(
            elevation: 0,
            centerTitle: false,
            backgroundColor: Colors.white,
            foregroundColor: Colors.black,
          ),
        ),
        home: const SplashScreen(),
      ),
    );
  }
}