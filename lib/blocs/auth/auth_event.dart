part of 'auth_bloc.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => [];
}

/// Emitted internally whenever FirebaseAuth reports a new user.
class AuthUserChanged extends AuthEvent {
  const AuthUserChanged(this.user);
  final User? user;
  @override
  List<Object?> get props => [user?.uid];
}

class AuthGoogleSignInRequested extends AuthEvent {
  const AuthGoogleSignInRequested();
}

class AuthSignOutRequested extends AuthEvent {
  const AuthSignOutRequested();
}
