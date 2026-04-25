import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

// Sign In Event
class SignInRequested extends AuthEvent {
  final String email;
  final String password;
  final bool rememberMe;

  const SignInRequested({
    required this.email,
    required this.password,
    required this.rememberMe,
  });

  @override
  List<Object?> get props => [email, password, rememberMe];
}

// Sign Up Event
class SignUpRequested extends AuthEvent {
  final String email;
  final String password;
  final String displayName;
  final String phoneNumber;
  final bool agreeToTerms;

  const SignUpRequested({
    required this.email,
    required this.password,
    required this.displayName,
    required this.phoneNumber,
    required this.agreeToTerms,
  });

  @override
  List<Object?> get props => [email, password, displayName, phoneNumber, agreeToTerms];
}

// Sign Out Event
class SignOutRequested extends AuthEvent {}

// Check Auth State Event
class AuthStateChanged extends AuthEvent {
  final firebase_auth.User? user;

  const AuthStateChanged(this.user);

  @override
  List<Object?> get props => [user];
}