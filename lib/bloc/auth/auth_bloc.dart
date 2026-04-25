import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../models/user_model.dart';
import '../../repository/auth_repository.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _authRepository;
  StreamSubscription? _authSubscription;

  AuthBloc({required AuthRepository authRepository})
      : _authRepository = authRepository,
        super(AuthInitial()) {
    print('🟢 AuthBloc: Initialized');

    // Listen to auth state changes
    _authSubscription = _authRepository.user.listen((user) {
      print('🟡 AuthBloc: Auth state changed - User: ${user?.email ?? 'null'}');
      add(AuthStateChanged(user));
    });

    on<SignInRequested>(_onSignInRequested);
    on<SignUpRequested>(_onSignUpRequested);
    on<SignOutRequested>(_onSignOutRequested);
    on<AuthStateChanged>(_onAuthStateChanged);

    print('🟢 AuthBloc: Event handlers registered');
  }

  Future<void> _onSignInRequested(
      SignInRequested event,
      Emitter<AuthState> emit,
      ) async {
    print('🔵 AuthBloc: SignIn requested for email: ${event.email}');
    print('🔵 AuthBloc: Remember me: ${event.rememberMe}');

    emit(AuthLoading());
    print('🟡 AuthBloc: Emitted AuthLoading state');

    try {
      print('🟡 AuthBloc: Attempting to sign in...');
      final user = await _authRepository.signIn(
        email: event.email,
        password: event.password,
        rememberMe: event.rememberMe,
      );

      if (user != null) {
        print('✅ AuthBloc: Sign in successful for user: ${user.email}');
        print('✅ AuthBloc: User UID: ${user.uid}');
        emit(Authenticated(user));
        print('🟢 AuthBloc: Emitted Authenticated state');
      } else {
        print('❌ AuthBloc: Sign in failed - user is null');
        emit(const AuthError('Sign in failed'));
      }
    } catch (e, stackTrace) {
      print('❌ AuthBloc: Sign in error: $e');
      print('❌ AuthBloc: Stack trace: $stackTrace');
      emit(AuthError(e.toString()));
    }
  }

  Future<void> _onSignUpRequested(
      SignUpRequested event,
      Emitter<AuthState> emit,
      ) async {
    print('🔵 AuthBloc: SignUp requested');
    print('🔵 AuthBloc: Email: ${event.email}');
    print('🔵 AuthBloc: Display Name: ${event.displayName}');
    print('🔵 AuthBloc: Phone: ${event.phoneNumber}');
    print('🔵 AuthBloc: Agree to terms: ${event.agreeToTerms}');

    emit(AuthLoading());
    print('🟡 AuthBloc: Emitted AuthLoading state');

    try {
      print('🟡 AuthBloc: Attempting to sign up...');
      final user = await _authRepository.signUp(
        email: event.email,
        password: event.password,
        displayName: event.displayName,
        phoneNumber: event.phoneNumber,
      );

      if (user != null) {
        print('✅ AuthBloc: Sign up successful for user: ${user.email}');
        print('✅ AuthBloc: User UID: ${user.uid}');
        emit(Authenticated(user));
        print('🟢 AuthBloc: Emitted Authenticated state');
      } else {
        print('❌ AuthBloc: Sign up failed - user is null');
        emit(const AuthError('Sign up failed'));
      }
    } catch (e, stackTrace) {
      print('❌ AuthBloc: Sign up error: $e');
      print('❌ AuthBloc: Stack trace: $stackTrace');
      emit(AuthError(e.toString()));
    }
  }

  Future<void> _onSignOutRequested(
      SignOutRequested event,
      Emitter<AuthState> emit,
      ) async {
    print('🔵 AuthBloc: SignOut requested');

    emit(AuthLoading());
    print('🟡 AuthBloc: Emitted AuthLoading state');

    try {
      print('🟡 AuthBloc: Attempting to sign out...');
      await _authRepository.signOut();
      print('✅ AuthBloc: Sign out successful');
      emit(Unauthenticated());
      print('🟢 AuthBloc: Emitted Unauthenticated state');
    } catch (e, stackTrace) {
      print('❌ AuthBloc: Sign out error: $e');
      print('❌ AuthBloc: Stack trace: $stackTrace');
      emit(AuthError(e.toString()));
    }
  }

  void _onAuthStateChanged(
      AuthStateChanged event,
      Emitter<AuthState> emit,
      ) {
    print('🟡 AuthBloc: Processing auth state change');

    if (event.user != null) {
      print('🟡 AuthBloc: User is authenticated: ${event.user!.email}');
      print('🟡 AuthBloc: User UID: ${event.user!.uid}');

      // You might want to fetch user data from Firestore here
      final userModel = UserModel(
        uid: event.user!.uid,
        email: event.user!.email,
        displayName: event.user!.displayName,
      );

      print('✅ AuthBloc: Created UserModel with UID: ${userModel.uid}');
      emit(Authenticated(userModel));
      print('🟢 AuthBloc: Emitted Authenticated state from auth change');
    } else {
      print('🟡 AuthBloc: User is null - unauthenticated');
      emit(Unauthenticated());
      print('🟢 AuthBloc: Emitted Unauthenticated state from auth change');
    }
  }

  @override
  Future<void> close() {
    print('🔴 AuthBloc: Closing - cancelling subscription');
    _authSubscription?.cancel();
    print('🔴 AuthBloc: Closed');
    return super.close();
  }
}