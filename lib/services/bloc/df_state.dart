import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:datafarm/services/auth/auth_user.dart';

@immutable
abstract class DFState {
  final bool isLoading;
  final String? loadingText;
  const DFState({
    required this.isLoading,
    this.loadingText = 'Please wait a moment',
  });
}

class Uninitialised extends DFState {
  const Uninitialised({required super.isLoading});
}

class Registering extends DFState {
  final Exception? exception;
  const Registering({
    required super.isLoading,
    required this.exception,
  });
}

class LoggedIn extends DFState {
  final AuthUser user;
  const LoggedIn({required super.isLoading, required this.user});
}

class NeedsVerification extends DFState {
  const NeedsVerification({required super.isLoading});
}

class LoggedOut extends DFState with EquatableMixin {
  final Exception? exception;
  const LoggedOut({
    required super.isLoading,
    required this.exception,
    super.loadingText,
  });

  @override
  List<Object?> get props => [exception, isLoading];
}

class DisplayUserDevices extends DFState {
  final String userId;
  const DisplayUserDevices({required super.isLoading, required this.userId});
}

class DisplayDeviceData extends DFState {
  final String nodeId;
  const DisplayDeviceData({required super.isLoading, required this.nodeId});
}
