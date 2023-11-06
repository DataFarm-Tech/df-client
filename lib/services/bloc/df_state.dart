import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:datafarm/services/auth/auth_user.dart';

@immutable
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
  final AuthUser user;
  const LoggedIn({required super.isLoading, required this.user});
}

class NeedsVerification extends AuthState {
  const NeedsVerification({required super.isLoading});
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

// class DataStateListView extends AuthState {
// }

// class DataStateDeviceView extends AuthState {
// }
