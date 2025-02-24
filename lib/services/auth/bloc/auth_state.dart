import 'package:equatable/equatable.dart';

abstract class AuthState {
  final bool isLoading;
  final String? loadingText;
  const AuthState({
    required this.isLoading,
    this.loadingText = 'Please wait a moment',
  });
}

class Uninitialised extends AuthState {
  const Uninitialised({required super.isLoading});
}

class Registering extends AuthState {
  final Exception? exception;
  const Registering({
    required super.isLoading,
    required this.exception,
  });
}

class LoggedIn extends AuthState {
  final String email;
  const LoggedIn({required super.isLoading, required this.email});
}

class NeedsVerification extends AuthState {
  final String email;
  NeedsVerification({required super.isLoading, required this.email});
}

class LoggedOut extends AuthState with EquatableMixin {
  final Exception? exception;
  const LoggedOut({
    required super.isLoading,
    required this.exception,
    super.loadingText,
  });

  @override
  List<Object?> get props => [exception, isLoading];
}
